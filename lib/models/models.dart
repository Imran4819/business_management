class Driver {
  final String id;
  final String name;
  final String phoneNumber;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Driver({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.status = 'ACTIVE',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) ?? DateTime.now() : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) ?? DateTime.now() : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'phone_number': phoneNumber,
      'status': status,
    };
    return map;
  }
}

class Vehicle {
  final String id;
  final String vehicleNumber;
  final String vehicleType;
  final String brand;
  final String model;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Vehicle({
    required this.id,
    required this.vehicleNumber,
    required this.vehicleType,
    required this.brand,
    required this.model,
    this.status = 'ACTIVE',
    required this.createdAt,
    required this.updatedAt,
  });

  String get displayName => '$brand $model ($vehicleNumber)';

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id']?.toString() ?? '',
      vehicleNumber: json['vehicle_number']?.toString() ?? '',
      vehicleType: json['vehicle_type']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      model: json['model']?.toString() ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) ?? DateTime.now() : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) ?? DateTime.now() : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'vehicle_number': vehicleNumber,
      'vehicle_type': vehicleType,
      'brand': brand,
      'status': status,
    };
    if (model.isNotEmpty) map['model'] = model;
    return map;
  }
}

class Trip {
  final String id;
  final DateTime tripDate;
  final String tripLocation;
  final String? driverName;
  final String? driverId;
  final String? vehicleId;
  final String? vehicleNumber;
  final int numberOfTrays;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  final Driver? driverObj;
  final Vehicle? vehicleObj;

  Trip({
    required this.id,
    required this.tripDate,
    required this.tripLocation,
    this.driverName,
    this.driverId,
    this.vehicleId,
    this.vehicleNumber,
    required this.numberOfTrays,
    this.status = 'ACTIVE',
    required this.createdAt,
    required this.updatedAt,
    this.driverObj,
    this.vehicleObj,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id']?.toString() ?? '',
      tripDate: json['trip_date'] != null ? DateTime.tryParse(json['trip_date']) ?? DateTime.now() : DateTime.now(),
      tripLocation: json['trip_location']?.toString() ?? '',
      driverId: json['driver_id']?.toString(),
      driverName: json['driver_name']?.toString(),
      vehicleId: json['vehicle_id']?.toString(),
      vehicleNumber: json['vehicle_number']?.toString(),
      numberOfTrays: json['number_of_trays'] is int ? json['number_of_trays'] : int.tryParse(json['number_of_trays']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? 'PENDING',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) ?? DateTime.now() : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) ?? DateTime.now() : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'trip_date': tripDate.toIso8601String(),
      'trip_location': tripLocation,
      'number_of_trays': numberOfTrays,
      'status': status,
    };
    if (driverId != null && driverId!.isNotEmpty) map['driver_id'] = driverId;
    if (vehicleId != null && vehicleId!.isNotEmpty) map['vehicle_id'] = vehicleId;
    return map;
  }
}
