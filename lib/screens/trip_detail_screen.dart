import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../widgets/custom_button.dart';

class TripDetailScreen extends StatefulWidget {
  final String tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  Trip? _trip;
  bool _isLoading = true;
  String? _error;
  bool _isProcessingAction = false;

  @override
  void initState() {
    super.initState();
    _fetchTrip();
  }

  Future<void> _fetchTrip() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final trip = await ApiService.getTripById(widget.tripId);
      if (!mounted) return;
      setState(() {
        _trip = trip;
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
    if (_trip == null) return;
    
    final newStatus = _trip!.status == 'PENDING' ? 'IN_PROGRESS' : (_trip!.status == 'IN_PROGRESS' ? 'COMPLETED' : 'PENDING');
    setState(() => _isProcessingAction = true);

    final success = await AppState.instance.updateTrip(_trip!.id, newStatus, _trip!.numberOfTrays);
    
    if (!mounted) return;

    if (success) {
      setState(() {
        _trip = Trip(
          id: _trip!.id,
          tripDate: _trip!.tripDate,
          tripLocation: _trip!.tripLocation,
          driverName: _trip!.driverName,
          driverId: _trip!.driverId,
          vehicleId: _trip!.vehicleId,
          vehicleNumber: _trip!.vehicleNumber,
          numberOfTrays: _trip!.numberOfTrays,
          status: newStatus,
          createdAt: _trip!.createdAt,
          updatedAt: DateTime.now(),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status updated successfully')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update status')));
    }
    setState(() => _isProcessingAction = false);
  }

  Future<void> _updateTrays() async {
    if (_trip == null) return;
    
    final controller = TextEditingController(text: _trip!.numberOfTrays.toString());
    
    final newTraysStr = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Trays'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Number of Trays'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Update')),
        ],
      ),
    );

    if (newTraysStr == null) return;
    final newTrays = int.tryParse(newTraysStr);
    if (newTrays == null) return;

    setState(() => _isProcessingAction = true);

    final success = await AppState.instance.updateTrip(_trip!.id, _trip!.status, newTrays);
    
    if (!mounted) return;

    if (success) {
      setState(() {
        _trip = Trip(
          id: _trip!.id,
          tripDate: _trip!.tripDate,
          tripLocation: _trip!.tripLocation,
          driverName: _trip!.driverName,
          driverId: _trip!.driverId,
          vehicleId: _trip!.vehicleId,
          vehicleNumber: _trip!.vehicleNumber,
          numberOfTrays: newTrays,
          status: _trip!.status,
          createdAt: _trip!.createdAt,
          updatedAt: DateTime.now(),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trays updated successfully')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update trays')));
    }
    setState(() => _isProcessingAction = false);
  }

  Future<void> _deleteTrip() async {
    if (_trip == null) return;
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trip'),
        content: const Text('Are you sure you want to completely delete this trip?'),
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

    final success = await AppState.instance.deleteTrip(_trip!.id);
    
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip deleted successfully')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete trip')));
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
        title: const Text('Trip Details', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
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
                ElevatedButton(onPressed: _fetchTrip, child: const Text('Retry'))
              ],
            ))
          : _buildTripInfo(),
    );
  }

  Widget _buildTripInfo() {
    if (_trip == null) return const SizedBox();
    final t = _trip!;

    Color statusColor = t.status == 'COMPLETED' ? Colors.green : (t.status == 'IN_PROGRESS' ? Colors.orange : Colors.grey);
    final dateStr = '${t.tripDate.year}-${t.tripDate.month.toString().padLeft(2, '0')}-${t.tripDate.day.toString().padLeft(2, '0')}';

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
              child: const Icon(Icons.local_shipping, size: 64, color: Colors.blue),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(t.tripLocation, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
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
                t.status,
                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 48),
          
          _buildInfoRow(Icons.calendar_today, 'Trip Date', dateStr),
          const Divider(height: 32),
          _buildInfoRow(Icons.person, 'Driver', t.driverName?.isNotEmpty == true ? t.driverName! : 'Not assigned'),
          const Divider(height: 32),
          _buildInfoRow(Icons.directions_car, 'Vehicle Number', t.vehicleNumber?.isNotEmpty == true ? t.vehicleNumber! : 'Not assigned'),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildInfoRow(Icons.inventory, 'Trays', '${t.numberOfTrays}')),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: _updateTrays,
              ),
            ],
          ),
          
          const SizedBox(height: 64),
          
          if (_isProcessingAction)
            const Center(child: CircularProgressIndicator(color: Color(0xFF2575FC)))
          else
            Column(
              children: [
                if (t.status == 'PENDING')
                  CustomButton(
                    text: 'Start Trip',
                    icon: Icons.play_arrow,
                    colors: const [Color(0xFF2575FC), Color(0xFF1A5AD6)],
                    onPressed: _toggleStatus,
                  )
                else if (t.status == 'IN_PROGRESS')
                  CustomButton(
                    text: 'Complete Trip',
                    icon: Icons.check_circle,
                    colors: const [Colors.green, Color(0xFF1B5E20)],
                    onPressed: _toggleStatus,
                  )
                else
                  const CustomButton(
                    text: 'Trip Completed',
                    icon: Icons.verified,
                    onPressed: null,
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton(
                    onPressed: _deleteTrip,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Delete Trip', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
        ),
      ],
    );
  }
}
