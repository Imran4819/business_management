import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/egg_farm_models.dart';
import '../../services/auth_service.dart';

class EggFarmApiService {
  static const String _baseUrl =
      'https://business-management-ji66.onrender.com/egg-farm';

  final http.Client _client;

  EggFarmApiService({http.Client? client}) : _client = client ?? http.Client();

  // ── Generic helpers ──────────────────────────────────────────

  Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<String> _getUrl(String path) async {
    final clientId = await AuthService.getClientId();
    final id = (clientId != null && clientId.isNotEmpty) ? clientId : 'CLIENT_ID';
    return 'https://business-management-ji66.onrender.com/egg-farm/client/$id$path';
  }

  Future<dynamic> _get(String path) async {
    final headers = await _getHeaders();
    final url = await _getUrl(path);
    final response = await _client.get(
      Uri.parse(url),
      headers: headers,
    );
    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['success'] == true) {
      return body['data'];
    }
    throw Exception(body['message'] ?? 'API request failed');
  }

  Future<dynamic> _post(String path, {Map<String, dynamic>? payload}) async {
    final headers = await _getHeaders();
    final url = await _getUrl(path);
    final response = await _client.post(
      Uri.parse(url),
      headers: headers,
      body: payload != null ? jsonEncode(payload) : null,
    );
    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['success'] == true) {
      return body['data'];
    }
    throw Exception(body['message'] ?? 'API request failed');
  }

  Future<dynamic> _put(String path, {Map<String, dynamic>? payload}) async {
    final headers = await _getHeaders();
    final url = await _getUrl(path);
    final response = await _client.put(
      Uri.parse(url),
      headers: headers,
      body: payload != null ? jsonEncode(payload) : null,
    );
    final body = jsonDecode(response.body);
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['success'] == true) {
      return body['data'];
    }
    throw Exception(body['message'] ?? 'API request failed');
  }

  // ── Dashboard (seeds DB on first call) ────────────────────

  Future<void> seedDashboard() async {
    await _get('/dashboard');
  }

  // ── Sheds ─────────────────────────────────────────────────

  Future<List<ShedDetail>> fetchSheds() async {
    final data = await _get('/sheds');
    if (data is List) {
      return data
          .map((json) => ShedDetail.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<ShedDetail> createShed({
    required String name,
    required int activeBirds,
    String? workerId,
    int sickBirds = 0,
    int mortalityCount = 0,
    double temperature = 25.0,
    double humidity = 60.0,
    double feedAvailabilityPct = 100.0,
    bool waterFlowOk = true,
  }) async {
    final data = await _post('/sheds', payload: {
      'name': name,
      'active_birds': activeBirds,
      'sick_birds': sickBirds,
      'mortality_count': mortalityCount,
      'temperature': temperature,
      'humidity': humidity,
      'feed_availability_pct': feedAvailabilityPct,
      'water_flow_ok': waterFlowOk,
      if (workerId != null && workerId.isNotEmpty) 'worker_id': workerId,
    });
    return ShedDetail.fromJson(data as Map<String, dynamic>);
  }

  Future<ShedDetail> updateBirdStatus({
    required String shedId,
    required int sickCount,
    required int mortalityCount,
  }) async {
    final data = await _put('/sheds/$shedId/status', payload: {
      'sickCount': sickCount,
      'mortalityCount': mortalityCount,
    });
    return ShedDetail.fromJson(data as Map<String, dynamic>);
  }

  // ── Production Logs ───────────────────────────────────────

  Future<List<EggProductionLog>> fetchProduction() async {
    final data = await _get('/production');
    if (data is List) {
      return data
          .map((json) =>
              EggProductionLog.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<EggProductionLog> addProduction({
    required String shedId,
    required int eggsCollected,
    required double feedConsumedKg,
    required double waterConsumedL,
    String? notes,
  }) async {
    final payload = <String, dynamic>{
      'shedId': shedId,
      'eggsCollected': eggsCollected,
      'feedConsumedKg': feedConsumedKg,
      'waterConsumedL': waterConsumedL,
    };
    if (notes != null && notes.isNotEmpty) {
      payload['notes'] = notes;
    }
    final data = await _post('/production', payload: payload);
    return EggProductionLog.fromJson(data as Map<String, dynamic>);
  }

  // ── Inventory ─────────────────────────────────────────────

  Future<List<InventoryItem>> fetchInventory() async {
    final data = await _get('/inventory');
    if (data is List) {
      return data
          .map(
              (json) => InventoryItem.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<InventoryItem> replenishInventory({
    required String inventoryId,
    required double quantity,
  }) async {
    final data = await _post('/inventory/$inventoryId/replenish', payload: {
      'quantity': quantity,
    });
    return InventoryItem.fromJson(data as Map<String, dynamic>);
  }

  // ── Sales ─────────────────────────────────────────────────

  Future<List<SaleRecord>> fetchSales() async {
    final data = await _get('/sales');
    if (data is List) {
      return data
          .map((json) => SaleRecord.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<SaleRecord> addSale({
    required String buyerName,
    required int quantityEggs,
    required double pricePerEgg,
    required String paymentStatus,
    String? notes,
  }) async {
    final data = await _post('/sales', payload: {
      'buyerName': buyerName,
      'quantityEggs': quantityEggs,
      'pricePerEgg': pricePerEgg,
      'paymentStatus': paymentStatus,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return SaleRecord.fromJson(data as Map<String, dynamic>);
  }

  // ── Alerts ────────────────────────────────────────────────

  Future<List<SmartAlert>> fetchAlerts() async {
    final data = await _get('/alerts');
    if (data is List) {
      return data
          .map((json) => SmartAlert.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<void> markAlertRead(String alertId) async {
    await _put('/alerts/$alertId/read');
  }

  Future<void> markAllAlertsRead() async {
    await _post('/alerts/read-all');
  }
}
