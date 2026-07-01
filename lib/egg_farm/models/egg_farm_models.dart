import 'package:flutter/material.dart';

class ShedDetail {
  final String id;
  final String name;
  final String? workerId;
  final String? workerName;
  final String? workerEmail;
  final String? workerPhone;
  final int activeBirds;
  final int sickBirds;
  final int mortalityCount;
  final double temperature;
  final double humidity;
  final double feedAvailabilityPct;
  final bool waterFlowOk;

  ShedDetail({
    required this.id,
    required this.name,
    this.workerId,
    this.workerName,
    this.workerEmail,
    this.workerPhone,
    required this.activeBirds,
    required this.sickBirds,
    required this.mortalityCount,
    required this.temperature,
    required this.humidity,
    required this.feedAvailabilityPct,
    required this.waterFlowOk,
  });

  double get mortalityRate => activeBirds == 0
      ? 0.0
      : (mortalityCount / (activeBirds + mortalityCount)) * 100;

  factory ShedDetail.fromJson(Map<String, dynamic> json) {
    return ShedDetail(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      workerId: json['worker_id']?.toString() ??
          json['workerId']?.toString() ??
          json['assigned_worker_id']?.toString() ??
          json['assignedWorkerId']?.toString(),
      workerName: _extractWorkerField(json, 'name'),
      workerEmail: _extractWorkerField(json, 'email'),
      workerPhone: _extractWorkerField(json, 'phone'),
      activeBirds: _toInt(json['active_birds']),
      sickBirds: _toInt(json['sick_birds']),
      mortalityCount: _toInt(json['mortality_count']),
      temperature: _toDouble(json['temperature']),
      humidity: _toDouble(json['humidity']),
      feedAvailabilityPct: _toDouble(json['feed_availability_pct']),
      waterFlowOk: json['water_flow_ok'] == true || json['water_flow_ok'] == 1,
    );
  }

  ShedDetail copyWith({
    String? id,
    String? name,
    String? workerId,
    String? workerName,
    String? workerEmail,
    String? workerPhone,
    int? activeBirds,
    int? sickBirds,
    int? mortalityCount,
    double? temperature,
    double? humidity,
    double? feedAvailabilityPct,
    bool? waterFlowOk,
  }) {
    return ShedDetail(
      id: id ?? this.id,
      name: name ?? this.name,
      workerId: workerId ?? this.workerId,
      workerName: workerName ?? this.workerName,
      workerEmail: workerEmail ?? this.workerEmail,
      workerPhone: workerPhone ?? this.workerPhone,
      activeBirds: activeBirds ?? this.activeBirds,
      sickBirds: sickBirds ?? this.sickBirds,
      mortalityCount: mortalityCount ?? this.mortalityCount,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      feedAvailabilityPct: feedAvailabilityPct ?? this.feedAvailabilityPct,
      waterFlowOk: waterFlowOk ?? this.waterFlowOk,
    );
  }
}

class EggProductionLog {
  final String id;
  final String shedId;
  final DateTime date;
  final int eggsCollected;
  final double trays;
  final double feedConsumedKg;
  final double waterConsumedL;
  final String? notes;

  EggProductionLog({
    required this.id,
    required this.shedId,
    required this.date,
    required this.eggsCollected,
    required this.trays,
    required this.feedConsumedKg,
    required this.waterConsumedL,
    this.notes,
  });

  factory EggProductionLog.fromJson(Map<String, dynamic> json) {
    return EggProductionLog(
      id: json['id']?.toString() ?? '',
      shedId: json['shed_id']?.toString() ?? '',
      date: _parseDate(json['date']),
      eggsCollected: _toInt(json['eggs_collected']),
      trays: _toDouble(json['trays']),
      feedConsumedKg: _toDouble(json['feed_consumed_kg']),
      waterConsumedL: _toDouble(json['water_consumed_l']),
      notes: json['notes']?.toString(),
    );
  }
}

enum InventoryCategory { feed, egg, medicine, general }

class InventoryItem {
  final String id;
  final String name;
  final InventoryCategory category;
  final double quantity;
  final String unit;
  final double minThreshold;
  final DateTime lastUpdated;

  InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.minThreshold,
    required this.lastUpdated,
  });

  bool get isLowStock => quantity <= minThreshold;

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    final rawName = json['name']?.toString() ?? '';
    final rawCategory = json['category']?.toString() ?? '';
    return InventoryItem(
      id: json['id']?.toString() ?? '',
      name: rawName,
      category: _parseInventoryCategory(rawCategory, name: rawName),
      quantity: _toDouble(json['quantity']),
      unit: json['unit']?.toString() ?? '',
      minThreshold: _toDouble(json['min_threshold']),
      lastUpdated: _parseDate(json['last_updated']),
    );
  }

  InventoryItem copyWith({
    String? id,
    String? name,
    InventoryCategory? category,
    double? quantity,
    String? unit,
    double? minThreshold,
    DateTime? lastUpdated,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minThreshold: minThreshold ?? this.minThreshold,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

enum PaymentStatus { paid, pending }

class SaleRecord {
  final String id;
  final String buyerName;
  final int quantityEggs;
  final double pricePerEgg;
  final double totalAmount;
  final PaymentStatus paymentStatus;
  final DateTime date;
  final String? notes;

  SaleRecord({
    required this.id,
    required this.buyerName,
    required this.quantityEggs,
    required this.pricePerEgg,
    required this.totalAmount,
    required this.paymentStatus,
    required this.date,
    this.notes,
  });

  factory SaleRecord.fromJson(Map<String, dynamic> json) {
    return SaleRecord(
      id: json['id']?.toString() ?? '',
      buyerName: json['buyer_name']?.toString() ?? '',
      quantityEggs: _toInt(json['quantity_eggs']),
      pricePerEgg: _toDouble(json['price_per_egg']),
      totalAmount: _toDouble(json['total_amount']),
      paymentStatus: (json['payment_status']?.toString() ?? '') == 'paid'
          ? PaymentStatus.paid
          : PaymentStatus.pending,
      date: _parseDate(json['date']),
      notes: json['notes']?.toString(),
    );
  }
}

enum AlertSeverity { low, medium, high }

enum AlertType { productionDrop, lowFeed, highTemp, vaccineDue }

class SmartAlert {
  final String id;
  final String title;
  final String description;
  final AlertSeverity severity;
  final AlertType type;
  final DateTime timestamp;
  final bool isRead;

  SmartAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.type,
    required this.timestamp,
    required this.isRead,
  });

  factory SmartAlert.fromJson(Map<String, dynamic> json) {
    return SmartAlert(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      severity: _parseAlertSeverity(json['severity']?.toString() ?? ''),
      type: _parseAlertType(json['type']?.toString() ?? ''),
      timestamp: _parseDate(json['timestamp']),
      isRead: json['is_read'] == true || json['is_read'] == 1,
    );
  }

  SmartAlert copyWith({
    String? id,
    String? title,
    String? description,
    AlertSeverity? severity,
    AlertType? type,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return SmartAlert(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}

class WeatherInfo {
  final double temperature;
  final double humidity;
  final String condition;
  final IconData icon;
  final String rainForecast;

  WeatherInfo({
    required this.temperature,
    required this.humidity,
    required this.condition,
    required this.icon,
    required this.rainForecast,
  });
}

// ── Helpers ──────────────────────────────────────────────────

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0.0;
}

DateTime _parseDate(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString()) ?? DateTime.now();
}

InventoryCategory _parseInventoryCategory(
  String value, {
  String? name,
}) {
  final normalizedValue = value.trim().toLowerCase();
  final normalizedName = (name ?? '').trim().toLowerCase();

  if (normalizedValue.contains('feed') || normalizedName.contains('feed')) {
    return InventoryCategory.feed;
  }
  if (normalizedValue.contains('egg') || normalizedName.contains('egg')) {
    return InventoryCategory.egg;
  }
  if (normalizedValue.contains('medicine') ||
      normalizedValue.contains('med') ||
      normalizedName.contains('medicine') ||
      normalizedName.contains('med')) {
    return InventoryCategory.medicine;
  }
  return InventoryCategory.general;
}

AlertSeverity _parseAlertSeverity(String value) {
  switch (value.toLowerCase()) {
    case 'high':
      return AlertSeverity.high;
    case 'medium':
      return AlertSeverity.medium;
    default:
      return AlertSeverity.low;
  }
}

AlertType _parseAlertType(String value) {
  switch (value) {
    case 'productionDrop':
      return AlertType.productionDrop;
    case 'lowFeed':
      return AlertType.lowFeed;
    case 'highTemp':
      return AlertType.highTemp;
    case 'vaccineDue':
      return AlertType.vaccineDue;
    default:
      return AlertType.productionDrop;
  }
}

String? _extractWorkerField(Map<String, dynamic> json, String key) {
  final worker = json['worker'];
  if (worker is Map<String, dynamic>) {
    return worker[key]?.toString();
  }
  return null;
}
