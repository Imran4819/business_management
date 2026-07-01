import 'dart:math';
import 'package:flutter/material.dart';
import '../models/egg_farm_models.dart';
import '../services/egg_farm_api_service.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';

class EggFarmProvider with ChangeNotifier {
  bool _isLoading = true;
  bool _isDarkMode = false;
  int _selectedSectionIndex = 0;
  String _salesSearchQuery = '';
  String _inventorySearchQuery = '';
  String? _errorMessage;
  String _currentUserRole = 'businessowner';
  String? _currentUserId;
  String? _currentUserContact;

  // API Service
  final EggFarmApiService _apiService = EggFarmApiService();

  // Data Collections
  List<ShedDetail> _sheds = [];
  List<EggProductionLog> _productionLogs = [];
  List<InventoryItem> _inventory = [];
  List<SaleRecord> _sales = [];
  List<SmartAlert> _alerts = [];
  List<dynamic> _workers = [];
  late WeatherInfo _weather;

  // Getters
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  int get selectedSectionIndex => _selectedSectionIndex;
  String get salesSearchQuery => _salesSearchQuery;
  String get inventorySearchQuery => _inventorySearchQuery;
  String? get errorMessage => _errorMessage;
  String get currentUserRole => _currentUserRole;
  String? get currentUserId => _currentUserId;
  String? get currentUserContact => _currentUserContact;
  bool get isWorkerRole => _currentUserRole.toLowerCase() == 'worker';

  List<ShedDetail> get sheds => _sheds;
  List<dynamic> get workers => _workers;
  List<ShedDetail> get assignedSheds {
    return _sheds;
  }
  List<EggProductionLog> get productionLogs => _productionLogs;
  List<InventoryItem> get inventory => _inventory;
  List<SaleRecord> get sales => _sales;
  List<SmartAlert> get alerts => _alerts;
  List<SmartAlert> get unreadAlerts => _alerts.where((a) => !a.isRead).toList();
  WeatherInfo get weather => _weather;
  InventoryItem? get eggInventoryItem {
    for (final item in _inventory) {
      if (item.category == InventoryCategory.egg) {
        return item;
      }
    }
    return null;
  }

  double get availableEggStock => eggInventoryItem?.quantity ?? 0;
  double get availableEggStocks {
    final apiEggStock = _inventory
        .where((item) => item.category == InventoryCategory.egg)
        .fold(0.0, (sum, item) => sum + item.quantity);
    if (apiEggStock > 0) {
      return apiEggStock;
    }

    final producedEggs =
        _productionLogs.fold(0, (sum, log) => sum + log.eggsCollected);
    final soldEggs = _sales.fold(0, (sum, sale) => sum + sale.quantityEggs);
    return max(0, producedEggs - soldEggs).toDouble();
  }

  EggFarmProvider() {
    _initializeData();
  }

  // ── Initialize: seed + fetch all data from API ────────────

  Future<void> _initializeData() async {
    // Weather stays local (no API endpoint for it)
    _weather = WeatherInfo(
      temperature: 26.5,
      humidity: 64.0,
      condition: 'Partly Cloudy',
      icon: Icons.cloud_queue_rounded,
      rainForecast: '20% chance of showers later today',
    );

    try {
      _currentUserRole = (await AuthService.getUserRole()) ?? 'businessowner';
      _currentUserId = await AuthService.getUserId();
      _currentUserContact = await AuthService.getSavedContact();

      // Seed can fail for some roles/environments, but it should not block loading.
      try {
        await _apiService.seedDashboard();
      } catch (e) {
        debugPrint('EggFarmProvider seed skipped: $e');
      }

      // Fetch all collections in parallel
      final results = await Future.wait([
        _apiService.fetchSheds(),
        _apiService.fetchProduction(),
        _apiService.fetchInventory(),
        _apiService.fetchSales(),
        _apiService.fetchAlerts(),
        ApiService.fetchUsers(),
      ]);

      _sheds = results[0] as List<ShedDetail>;
      _productionLogs = results[1] as List<EggProductionLog>;
      _inventory = results[2] as List<InventoryItem>;
      _sales = results[3] as List<SaleRecord>;
      _alerts = results[4] as List<SmartAlert>;
      _workers = results[5] as List<dynamic>;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('EggFarmProvider init error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Refresh: re-fetch everything from API ─────────────────

  Future<void> refreshData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.fetchSheds(),
        _apiService.fetchProduction(),
        _apiService.fetchInventory(),
        _apiService.fetchSales(),
        _apiService.fetchAlerts(),
        ApiService.fetchUsers(),
      ]);

      _sheds = results[0] as List<ShedDetail>;
      _productionLogs = results[1] as List<EggProductionLog>;
      _inventory = results[2] as List<InventoryItem>;
      _sales = results[3] as List<SaleRecord>;
      _alerts = results[4] as List<SmartAlert>;
      _workers = results[5] as List<dynamic>;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('EggFarmProvider refresh error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Toggles
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void selectSection(int index) {
    _selectedSectionIndex = index;
    notifyListeners();
  }

  void setSalesSearch(String query) {
    _salesSearchQuery = query;
    notifyListeners();
  }

  void setInventorySearch(String query) {
    _inventorySearchQuery = query;
    notifyListeners();
  }

  // ── Smart Alert Operations (API-backed) ───────────────────

  Future<void> markAlertAsRead(String id) async {
    // Optimistic update
    final index = _alerts.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(isRead: true);
      notifyListeners();
    }

    try {
      await _apiService.markAlertRead(id);
    } catch (e) {
      debugPrint('Error marking alert read: $e');
      // Revert on failure
      if (index != -1) {
        _alerts[index] = _alerts[index].copyWith(isRead: false);
        notifyListeners();
      }
    }
  }

  Future<void> markAllAlertsAsRead() async {
    // Optimistic update
    final oldAlerts = List<SmartAlert>.from(_alerts);
    _alerts = _alerts.map((a) => a.copyWith(isRead: true)).toList();
    notifyListeners();

    try {
      await _apiService.markAllAlertsRead();
    } catch (e) {
      debugPrint('Error marking all alerts read: $e');
      // Revert on failure
      _alerts = oldAlerts;
      notifyListeners();
    }
  }

  // ── Production Operations (API-backed) ────────────────────

  Future<bool> createShed({
    required String name,
    required int activeBirds,
    String? workerId,
  }) async {
    try {
      _errorMessage = null;
      await _apiService.createShed(
        name: name,
        activeBirds: activeBirds,
        workerId: workerId,
      );

      final results = await Future.wait([
        _apiService.fetchSheds(),
        _apiService.fetchAlerts(),
      ]);
      _sheds = results[0] as List<ShedDetail>;
      _alerts = results[1] as List<SmartAlert>;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error creating shed: $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> addProductionLog({
    required String shedId,
    required int eggsCollected,
    required double feedConsumedKg,
    required double waterConsumedL,
    String? notes,
  }) async {
    try {
      _errorMessage = null;
      if (shedId.trim().isEmpty) {
        _errorMessage = 'Please select a shed before saving production data.';
        notifyListeners();
        return false;
      }

      await _apiService.addProduction(
        shedId: shedId,
        eggsCollected: eggsCollected,
        feedConsumedKg: feedConsumedKg,
        waterConsumedL: waterConsumedL,
        notes: notes,
      );

      // Re-fetch production logs and inventory from server
      final results = await Future.wait([
        _apiService.fetchProduction(),
        _apiService.fetchInventory(),
        _apiService.fetchSheds(),
        _apiService.fetchAlerts(),
      ]);
      _productionLogs = results[0] as List<EggProductionLog>;
      _inventory = results[1] as List<InventoryItem>;
      _sheds = results[2] as List<ShedDetail>;
      _alerts = results[3] as List<SmartAlert>;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error adding production log: $e');
      notifyListeners();
      return false;
    }
  }

  // ── Sales Operations (API-backed) ─────────────────────────

  Future<bool> addSaleRecord({
    required String buyerName,
    required int quantityEggs,
    required double pricePerEgg,
    required PaymentStatus paymentStatus,
    String? notes,
  }) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _apiService.addSale(
        buyerName: buyerName,
        quantityEggs: quantityEggs,
        pricePerEgg: pricePerEgg,
        paymentStatus:
            paymentStatus == PaymentStatus.paid ? 'paid' : 'pending',
        notes: notes,
      );

      // Re-fetch sales and inventory from server
      final results = await Future.wait([
        _apiService.fetchSales(),
        _apiService.fetchInventory(),
        _apiService.fetchAlerts(),
      ]);
      _sales = results[0] as List<SaleRecord>;
      _inventory = results[1] as List<InventoryItem>;
      _alerts = results[2] as List<SmartAlert>;
      notifyListeners();
      return true;
    } catch (e) {
      // Strip out the word "Exception: " if present to make the message user friendly
      String rawMsg = e.toString();
      if (rawMsg.startsWith("Exception: ")) {
        rawMsg = rawMsg.substring("Exception: ".length);
      }
      _errorMessage = rawMsg;
      debugPrint('Error adding sale record: $e');
      notifyListeners();
      return false;
    }
  }

  // ── Inventory Operations (API-backed) ─────────────────────

  Future<void> replenishInventoryItem(String id, double quantity) async {
    try {
      await _apiService.replenishInventory(
        inventoryId: id,
        quantity: quantity,
      );

      // Re-fetch inventory and alerts from server
      final results = await Future.wait([
        _apiService.fetchInventory(),
        _apiService.fetchAlerts(),
      ]);
      _inventory = results[0] as List<InventoryItem>;
      _alerts = results[1] as List<SmartAlert>;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error replenishing inventory: $e');
      notifyListeners();
    }
  }

  // ── Quick Health Status Updates (API-backed) ──────────────

  Future<void> updateBirdStatus({
    required String shedId,
    required int sickCount,
    required int mortalityCount,
  }) async {
    try {
      await _apiService.updateBirdStatus(
        shedId: shedId,
        sickCount: sickCount,
        mortalityCount: mortalityCount,
      );

      // Re-fetch sheds and alerts
      final results = await Future.wait([
        _apiService.fetchSheds(),
        _apiService.fetchAlerts(),
      ]);
      _sheds = results[0] as List<ShedDetail>;
      _alerts = results[1] as List<SmartAlert>;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error updating bird status: $e');
      notifyListeners();
    }
  }

  // ── Calculated Stats ──────────────────────────────────────
  // These all read from the local lists, which are now API-populated.

  int get totalEggsProducedToday {
    final today = DateTime.now();
    return _productionLogs
        .where(
          (log) =>
              log.date.year == today.year &&
              log.date.month == today.month &&
              log.date.day == today.day,
        )
        .fold(0, (sum, log) => sum + log.eggsCollected);
  }

  int get totalEggsSoldToday {
    final today = DateTime.now();
    return _sales
        .where(
          (sale) =>
              sale.date.year == today.year &&
              sale.date.month == today.month &&
              sale.date.day == today.day,
        )
        .fold(0, (sum, sale) => sum + sale.quantityEggs);
  }

  double get revenueToday {
    final today = DateTime.now();
    return _sales
        .where(
          (sale) =>
              sale.date.year == today.year &&
              sale.date.month == today.month &&
              sale.date.day == today.day,
        )
        .fold(0.0, (sum, sale) => sum + sale.totalAmount);
  }

  double get feedCostToday {
    final today = DateTime.now();
    // Assuming Feed Cost = $0.35 per kg of feed
    final feedConsumed = _productionLogs
        .where(
          (log) =>
              log.date.year == today.year &&
              log.date.month == today.month &&
              log.date.day == today.day,
        )
        .fold(0.0, (sum, log) => sum + log.feedConsumedKg);
    return feedConsumed * 0.35;
  }

  double get netProfitToday => revenueToday - feedCostToday;

  int get mortalityCountToday {
    // Current accumulated today mortality from active sheds
    return _sheds.fold(0, (sum, s) => sum + s.mortalityCount);
  }

  int get totalActiveBirds => _sheds.fold(0, (sum, s) => sum + s.activeBirds);
  int get totalSickBirds => _sheds.fold(0, (sum, s) => sum + s.sickBirds);
  double get averageMortalityRate => _sheds.isEmpty
      ? 0.0
      : _sheds.fold(0.0, (sum, s) => sum + s.mortalityRate) / _sheds.length;

  double get avgEggSellingPrice {
    if (_sales.isEmpty) return 0.0;
    return _sales.fold(0.0, (sum, sale) => sum + sale.pricePerEgg) /
        _sales.length;
  }

  double get totalPendingPayments {
    return _sales
        .where((sale) => sale.paymentStatus == PaymentStatus.pending)
        .fold(0.0, (sum, sale) => sum + sale.totalAmount);
  }
}
