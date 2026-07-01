import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../widgets/custom_button.dart';

class VehicleDetailScreen extends StatefulWidget {
  final String vehicleId;

  const VehicleDetailScreen({super.key, required this.vehicleId});

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  Vehicle? _vehicle;
  bool _isLoading = true;
  String? _error;
  bool _isProcessingAction = false;

  @override
  void initState() {
    super.initState();
    _fetchVehicle();
  }

  Future<void> _fetchVehicle() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final vehicle = await ApiService.getVehicleById(widget.vehicleId);
      if (!mounted) return;
      setState(() {
        _vehicle = vehicle;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleStatus() async {
    if (_vehicle == null) return;
    
    final newStatus = _vehicle!.status == 'ACTIVE' ? 'INACTIVE' : 'ACTIVE';
    setState(() => _isProcessingAction = true);

    final success = await AppState.instance.updateVehicleStatus(_vehicle!.id, newStatus);
    
    if (!mounted) return;

    if (success) {
      setState(() {
        _vehicle = Vehicle(
          id: _vehicle!.id,
          vehicleNumber: _vehicle!.vehicleNumber,
          vehicleType: _vehicle!.vehicleType,
          brand: _vehicle!.brand,
          model: _vehicle!.model,
          status: newStatus,
          createdAt: _vehicle!.createdAt,
          updatedAt: DateTime.now(),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status updated successfully')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update status')));
    }
    setState(() => _isProcessingAction = false);
  }

  Future<void> _deleteVehicle() async {
    if (_vehicle == null) return;
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content: const Text('Are you sure you want to completely delete this vehicle?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Delete', style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isProcessingAction = true);

    final success = await AppState.instance.deleteVehicle(_vehicle!.id);
    
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vehicle deleted successfully')));
      Navigator.pop(context); // Go back to dashboard
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete vehicle')));
      setState(() => _isProcessingAction = false);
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
        title: const Text('Vehicle Details', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF2575FC)))
        : _error != null
          ? Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: $_error', style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _fetchVehicle, child: const Text('Retry'))
              ],
            ))
          : _buildVehicleInfo(),
    );
  }

  Widget _buildVehicleInfo() {
    if (_vehicle == null) return const SizedBox();
    final v = _vehicle!;

    Color statusColor = v.status == 'ACTIVE' ? Colors.green : Colors.grey;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.directions_car, size: 64, color: Colors.blue),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(v.displayName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                v.status,
                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 48),
          
          _buildInfoRow(Icons.pin, 'Vehicle Number', v.vehicleNumber),
          const Divider(height: 32),
          _buildInfoRow(Icons.local_shipping, 'Type', v.vehicleType),
          
          const SizedBox(height: 64),
          
          if (_isProcessingAction)
            const Center(child: CircularProgressIndicator(color: Color(0xFF2575FC)))
          else
            Column(
              children: [
                CustomButton(
                  text: v.status == 'ACTIVE' ? 'Set as Inactive' : 'Set as Active',
                  onPressed: _toggleStatus,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton(
                    onPressed: _deleteVehicle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Delete Vehicle', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        )
      ],
    );
  }
}
