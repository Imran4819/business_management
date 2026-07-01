import 'package:flutter/material.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _typeController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();

  bool _isSaving = false;

  Future<void> _saveVehicle() async {
    if (_numberController.text.isEmpty || _typeController.text.isEmpty || _brandController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields (Number, Type, Brand)')),
      );
      return;
    }

    final vehicle = Vehicle(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      vehicleNumber: _numberController.text.trim(),
      vehicleType: _typeController.text.trim(),
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      status: 'ACTIVE',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    setState(() => _isSaving = true);

    final success = await AppState.instance.addVehicle(vehicle);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vehicle added successfully!')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppState.instance.vehicleError ?? 'Failed to save vehicle')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Add New Vehicle', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vehicle Information', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            CustomTextField(controller: _numberController, hintText: 'Vehicle Number (e.g. MH-12-AB-1234) *', prefixIcon: Icons.pin),
            const SizedBox(height: 20),
            CustomTextField(controller: _typeController, hintText: 'Vehicle Type (e.g. Truck, Van) *', prefixIcon: Icons.local_shipping),
            const SizedBox(height: 20),
            CustomTextField(controller: _brandController, hintText: 'Brand (e.g. Tata, Mahindra) *', prefixIcon: Icons.factory),
            const SizedBox(height: 20),
            CustomTextField(controller: _modelController, hintText: 'Model', prefixIcon: Icons.directions_car),
            const SizedBox(height: 48),
            _isSaving 
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF2575FC)))
              : CustomButton(text: 'Save Vehicle', onPressed: _saveVehicle),
          ],
        ),
      ),
    );
  }
}
