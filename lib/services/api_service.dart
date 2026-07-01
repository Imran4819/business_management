import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'https://business-management-ji66.onrender.com';

  static String _formatPhone(String phone) {
    final trimmed = phone.trim();
    if (trimmed.startsWith('+')) {
      return trimmed;
    }
    if (trimmed.length == 10) {
      return '+91$trimmed';
    }
    if (trimmed.length == 12 && trimmed.startsWith('91')) {
      return '+$trimmed';
    }
    return trimmed;
  }

  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<String> _getClientUrl(String path) async {
    final clientId = await AuthService.getClientId();
    final id = (clientId != null && clientId.isNotEmpty) ? clientId : 'CLIENT_ID';
    if (path.startsWith('/drivers')) {
      return '$baseUrl/driver/client/$id$path';
    }
    if (path.startsWith('/trips')) {
      return '$baseUrl/trip/client/$id$path';
    }
    if (path.startsWith('/vehicles')) {
      return '$baseUrl/vehicle/client/$id$path';
    }
    if (path.startsWith('/users')) {
      return '$baseUrl/userprofile/client/$id$path';
    }
    return '$baseUrl/client/$id$path';
  }

  static Future<void> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    try {
      final formattedPhone = _formatPhone(phone);
      final response = await http.post(
        Uri.parse('$baseUrl/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': formattedPhone,
          'role': role,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? 'Signup failed');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Network error: $e');
    }
  }

  static Future<void> generateOtp({required String contact}) async {
    final isEmail = contact.contains('@');
    final formattedContact = isEmail ? contact : _formatPhone(contact);
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/generate-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
          isEmail ? {'email': formattedContact} : {'phone': formattedContact},
        ),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Network error: $e');
    }
  }

  static Future<Map<String, dynamic>> verifyOtp({
    required String contact,
    required String otp,
  }) async {
    final isEmail = contact.contains('@');
    final formattedContact = isEmail ? contact : _formatPhone(contact);
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
          isEmail
              ? {'email': formattedContact, 'otp': otp}
              : {'phone': formattedContact, 'otp': otp},
        ),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? 'OTP verification failed');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Network error: $e');
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? 'Login failed');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Network error: $e');
    }
  }

  static Future<List<dynamic>> fetchUsers() async {
    try {
      final headers = await _getHeaders();
      final clientUrl = await _getClientUrl('/users');
      final response = await http.get(
        Uri.parse('$clientUrl?role=worker'),
        headers: headers,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = jsonDecode(response.body);
        List<dynamic> listData = [];
        if (data is List) {
          listData = data;
        } else if (data is Map && data.containsKey('data')) {
          listData = data['data'];
        }
        
        // Filter users to only include workers if role field is present,
        // otherwise assume all sub-user profiles of this client are workers.
        return listData.where((u) {
          if (u is Map) {
            final role = u['role']?.toString().toLowerCase();
            if (role != null) {
              return role == 'worker';
            }
          }
          return true;
        }).toList();
      } else {
        throw Exception('Failed to load users');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Network error: $e');
    }
  }


  static Future<List<Driver>> fetchDrivers() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(await _getClientUrl('/drivers')),
        headers: headers,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic data = jsonDecode(response.body);
        
        List<dynamic> listData = [];
        if (data is List) {
          listData = data;
        } else if (data is Map && data.containsKey('data')) {
          listData = data['data'];
        }

        return listData.map((json) => Driver.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load drivers');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Driver> createDriver(Driver driver) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(await _getClientUrl('/drivers')),
        headers: headers,
        body: jsonEncode(driver.toJson()),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final driverData = data['data'] ?? data;
        return Driver.fromJson(driverData);
      } else {
        throw Exception('Failed to create driver: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Driver> getDriverById(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(await _getClientUrl('/drivers/$id')),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final driverData = data['data'] ?? data;
        return Driver.fromJson(driverData);
      } else {
        throw Exception('Failed to fetch driver details');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<void> updateDriverStatus(String id, String status) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse(await _getClientUrl('/drivers/$id')),
        headers: headers,
        body: jsonEncode({'status': status}),
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to update driver status');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<void> deleteDriver(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse(await _getClientUrl('/drivers/$id')),
        headers: headers,
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete driver');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<List<Trip>> fetchTrips() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(await _getClientUrl('/trips')),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> listData = data is List ? data : (data['data'] ?? []);
        return listData.map((json) => Trip.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load trips');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<List<Trip>> fetchTripsByMonth(String month, String year) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(await _getClientUrl('/trips/monthly?month=$month&year=$year')),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> listData = data is List ? data : (data['data'] ?? []);
        return listData.map((json) => Trip.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load monthly trips');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Trip> createTrip(Trip trip) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(await _getClientUrl('/trips')),
        headers: headers,
        body: jsonEncode(trip.toJson()),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final tripData = data['data'] ?? data;
        return Trip.fromJson(tripData);
      } else {
        throw Exception('Failed to create trip');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Trip> getTripById(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(await _getClientUrl('/trips/$id')),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final tripData = data['data'] ?? data;
        return Trip.fromJson(tripData);
      } else {
        throw Exception('Failed to fetch trip details');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<void> updateTrip(String id, String status, int numberOfTrays) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse(await _getClientUrl('/trips/$id')),
        headers: headers,
        body: jsonEncode({'status': status, 'number_of_trays': numberOfTrays}),
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to update trip');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<void> deleteTrip(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse(await _getClientUrl('/trips/$id')),
        headers: headers,
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete trip');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<List<Vehicle>> fetchVehicles() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(await _getClientUrl('/vehicles')),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> listData = data is List ? data : (data['data'] ?? []);
        return listData.map((json) => Vehicle.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load vehicles');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Vehicle> createVehicle(Vehicle vehicle) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(await _getClientUrl('/vehicles')),
        headers: headers,
        body: jsonEncode(vehicle.toJson()),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final vehicleData = data['data'] ?? data;
        return Vehicle.fromJson(vehicleData);
      } else {
        throw Exception('Failed to create vehicle');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Vehicle> getVehicleById(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(await _getClientUrl('/vehicles/$id')),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final vehicleData = data['data'] ?? data;
        return Vehicle.fromJson(vehicleData);
      } else {
        throw Exception('Failed to fetch vehicle details');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<void> updateVehicleStatus(String id, String status) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse(await _getClientUrl('/vehicles/$id')),
        headers: headers,
        body: jsonEncode({'status': status}),
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to update vehicle status');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<void> deleteVehicle(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse(await _getClientUrl('/vehicles/$id')),
        headers: headers,
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete vehicle');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
