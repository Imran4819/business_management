import 'package:flutter/material.dart';

import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class AddTripScreen extends StatefulWidget {
  const AddTripScreen({super.key});

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _traysController = TextEditingController();
  
  DateTime? _selectedDate;
  Driver? _selectedDriver;
  Vehicle? _selectedVehicle;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Load data if not already loaded
    if (AppState.instance.drivers.isEmpty) {
      AppState.instance.loadDrivers();
    }
    if (AppState.instance.vehicles.isEmpty) {
      AppState.instance.loadVehicles();
    }
  }

  Future<void> _saveTrip() async {
    if (_locationController.text.isEmpty || _selectedDate == null || _traysController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location, Date, and Trays are required')),
      );
      return;
    }

    final trays = int.tryParse(_traysController.text) ?? 0;

    final trip = Trip(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      tripDate: _selectedDate!,
      tripLocation: _locationController.text.trim(),
      numberOfTrays: trays,
      driverName: _selectedDriver?.name,
      driverId: _selectedDriver?.id,
      vehicleId: _selectedVehicle?.id,
      vehicleNumber: _selectedVehicle?.vehicleNumber,
      driverObj: _selectedDriver,
      vehicleObj: _selectedVehicle,
      status: 'PENDING',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    setState(() => _isSaving = true);

    final success = await AppState.instance.addTrip(trip);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip added successfully!')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppState.instance.tripError ?? 'Failed to save trip')));
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) => _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final drivers = AppState.instance.drivers;
    final vehicles = AppState.instance.vehicles;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87), onPressed: () => Navigator.pop(context)),
        title: const Text('Add New Trip', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Trip Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            
            // Date Picker
            InkWell(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.grey.shade600),
                    const SizedBox(width: 16),
                    Text(
                      _selectedDate == null ? 'Select Trip Date *' : '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}',
                      style: TextStyle(fontSize: 16, color: _selectedDate == null ? Colors.grey.shade400 : Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            CustomTextField(controller: _locationController, hintText: 'Trip Location *', prefixIcon: Icons.location_on),
            const SizedBox(height: 20),
            CustomTextField(controller: _traysController, hintText: 'Number of Trays *', prefixIcon: Icons.inventory_2, keyboardType: TextInputType.number),
            const SizedBox(height: 20),
            
            DropdownButtonFormField<Driver>(
              value: drivers.contains(_selectedDriver) ? _selectedDriver : null,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true, fillColor: Colors.white, prefixIcon: const Icon(Icons.person, color: Colors.grey),
                hintText: 'Select Driver', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
              items: drivers.map((d) => DropdownMenuItem(
                value: d,
                child: Text(
                  d.name,
                  overflow: TextOverflow.ellipsis,
                ),
              )).toList(),
              onChanged: (val) => setState(() => _selectedDriver = val),
            ),
            const SizedBox(height: 20),
            
            DropdownButtonFormField<Vehicle>(
              value: vehicles.contains(_selectedVehicle) ? _selectedVehicle : null,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true, fillColor: Colors.white, prefixIcon: const Icon(Icons.directions_car, color: Colors.grey),
                hintText: 'Select Vehicle', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
              items: vehicles.map((v) => DropdownMenuItem(
                value: v,
                child: Text(
                  v.displayName,
                  overflow: TextOverflow.ellipsis,
                ),
              )).toList(),
              onChanged: (val) => setState(() => _selectedVehicle = val),
            ),

            const SizedBox(height: 48),
            _isSaving 
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF2575FC)))
              : CustomButton(text: 'Save Trip', onPressed: _saveTrip),
          ],
        ),
      ),
    );
  }
}
