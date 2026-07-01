import 'package:flutter/material.dart';
import '../screens/dashboard_screen.dart';
import '../screens/login_screen.dart';
import '../screens/map_dashboard_screen.dart';
import '../screens/trips_dashboard_screen.dart';
import '../screens/vehicle_dashboard_screen.dart';
import '../services/auth_service.dart';
import '../egg_farm/screens/egg_farm_main_screen.dart';

class ModernSidebar extends StatefulWidget {
  final String currentRoute;

  const ModernSidebar({super.key, this.currentRoute = 'Dashboard'});

  @override
  State<ModernSidebar> createState() => _ModernSidebarState();
}

class _ModernSidebarState extends State<ModernSidebar> {
  String _userName = 'User';
  String _userRole = 'BusinessOwner';

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    final name = await AuthService.getUserName();
    final role = await AuthService.getUserRole();
    if (mounted) {
      setState(() {
        if (name != null && name.isNotEmpty) {
          _userName = name;
        }
        if (role != null && role.isNotEmpty) {
          _userRole = role;
        }
      });
    }
  }

  String _getRoleDisplayName(String role) {
    switch (role.toLowerCase()) {
      case 'superadmin':
        return 'Role: Super Admin';
      case 'admin':
        return 'Role: Admin';
      case 'businessowner':
        return 'Role: Business Owner';
      case 'worker':
        return 'Role: Worker';
      default:
        return 'Role: User';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWorker = _userRole.toLowerCase() == 'worker';

    return Drawer(
      backgroundColor: const Color(0xFF1A1D26),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Profile Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.blue.withOpacity(0.2),
                    child: const Icon(Icons.person, color: Colors.blue, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getRoleDisplayName(_userRole),
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 20),
            
            // Menu Items
            if (!isWorker) ...[
              _buildMenuItem(
                context,
                icon: Icons.people_alt_rounded,
                title: 'Drivers',
                isSelected: widget.currentRoute == 'Dashboard' || widget.currentRoute == 'Drivers',
                onTap: () {
                  if (widget.currentRoute != 'Dashboard' && widget.currentRoute != 'Drivers') {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const DashboardScreen()),
                    );
                  } else {
                    Navigator.pop(context); // close drawer
                  }
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.directions_car_rounded,
                title: 'Trips',
                isSelected: widget.currentRoute == 'My Trips' || widget.currentRoute == 'Trips',
                onTap: () {
                  if (widget.currentRoute != 'My Trips' && widget.currentRoute != 'Trips') {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const TripsDashboardScreen()),
                    );
                  } else {
                    Navigator.pop(context); // close drawer
                  }
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.map_rounded,
                title: 'Maps',
                isSelected: widget.currentRoute == 'Maps' || widget.currentRoute == 'Map',
                onTap: () {
                  if (widget.currentRoute != 'Maps' && widget.currentRoute != 'Map') {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const MapDashboardScreen()),
                    );
                  } else {
                    Navigator.pop(context); // close drawer
                  }
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.local_taxi_rounded,
                title: 'Vehicles',
                isSelected: widget.currentRoute == 'My Vehicles' || widget.currentRoute == 'Vehicles',
                onTap: () {
                  if (widget.currentRoute != 'My Vehicles' && widget.currentRoute != 'Vehicles') {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const VehicleDashboardScreen()),
                    );
                  } else {
                    Navigator.pop(context); // close drawer
                  }
                },
              ),
            ],
            _buildMenuItem(
              context,
              icon: Icons.egg_rounded,
              title: 'Egg Farm',
              isSelected: widget.currentRoute == 'Egg Farm',
              onTap: () {
                if (widget.currentRoute != 'Egg Farm') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const EggFarmMainScreen()),
                  );
                } else {
                  Navigator.pop(context); // close drawer
                }
              },
            ),
            if (!isWorker) ...[
              _buildMenuItem(
                context,
                icon: Icons.account_balance_wallet_rounded,
                title: 'Earnings',
                isSelected: widget.currentRoute == 'Earnings',
                onTap: () {},
              ),
              _buildMenuItem(
                context,
                icon: Icons.settings_rounded,
                title: 'Settings',
                isSelected: widget.currentRoute == 'Settings',
                onTap: () {},
              ),
            ],
            
            const Spacer(),
            const Divider(color: Colors.white24, height: 1),
            // Logout
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.w600),
              ),
              onTap: () async {
                await AuthService.logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? Colors.blue : Colors.white70,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.blue : Colors.white70,
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
