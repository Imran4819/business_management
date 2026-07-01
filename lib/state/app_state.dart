import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  static final AppState instance = AppState._internal();
  AppState._internal();

  List<Driver> _drivers = [];
  List<Vehicle> _vehicles = [];
  List<Trip> _trips = [];

  bool _isLoadingDrivers = false;
  String? _driverError;

  bool _isLoadingVehicles = false;
  String? _vehicleError;

  bool _isLoadingTrips = false;
  String? _tripError;

  List<Driver> get drivers => List.unmodifiable(_drivers);
  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);
  List<Trip> get trips => List.unmodifiable(_trips);
  
  bool get isLoadingDrivers => _isLoadingDrivers;
  String? get driverError => _driverError;

  bool get isLoadingVehicles => _isLoadingVehicles;
  String? get vehicleError => _vehicleError;

  bool get isLoadingTrips => _isLoadingTrips;
  String? get tripError => _tripError;

  Future<void> loadDrivers() async {
    _isLoadingDrivers = true;
    _driverError = null;
    notifyListeners();

    try {
      _drivers = await ApiService.fetchDrivers();
    } catch (e) {
      _driverError = e.toString();
    } finally {
      _isLoadingDrivers = false;
      notifyListeners();
    }
  }

  Future<bool> addDriver(Driver driver) async {
    try {
      final newDriver = await ApiService.createDriver(driver);
      _drivers.add(newDriver);
      notifyListeners();
      return true;
    } catch (e) {
      _driverError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDriverStatus(String id, String newStatus) async {
    try {
      await ApiService.updateDriverStatus(id, newStatus);
      final index = _drivers.indexWhere((d) => d.id == id);
      if (index != -1) {
        final old = _drivers[index];
        _drivers[index] = Driver(
          id: old.id,
          name: old.name,
          phoneNumber: old.phoneNumber,
          status: newStatus,
          createdAt: old.createdAt,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _driverError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDriver(String id) async {
    try {
      await ApiService.deleteDriver(id);
      _drivers.removeWhere((d) => d.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _driverError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> loadVehicles() async {
    _isLoadingVehicles = true;
    _vehicleError = null;
    notifyListeners();

    try {
      _vehicles = await ApiService.fetchVehicles();
    } catch (e) {
      _vehicleError = e.toString();
    } finally {
      _isLoadingVehicles = false;
      notifyListeners();
    }
  }

  Future<bool> addVehicle(Vehicle vehicle) async {
    try {
      final newVehicle = await ApiService.createVehicle(vehicle);
      _vehicles.add(newVehicle);
      notifyListeners();
      return true;
    } catch (e) {
      _vehicleError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateVehicleStatus(String id, String newStatus) async {
    try {
      await ApiService.updateVehicleStatus(id, newStatus);
      final index = _vehicles.indexWhere((v) => v.id == id);
      if (index != -1) {
        final old = _vehicles[index];
        _vehicles[index] = Vehicle(
          id: old.id,
          vehicleNumber: old.vehicleNumber,
          vehicleType: old.vehicleType,
          brand: old.brand,
          model: old.model,
          status: newStatus,
          createdAt: old.createdAt,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _vehicleError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteVehicle(String id) async {
    try {
      await ApiService.deleteVehicle(id);
      _vehicles.removeWhere((v) => v.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _vehicleError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> loadTrips({String? month, String? year}) async {
    _isLoadingTrips = true;
    _tripError = null;
    notifyListeners();

    try {
      if (month != null && year != null) {
        _trips = await ApiService.fetchTripsByMonth(month, year);
      } else {
        final allTrips = await ApiService.fetchTrips();
        if (year != null) {
          _trips = allTrips.where((t) => t.tripDate.year.toString() == year).toList();
        } else {
          _trips = allTrips;
        }
      }
    } catch (e) {
      _tripError = e.toString();
    } finally {
      _isLoadingTrips = false;
      notifyListeners();
    }
  }

  Future<bool> addTrip(Trip trip) async {
    try {
      final newTrip = await ApiService.createTrip(trip);
      _trips.add(newTrip);
      notifyListeners();
      return true;
    } catch (e) {
      _tripError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTrip(String id, String status, int numberOfTrays) async {
    try {
      await ApiService.updateTrip(id, status, numberOfTrays);
      final index = _trips.indexWhere((t) => t.id == id);
      if (index != -1) {
        final old = _trips[index];
        _trips[index] = Trip(
          id: old.id,
          tripDate: old.tripDate,
          tripLocation: old.tripLocation,
          driverName: old.driverName,
          driverId: old.driverId,
          vehicleId: old.vehicleId,
          vehicleNumber: old.vehicleNumber,
          numberOfTrays: numberOfTrays,
          status: status,
          createdAt: old.createdAt,
          updatedAt: DateTime.now(),
          driverObj: old.driverObj,
          vehicleObj: old.vehicleObj,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _tripError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTrip(String id) async {
    try {
      await ApiService.deleteTrip(id);
      _trips.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _tripError = e.toString();
      notifyListeners();
      return false;
    }
  }
}
