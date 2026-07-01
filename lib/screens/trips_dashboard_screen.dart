import 'package:flutter/material.dart';
import '../models/models.dart';
import '../widgets/modern_sidebar.dart';
import 'add_trip_screen.dart';
import 'trip_detail_screen.dart';
import '../state/app_state.dart';

class TripsDashboardScreen extends StatefulWidget {
  const TripsDashboardScreen({super.key});

  @override
  State<TripsDashboardScreen> createState() => _TripsDashboardScreenState();
}

class _TripsDashboardScreenState extends State<TripsDashboardScreen> {
  String? _selectedMonth;
  String _selectedYear = DateTime.now().year.toString();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    AppState.instance.loadTrips(month: _selectedMonth, year: _selectedYear);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      drawer: const ModernSidebar(currentRoute: 'Trips'),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          'Trips Dashboard',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTripScreen()),
          );
        },
        backgroundColor: const Color(0xFF2575FC),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: AnimatedBuilder(
        animation: AppState.instance,
        builder: (context, child) {
          final trips = AppState.instance.trips;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  children: [
                    const Text('Filter:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 16),
                    DropdownButton<String?>(
                      value: _selectedMonth,
                      hint: const Text('All Months'),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('All Months')),
                        DropdownMenuItem(value: '01', child: Text('Jan')),
                        DropdownMenuItem(value: '02', child: Text('Feb')),
                        DropdownMenuItem(value: '03', child: Text('Mar')),
                        DropdownMenuItem(value: '04', child: Text('Apr')),
                        DropdownMenuItem(value: '05', child: Text('May')),
                        DropdownMenuItem(value: '06', child: Text('Jun')),
                        DropdownMenuItem(value: '07', child: Text('Jul')),
                        DropdownMenuItem(value: '08', child: Text('Aug')),
                        DropdownMenuItem(value: '09', child: Text('Sep')),
                        DropdownMenuItem(value: '10', child: Text('Oct')),
                        DropdownMenuItem(value: '11', child: Text('Nov')),
                        DropdownMenuItem(value: '12', child: Text('Dec')),
                      ],
                      onChanged: (val) {
                        setState(() => _selectedMonth = val);
                        _loadData();
                      },
                    ),
                    const SizedBox(width: 16),
                    DropdownButton<String>(
                      value: _selectedYear,
                      items: List.generate(5, (index) {
                        final y = (DateTime.now().year - 3 + index).toString();
                        return DropdownMenuItem(value: y, child: Text(y));
                      }),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedYear = val);
                          _loadData();
                        }
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _buildTripsList(trips),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTripsList(List<Trip> trips) {
    if (AppState.instance.isLoadingTrips) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF2575FC)));
    }
    
    if (AppState.instance.tripError != null) {
      return Center(child: Text("Error: ${AppState.instance.tripError}", style: const TextStyle(color: Colors.red)));
    }

    if (trips.isEmpty) {
      return const Center(child: Text("No trips found.", style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24.0),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        final trip = trips[index];
        final driverName = trip.driverObj?.name ?? trip.driverName ?? 'No Driver';
        final vehicleName = trip.vehicleObj?.displayName ?? trip.vehicleNumber ?? 'No Vehicle';
        
        final dateStr = '${trip.tripDate.year}-${trip.tripDate.month.toString().padLeft(2, '0')}-${trip.tripDate.day.toString().padLeft(2, '0')}';
        
        return InkWell(
          onTap: () {
             Navigator.push(
               context,
               MaterialPageRoute(builder: (context) => TripDetailScreen(tripId: trip.id)),
             );
          },
          child: _buildTripCard(
            trip.tripLocation,
            dateStr,
            trip.status,
            '${trip.numberOfTrays} Trays',
            '$driverName • $vehicleName'
          ),
        );
      },
    );
  }

  Widget _buildTripCard(String title, String date, String status, String trays, String details) {
    Color statusColor = status == 'COMPLETED' ? Colors.green : (status == 'IN_PROGRESS' ? Colors.orange : Colors.grey);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(date, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Text(trays, style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              const Icon(Icons.person_outline, color: Colors.grey, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  details,
                  style: const TextStyle(color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
