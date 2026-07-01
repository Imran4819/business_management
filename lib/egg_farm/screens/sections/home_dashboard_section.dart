import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/egg_farm_models.dart';
import '../../state/egg_farm_provider.dart';
import '../../widgets/animated_counter.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_skeleton.dart';

class HomeDashboardSection extends StatelessWidget {
  const HomeDashboardSection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EggFarmProvider>(context);

    if (provider.isLoading) {
      return const _DashboardSkeleton();
    }

    final unreadAlerts = provider.unreadAlerts;
    final lowStockItems = provider.inventory.where((item) => item.isLowStock).toList();
    final visibleSheds = provider.isWorkerRole ? provider.assignedSheds : provider.sheds;

    return RefreshIndicator(
      onRefresh: provider.refreshData,
      color: const Color(0xFFFFB300),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, provider, unreadAlerts.length, lowStockItems.length),
              if (provider.errorMessage != null) ...[
                const SizedBox(height: 12),
                _buildErrorBanner(context, provider.errorMessage!),
              ],
              const SizedBox(height: 16),
              _buildAlertBanner(context, provider),
              const SizedBox(height: 20),
              _buildSectionTitle(context, 'Today at a glance'),
              const SizedBox(height: 12),
              _buildSummaryGrid(context, provider),
              const SizedBox(height: 20),
              _buildSectionTitle(context, 'Farm health'),
              const SizedBox(height: 12),
              _buildHealthCard(context, provider),
              const SizedBox(height: 20),
              _buildSectionTitle(context, 'Shed status'),
              const SizedBox(height: 12),
              if (visibleSheds.isEmpty)
                EmptyState(
                  icon: Icons.egg_outlined,
                  title: provider.isWorkerRole ? 'No farm assigned yet' : 'No shed records yet',
                  description: provider.isWorkerRole
                      ? 'Ask the business owner to assign a farm to your worker account.'
                      : 'Once the API returns shed data, it will appear here automatically.',
                  actionLabel: 'Refresh',
                  onActionPressed: () {
                    provider.refreshData();
                  },
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: visibleSheds.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final shed = visibleSheds[index];
                    return _buildShedCard(context, shed, provider.isDarkMode);
                  },
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    EggFarmProvider provider,
    int alertCount,
    int lowStockCount,
  ) {
    final isDark = provider.isDarkMode;
    final pendingPayments = provider.totalPendingPayments;
    final visibleSheds = provider.isWorkerRole ? provider.assignedSheds : provider.sheds;
    final farmName = visibleSheds.isNotEmpty ? visibleSheds.first.name : 'SwapnShobha Eggs Farm';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.06),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.16 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB300).withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.egg_rounded,
              color: Color(0xFFFF8F00),
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  farmName,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Production, sales and shed activity in one simple view',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    color: isDark ? Colors.white70 : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildStatusChip(
                      context,
                      label: 'Low stock: $lowStockCount',
                      icon: Icons.inventory_2_outlined,
                      color: lowStockCount > 0 ? Colors.orange : Colors.green,
                    ),
                    _buildStatusChip(
                      context,
                      label: 'Pending: \$${pendingPayments.toStringAsFixed(2)}',
                      icon: Icons.payments_outlined,
                      color: pendingPayments > 0 ? Colors.blue : Colors.green,
                    ),
                    _buildStatusChip(
                      context,
                      label: 'Alerts: $alertCount',
                      icon: Icons.notifications_none_rounded,
                      color: alertCount > 0 ? Colors.red : Colors.green,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: () {
                  provider.refreshData();
                },
                icon: Icon(
                  Icons.refresh_rounded,
                  color: isDark ? Colors.white70 : const Color(0xFF475569),
                ),
              ),
              IconButton(
                onPressed: () => _showAlertsSheet(context, provider),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      color: isDark ? Colors.white70 : const Color(0xFF475569),
                    ),
                    if (alertCount > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '$alertCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(BuildContext context, String message) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF7F1D1D),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertBanner(BuildContext context, EggFarmProvider provider) {
    final isDark = provider.isDarkMode;
    final alerts = provider.unreadAlerts;

    if (alerts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(isDark ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.green.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.green,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'No active alerts. The farm looks stable right now.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF14532D),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final alert = alerts.first;
    final alertStyle = _alertStyle(alert.severity);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _showAlertsSheet(context, provider),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: alertStyle.color.withOpacity(isDark ? 0.16 : 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: alertStyle.color.withOpacity(0.22)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: alertStyle.color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(alertStyle.icon, color: alertStyle.color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alert.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    alert.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white70 : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Open',
              style: TextStyle(
                color: alertStyle.color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        fontSize: 18,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildSummaryGrid(BuildContext context, EggFarmProvider provider) {
    final isDark = provider.isDarkMode;

    final cards = [
      _MetricCardData(
        title: 'Eggs Collected',
        value: provider.totalEggsProducedToday,
        suffix: ' pcs',
        icon: Icons.egg_rounded,
        fill: isDark ? const Color(0xFF3A2A1A) : const Color(0xFFFFF6E0),
        iconColor: const Color(0xFFFF8F00),
        textColor: isDark ? Colors.amber.shade100 : const Color(0xFF7C4A14),
      ),
      _MetricCardData(
        title: 'Eggs Sold',
        value: provider.totalEggsSoldToday,
        suffix: ' pcs',
        icon: Icons.shopping_basket_rounded,
        fill: isDark ? const Color(0xFF172554) : const Color(0xFFEAF3FF),
        iconColor: const Color(0xFF2563EB),
        textColor: isDark ? Colors.blue.shade100 : const Color(0xFF1E40AF),
      ),
      _MetricCardData(
        title: 'Revenue',
        value: provider.revenueToday,
        prefix: '\$',
        isDecimal: true,
        icon: Icons.payments_rounded,
        fill: isDark ? const Color(0xFF112E23) : const Color(0xFFEAF7EE),
        iconColor: const Color(0xFF16A34A),
        textColor: isDark ? Colors.green.shade100 : const Color(0xFF166534),
      ),
      _MetricCardData(
        title: 'Net Profit',
        value: provider.netProfitToday,
        prefix: '\$',
        isDecimal: true,
        icon: Icons.trending_up_rounded,
        fill: isDark ? const Color(0xFF0F2E2E) : const Color(0xFFE6F6F5),
        iconColor: const Color(0xFF0F766E),
        textColor: isDark ? Colors.teal.shade100 : const Color(0xFF115E59),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.35,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return _MetricCard(card: card);
      },
    );
  }

  Widget _buildHealthCard(BuildContext context, EggFarmProvider provider) {
    final isDark = provider.isDarkMode;
    final avgMortality = provider.averageMortalityRate;
    final mortalityColor = avgMortality > 0.5 ? Colors.red : Colors.green;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.06),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.16 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildHealthMetric(
                  context,
                  title: 'Active Birds',
                  value: '${provider.totalActiveBirds}',
                  icon: Icons.pets_rounded,
                  color: Colors.green,
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
              ),
              Expanded(
                child: _buildHealthMetric(
                  context,
                  title: 'Sick Birds',
                  value: '${provider.totalSickBirds}',
                  icon: Icons.healing_rounded,
                  color: Colors.orange,
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
              ),
              Expanded(
                child: _buildHealthMetric(
                  context,
                  title: 'Mortality Rate',
                  value: '${avgMortality.toStringAsFixed(2)}%',
                  icon: Icons.monitor_heart_outlined,
                  color: mortalityColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(
            height: 1,
            color: (isDark ? Colors.white : Colors.black).withOpacity(0.08),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMiniInfoTile(
                  context,
                  label: 'Feed cost today',
                  value: '\$${provider.feedCostToday.toStringAsFixed(2)}',
                  icon: Icons.feed_rounded,
                  color: const Color(0xFF8D6E63),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniInfoTile(
                  context,
                  label: 'Pending payments',
                  value: '\$${provider.totalPendingPayments.toStringAsFixed(2)}',
                  icon: Icons.receipt_long_rounded,
                  color: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHealthMetric(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 11,
            color: isDark ? Colors.white70 : const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniInfoTile(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.04) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.white60 : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShedCard(BuildContext context, ShedDetail shed, bool isDark) {
    final healthState = _shedHealthState(shed);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: healthState.color.withOpacity(isDark ? 0.28 : 0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.14 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: healthState.color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(healthState.icon, color: healthState.color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shed.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Live shed conditions and flock status',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: healthState.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  healthState.label,
                  style: TextStyle(
                    color: healthState.color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildShedMetric(
                  context,
                  icon: Icons.pets_rounded,
                  value: '${shed.activeBirds}',
                  label: 'Active',
                ),
              ),
              Expanded(
                child: _buildShedMetric(
                  context,
                  icon: Icons.healing_rounded,
                  value: '${shed.sickBirds}',
                  label: 'Sick',
                ),
              ),
              Expanded(
                child: _buildShedMetric(
                  context,
                  icon: Icons.thermostat_rounded,
                  value: '${shed.temperature.toStringAsFixed(1)} C',
                  label: 'Temp',
                ),
              ),
              Expanded(
                child: _buildShedMetric(
                  context,
                  icon: Icons.water_drop_rounded,
                  value: '${shed.humidity.toStringAsFixed(0)}%',
                  label: 'Humidity',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.feed_rounded,
                size: 16,
                color: isDark ? Colors.white60 : const Color(0xFF8D6E63),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: shed.feedAvailabilityPct / 100,
                    minHeight: 7,
                    backgroundColor:
                        (isDark ? Colors.white : Colors.black).withOpacity(0.08),
                    color: shed.feedAvailabilityPct < 90
                        ? Colors.orange
                        : Colors.green,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${shed.feedAvailabilityPct.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : const Color(0xFF475569),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                shed.waterFlowOk ? Icons.water_drop_outlined : Icons.warning_amber_rounded,
                size: 15,
                color: shed.waterFlowOk ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 6),
              Text(
                shed.waterFlowOk ? 'Water flow normal' : 'Water flow attention needed',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: shed.waterFlowOk ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShedMetric(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: isDark ? Colors.white60 : Colors.grey),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? Colors.white60 : const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  _ShedHealthInfo _shedHealthState(ShedDetail shed) {
    if (!shed.waterFlowOk || shed.sickBirds > 10 || shed.mortalityCount > 2) {
      return _ShedHealthInfo(
        color: Colors.red,
        label: 'Attention',
        icon: Icons.warning_amber_rounded,
      );
    }
    if (shed.sickBirds > 0 || shed.feedAvailabilityPct < 90) {
      return _ShedHealthInfo(
        color: Colors.orange,
        label: 'Watch',
        icon: Icons.info_outline_rounded,
      );
    }
    return _ShedHealthInfo(
      color: Colors.green,
      label: 'Healthy',
      icon: Icons.check_circle_outline_rounded,
    );
  }

  _AlertStyleInfo _alertStyle(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.high:
        return _AlertStyleInfo(
          color: Colors.red,
          icon: Icons.warning_amber_rounded,
        );
      case AlertSeverity.medium:
        return _AlertStyleInfo(
          color: Colors.orange,
          icon: Icons.error_outline_rounded,
        );
      case AlertSeverity.low:
        return _AlertStyleInfo(
          color: Colors.blue,
          icon: Icons.notifications_none_rounded,
        );
    }
  }

  Widget _buildStatusChip(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showAlertsSheet(BuildContext context, EggFarmProvider provider) {
    final isDark = provider.isDarkMode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF111827) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Consumer<EggFarmProvider>(
              builder: (context, prov, child) {
                final alerts = prov.alerts;
                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.72,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: (isDark ? Colors.white : Colors.black).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Farm Alerts',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : const Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: alerts.isEmpty
                                ? null
                                : () {
                                    prov.markAllAlertsAsRead();
                                  },
                            child: const Text('Mark all read'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (alerts.isEmpty)
                        Expanded(
                          child: Center(
                            child: Text(
                              'No alerts right now.',
                              style: TextStyle(
                                color: isDark ? Colors.white70 : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: ListView.separated(
                            itemCount: alerts.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final alert = alerts[index];
                              final alertStyle = _alertStyle(alert.severity);

                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: alert.isRead
                                    ? null
                                    : () {
                                        prov.markAlertAsRead(alert.id);
                                      },
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: alertStyle.color.withOpacity(isDark ? 0.14 : 0.08),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: alertStyle.color.withOpacity(0.18)),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: alertStyle.color.withOpacity(0.12),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(alertStyle.icon, color: alertStyle.color, size: 18),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              alert.title,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: isDark ? Colors.white : const Color(0xFF1E293B),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              alert.description,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: isDark ? Colors.white70 : const Color(0xFF64748B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!alert.isRead)
                                          Text(
                                            'New',
                                            style: TextStyle(
                                            color: alertStyle.color,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _ShedHealthInfo {
  final Color color;
  final String label;
  final IconData icon;

  const _ShedHealthInfo({
    required this.color,
    required this.label,
    required this.icon,
  });
}

class _AlertStyleInfo {
  final Color color;
  final IconData icon;

  const _AlertStyleInfo({
    required this.color,
    required this.icon,
  });
}

class _MetricCardData {
  final String title;
  final num value;
  final String prefix;
  final String suffix;
  final bool isDecimal;
  final IconData icon;
  final Color fill;
  final Color iconColor;
  final Color textColor;

  _MetricCardData({
    required this.title,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.isDecimal = false,
    required this.icon,
    required this.fill,
    required this.iconColor,
    required this.textColor,
  });
}

class _MetricCard extends StatelessWidget {
  final _MetricCardData card;

  const _MetricCard({required this.card});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card.fill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: card.iconColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.12 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  card.title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: card.textColor.withOpacity(0.8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: card.iconColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(card.icon, size: 18, color: card.iconColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedCounter(
            value: card.value,
            prefix: card.prefix,
            suffix: card.suffix,
            isDecimal: card.isDecimal,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: card.textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Live from API',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: card.textColor.withOpacity(0.65),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                ShimmerSkeleton(width: 52, height: 52, borderRadius: 26),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerSkeleton(width: 160, height: 18),
                      SizedBox(height: 8),
                      ShimmerSkeleton(width: 220, height: 12),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          ShimmerSkeleton(width: 76, height: 26, borderRadius: 999),
                          SizedBox(width: 8),
                          ShimmerSkeleton(width: 92, height: 26, borderRadius: 999),
                          SizedBox(width: 8),
                          ShimmerSkeleton(width: 70, height: 26, borderRadius: 999),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const ShimmerSkeleton(width: double.infinity, height: 64, borderRadius: 18),
            const SizedBox(height: 20),
            const ShimmerSkeleton(width: 150, height: 18),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.35,
              ),
              itemCount: 4,
              itemBuilder: (context, index) => const DashboardCardSkeleton(),
            ),
            const SizedBox(height: 20),
            const ShimmerSkeleton(width: 110, height: 18),
            const SizedBox(height: 12),
            const ShimmerSkeleton(width: double.infinity, height: 148, borderRadius: 22),
            const SizedBox(height: 20),
            const ShimmerSkeleton(width: 110, height: 18),
            const SizedBox(height: 12),
            const DashboardListSkeleton(),
          ],
        ),
      ),
    );
  }
}
