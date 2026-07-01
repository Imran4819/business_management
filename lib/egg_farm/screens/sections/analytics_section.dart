import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../state/egg_farm_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/loading_skeleton.dart';

class AnalyticsSection extends StatefulWidget {
  const AnalyticsSection({super.key});

  @override
  State<AnalyticsSection> createState() => _AnalyticsSectionState();
}

class _AnalyticsSectionState extends State<AnalyticsSection> {
  int _activeChartIndex = 0; // 0: Production, 1: Profit/Rev, 2: Feed

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EggFarmProvider>(context);
    final isDark = provider.isDarkMode;

    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            ShimmerSkeleton(
              width: double.infinity,
              height: 60,
              borderRadius: 20,
            ),
            SizedBox(height: 24),
            ShimmerSkeleton(
              width: double.infinity,
              height: 260,
              borderRadius: 24,
            ),
            SizedBox(height: 24),
            Expanded(child: DashboardListSkeleton()),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChartTabs(isDark),
              const SizedBox(height: 16),
              _buildActiveChartCard(provider, isDark),
              const SizedBox(height: 20),
              _buildWeeklySummaryCard(provider, isDark),
              const SizedBox(height: 20),
              _buildFeedPieCard(provider, isDark),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartTabs(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabButton('Production', 0)),
          Expanded(child: _buildTabButton('Finance', 1)),
          Expanded(child: _buildTabButton('Feed usage', 2)),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    final isSelected = _activeChartIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeChartIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFB300) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              fontSize: 12,
              color: isSelected ? const Color(0xFF3E2723) : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveChartCard(EggFarmProvider provider, bool isDark) {
    String title = '';
    String subtitle = '';
    Widget chart = const SizedBox.shrink();

    switch (_activeChartIndex) {
      case 0:
        title = 'Daily Egg Production';
        subtitle = 'Collections over the last 7 days';
        chart = _buildLineChart(provider, isDark, isProfit: false);
        break;
      case 1:
        title = 'Revenue vs Expenses (Feed)';
        subtitle = 'Daily comparison of sales and estimated feed costs';
        chart = _buildBarChart(provider, isDark);
        break;
      case 2:
        title = 'Daily Net Profit Trend';
        subtitle = 'Operating profit margins after feed expenses';
        chart = _buildLineChart(provider, isDark, isProfit: true);
        break;
    }

    return GlassCard(
      opacity: 0.05,
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 24),
          SizedBox(height: 220, child: chart),
        ],
      ),
    );
  }

  Widget _buildWeeklySummaryCard(EggFarmProvider provider, bool isDark) {
    final now = DateTime.now();
    // Calculate total this week vs last week (simplified simulation)
    final thisWeekEggs = provider.productionLogs
        .where((log) => now.difference(log.date).inDays <= 7)
        .fold(0, (sum, log) => sum + log.eggsCollected);

    final lastWeekEggs = thisWeekEggs - 1450; // mock data comparison

    final diff = thisWeekEggs - lastWeekEggs;
    final isIncrease = diff >= 0;

    return GlassCard(
      opacity: 0.05,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Weekly Comparison',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'Production comparison with last week',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '${NumberFormat('#,###').format(thisWeekEggs)} eggs',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: (isIncrease ? Colors.green : Colors.red)
                            .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isIncrease
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            size: 10,
                            color: isIncrease ? Colors.green : Colors.red,
                          ),
                          Text(
                            ' ${((diff.abs() / lastWeekEggs) * 100).toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: isIncrease ? Colors.green : Colors.red,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'vs ${NumberFormat('#,###').format(lastWeekEggs)} last week',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.compare_arrows_rounded,
            color: Color(0xFFFFB300),
            size: 36,
          ),
        ],
      ),
    );
  }

  Widget _buildFeedPieCard(EggFarmProvider provider, bool isDark) {
    // Group feed consumed by sheds
    final feedMap = <String, double>{};
    for (var log in provider.productionLogs) {
      final shed = provider.sheds.firstWhere(
        (s) => s.id == log.shedId,
        orElse: () => provider.sheds.first,
      );
      feedMap[shed.name] = (feedMap[shed.name] ?? 0.0) + log.feedConsumedKg;
    }

    final double totalFeed = feedMap.values.fold(0.0, (sum, val) => sum + val);

    final colors = [
      const Color(0xFFFF8F00), // Amber
      const Color(0xFF2E7D32), // Green
      const Color(0xFF1565C0), // Blue
    ];

    int colorIndex = 0;
    final sections = feedMap.entries.map((entry) {
      final percent = totalFeed == 0 ? 0.0 : (entry.value / totalFeed) * 100;
      final c = colors[colorIndex % colors.length];
      colorIndex++;
      return PieChartSectionData(
        value: entry.value,
        title: '${percent.toStringAsFixed(0)}%',
        radius: 40,
        color: c,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return GlassCard(
      opacity: 0.05,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Feed Consumption Share',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'Cumulative feed consumption breakdown by shed',
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 120,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 28,
                      sections: sections,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: feedMap.entries.map((entry) {
                    final idx = feedMap.keys.toList().indexOf(entry.key);
                    final c = colors[idx % colors.length];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              entry.key,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${entry.value.toStringAsFixed(0)} kg',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(
    EggFarmProvider provider,
    bool isDark, {
    required bool isProfit,
  }) {
    // Extract last 7 days daily production totals
    final List<FlSpot> spots = [];
    final List<String> dates = [];

    final now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStr = DateFormat('Md').format(date);
      dates.add(dateStr);

      double val = 0.0;
      if (isProfit) {
        // Daily sales revenue
        final salesRev = provider.sales
            .where(
              (s) =>
                  s.date.year == date.year &&
                  s.date.month == date.month &&
                  s.date.day == date.day,
            )
            .fold(0.0, (sum, s) => sum + s.totalAmount);
        // Daily feed cost
        final feedConsumed = provider.productionLogs
            .where(
              (log) =>
                  log.date.year == date.year &&
                  log.date.month == date.month &&
                  log.date.day == date.day,
            )
            .fold(0.0, (sum, log) => sum + log.feedConsumedKg);
        val = salesRev - (feedConsumed * 0.35); // Revenue - feed costs
      } else {
        // Daily eggs production
        val = provider.productionLogs
            .where(
              (log) =>
                  log.date.year == date.year &&
                  log.date.month == date.month &&
                  log.date.day == date.day,
            )
            .fold(0.0, (sum, log) => sum + log.eggsCollected);
      }

      spots.add(FlSpot((6 - i).toDouble(), val));
    }

    final Color chartColor = isProfit
        ? const Color(0xFF2E7D32)
        : const Color(0xFFFF9F00);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.05),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < dates.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      dates[index],
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (value, meta) {
                String formatted = value.toInt().toString();
                if (value >= 1000) {
                  formatted = '${(value / 1000).toStringAsFixed(1)}k';
                }
                return Text(
                  formatted,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: 6,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: chartColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: chartColor.withOpacity(0.15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(EggFarmProvider provider, bool isDark) {
    final List<BarChartGroupData> barGroups = [];
    final List<String> dates = [];
    final now = DateTime.now();

    for (int i = 5; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStr = DateFormat('Md').format(date);
      dates.add(dateStr);

      // Revenue
      final salesRev = provider.sales
          .where(
            (s) =>
                s.date.year == date.year &&
                s.date.month == date.month &&
                s.date.day == date.day,
          )
          .fold(0.0, (sum, s) => sum + s.totalAmount);

      // Cost
      final feedConsumed = provider.productionLogs
          .where(
            (log) =>
                log.date.year == date.year &&
                log.date.month == date.month &&
                log.date.day == date.day,
          )
          .fold(0.0, (sum, log) => sum + log.feedConsumedKg);
      final feedCost = feedConsumed * 0.35;

      barGroups.add(
        BarChartGroupData(
          x: 5 - i,
          barRods: [
            BarChartRodData(
              toY: salesRev,
              color: const Color(0xFF2E7D32), // Revenue: Green
              width: 8,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
            BarChartRodData(
              toY: feedCost,
              color: const Color(0xFFD32F2F), // Expenses: Red
              width: 8,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 1200,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < dates.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      dates[index],
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                return Text(
                  '\$${value.toInt()}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: (isDark ? Colors.white : Colors.black).withOpacity(0.05),
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
      ),
    );
  }
}
