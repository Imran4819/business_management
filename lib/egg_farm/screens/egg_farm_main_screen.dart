import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../widgets/modern_sidebar.dart';
import '../state/egg_farm_provider.dart';
import 'sections/analytics_section.dart';
import 'sections/home_dashboard_section.dart';
import 'sections/inventory_section.dart';
import 'sections/production_section.dart';
import 'sections/sales_section.dart';
import 'sections/settings_section.dart';

class EggFarmMainScreen extends StatefulWidget {
  const EggFarmMainScreen({super.key});

  @override
  State<EggFarmMainScreen> createState() => _EggFarmMainScreenState();
}

class _EggFarmMainScreenState extends State<EggFarmMainScreen> {
  String _userRole = 'businessowner';
  bool _isLoadingRole = true;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final role = await AuthService.getUserRole();
    if (!mounted) return;

    setState(() {
      if (role != null && role.isNotEmpty) {
        _userRole = role;
      }
      _isLoadingRole = false;
    });

    Provider.of<EggFarmProvider>(context, listen: false).refreshData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingRole) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFFB300)),
        ),
      );
    }

    final provider = Provider.of<EggFarmProvider>(context);
    final theme = Theme.of(context);
    final isDark = provider.isDarkMode;
    final showAll = _userRole.toLowerCase() != 'worker';
    final isWorker = !showAll;

    final sections = showAll
        ? [
            const HomeDashboardSection(),
            ProductionSection(isWorker: isWorker),
            SalesSection(isWorker: isWorker),
            InventorySection(isWorker: isWorker),
            const AnalyticsSection(),
            const SettingsSection(),
          ]
        : [
            const HomeDashboardSection(),
            ProductionSection(isWorker: isWorker),
            SalesSection(isWorker: isWorker),
            InventorySection(isWorker: isWorker),
          ];

    final displayIndex = showAll
        ? provider.selectedSectionIndex
        : (provider.selectedSectionIndex > 3 ? 0 : provider.selectedSectionIndex);

    final backgroundColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final appBarColor = isDark ? const Color(0xFF111827) : Colors.white;

    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 768;

    return Theme(
      data: theme.copyWith(
        brightness: isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: backgroundColor,
        cardColor: isDark ? const Color(0xFF111827) : Colors.white,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: isDark ? Colors.white.withOpacity(0.04) : const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide(color: Color(0xFFFFB300), width: 1.5),
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: appBarColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0.5,
          leading: Builder(
            builder: (context) {
              return IconButton(
                icon: Icon(
                  Icons.menu_rounded,
                  color: isDark ? Colors.white70 : const Color(0xFF1E293B),
                ),
                onPressed: () => Scaffold.of(context).openDrawer(),
              );
            },
          ),
          title: Text(
            _getAppBarTitle(displayIndex, showAll),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
          actions: [
            IconButton(
              onPressed: provider.toggleTheme,
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                color: isDark ? Colors.white70 : const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
        drawer: const ModernSidebar(currentRoute: 'Egg Farm'),
        body: Row(
          children: [
            if (isLargeScreen) _buildNavRail(provider, displayIndex, showAll),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: sections[displayIndex],
              ),
            ),
          ],
        ),
        bottomNavigationBar: isLargeScreen
            ? null
            : SafeArea(
                top: false,
                child: _buildBottomNavBar(provider, displayIndex, showAll, isDark),
              ),
      ),
    );
  }

  String _getAppBarTitle(int index, bool showAll) {
    switch (index) {
      case 0:
        return 'Egg Farm Dashboard';
      case 1:
        return 'Egg Production';
      case 2:
        return 'Egg Sales';
      case 3:
        return 'Material Inventory';
      case 4:
        return showAll ? 'Charts & Analytics' : 'Egg Farm';
      case 5:
        return 'Farm Settings';
      default:
        return 'Egg Farm';
    }
  }

  Widget _buildNavRail(EggFarmProvider provider, int displayIndex, bool showAll) {
    return Container(
      margin: const EdgeInsets.only(left: 8, top: 8, bottom: 8),
      child: NavigationRail(
        selectedIndex: displayIndex,
        onDestinationSelected: provider.selectSection,
        backgroundColor: Colors.transparent,
        indicatorColor: const Color(0xFFFFB300).withOpacity(0.18),
        labelType: NavigationRailLabelType.all,
        selectedLabelTextStyle: const TextStyle(
          color: Color(0xFFFF8F00),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 11,
        ),
        destinations: showAll
            ? const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded, color: Color(0xFF1E293B)),
                  label: Text('Dashboard'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.egg_outlined),
                  selectedIcon: Icon(Icons.egg_rounded, color: Color(0xFF1E293B)),
                  label: Text('Production'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.shopping_cart_outlined),
                  selectedIcon: Icon(Icons.shopping_cart_rounded, color: Color(0xFF1E293B)),
                  label: Text('Sales'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2_rounded, color: Color(0xFF1E293B)),
                  label: Text('Inventory'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.analytics_outlined),
                  selectedIcon: Icon(Icons.analytics_rounded, color: Color(0xFF1E293B)),
                  label: Text('Analytics'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded, color: Color(0xFF1E293B)),
                  label: Text('Settings'),
                ),
              ]
            : const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded, color: Color(0xFF1E293B)),
                  label: Text('Dashboard'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.egg_outlined),
                  selectedIcon: Icon(Icons.egg_rounded, color: Color(0xFF1E293B)),
                  label: Text('Production'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.shopping_cart_outlined),
                  selectedIcon: Icon(Icons.shopping_cart_rounded, color: Color(0xFF1E293B)),
                  label: Text('Sales'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2_rounded, color: Color(0xFF1E293B)),
                  label: Text('Inventory'),
                ),
              ],
      ),
    );
  }

  Widget _buildBottomNavBar(
    EggFarmProvider provider,
    int displayIndex,
    bool showAll,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.24 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BottomNavigationBar(
          currentIndex: displayIndex,
          onTap: provider.selectSection,
          backgroundColor: Colors.transparent,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFFFF8F00),
          unselectedItemColor: Colors.grey.shade500,
          selectedFontSize: 11,
          unselectedFontSize: 10,
          elevation: 0,
          items: showAll
              ? const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard_outlined, size: 22),
                    activeIcon: Icon(Icons.dashboard_rounded, size: 22),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.egg_outlined, size: 22),
                    activeIcon: Icon(Icons.egg_rounded, size: 22),
                    label: 'Production',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.shopping_cart_outlined, size: 22),
                    activeIcon: Icon(Icons.shopping_cart_rounded, size: 22),
                    label: 'Sales',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.inventory_2_outlined, size: 22),
                    activeIcon: Icon(Icons.inventory_2_rounded, size: 22),
                    label: 'Inventory',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.analytics_outlined, size: 22),
                    activeIcon: Icon(Icons.analytics_rounded, size: 22),
                    label: 'Charts',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.settings_outlined, size: 22),
                    activeIcon: Icon(Icons.settings_rounded, size: 22),
                    label: 'Settings',
                  ),
                ]
              : const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard_outlined, size: 22),
                    activeIcon: Icon(Icons.dashboard_rounded, size: 22),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.egg_outlined, size: 22),
                    activeIcon: Icon(Icons.egg_rounded, size: 22),
                    label: 'Production',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.shopping_cart_outlined, size: 22),
                    activeIcon: Icon(Icons.shopping_cart_rounded, size: 22),
                    label: 'Sales',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.inventory_2_outlined, size: 22),
                    activeIcon: Icon(Icons.inventory_2_rounded, size: 22),
                    label: 'Inventory',
                  ),
                ],
        ),
      ),
    );
  }
}
