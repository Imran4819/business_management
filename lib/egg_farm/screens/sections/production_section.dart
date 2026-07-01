import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/egg_farm_models.dart';
import '../../state/egg_farm_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_skeleton.dart';

class ProductionSection extends StatefulWidget {
  final bool isWorker;
  const ProductionSection({super.key, this.isWorker = false});

  @override
  State<ProductionSection> createState() => _ProductionSectionState();
}

class _ProductionSectionState extends State<ProductionSection> {
  String _selectedShedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EggFarmProvider>(context);
    final isDark = provider.isDarkMode;
    final visibleSheds = widget.isWorker ? provider.assignedSheds : provider.sheds;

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
            Expanded(child: DashboardListSkeleton()),
          ],
        ),
      );
    }

    // Filter logs
    final filteredLogs = visibleSheds.isEmpty
        ? []
        : provider.productionLogs
            .where((log) {
              if (widget.isWorker &&
                  !visibleSheds.any((shed) => shed.id == log.shedId)) {
                return false;
              }
              if (_selectedShedFilter == 'All') return true;
              final shed = visibleSheds.firstWhere(
                (s) => s.id == log.shedId,
                orElse: () => visibleSheds.first,
              );
              return shed.name == _selectedShedFilter;
            })
            .toList()
            .reversed
            .toList(); // Newest first

    if (widget.isWorker && visibleSheds.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: provider.errorMessage != null
              ? EmptyState(
                  icon: Icons.wifi_off_rounded,
                  title: 'Unable to load farms',
                  description: provider.errorMessage!,
                  actionLabel: 'Refresh',
                  onActionPressed: () {
                    provider.refreshData();
                  },
                )
              : EmptyState(
                  icon: Icons.egg_outlined,
                  title: 'No farm assigned',
                  description:
                      'Your account is not linked to an egg farm yet. Ask the business owner to assign a farm using your worker ID.',
                  actionLabel: 'Refresh',
                  onActionPressed: () {
                    provider.refreshData();
                  },
                ),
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
              _buildSectionHeader(context, provider),
              const SizedBox(height: 16),
              _buildFilterTabs(context, visibleSheds),
              const SizedBox(height: 16),
              if (filteredLogs.isEmpty)
                EmptyState(
                  icon: Icons.egg_outlined,
                  title: 'No Production Logs Found',
                  description:
                      'No egg collection records are available for the selected shed filters.',
                  actionLabel: 'Log Egg Collection',
                  onActionPressed: () => _showAddLogDialog(context, provider),
                )
              else if (widget.isWorker)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredLogs.length,
                  itemBuilder: (context, index) {
                    final log = filteredLogs[index];
                    final shed = visibleSheds.firstWhere(
                      (s) => s.id == log.shedId,
                      orElse: () => visibleSheds.first,
                    );
                    return _buildLogCard(context, log, shed, isDark);
                  },
                )
              else
                _buildGroupedDateWiseLogs(context, provider, filteredLogs, visibleSheds, isDark),
              const SizedBox(height: 80), // spacer for scrolling
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddLogDialog(context, provider),
        backgroundColor: const Color(0xFFFFB300),
        foregroundColor: const Color(0xFF3E2723),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, EggFarmProvider provider) {
    final isDark = provider.isDarkMode;
    final subtitle = widget.isWorker
        ? 'Log collection data for your assigned farm only'
        : 'Historical log tracking for poultry batches';

    return GlassCard(
      opacity: 0.05,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Egg Collection Logs',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => _showAddLogDialog(context, provider),
            icon: const Icon(Icons.add_circle_outline, size: 16),
            label: const Text(
              'Log Today',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB300).withOpacity(0.15),
              foregroundColor: const Color(0xFFFF8F00),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(BuildContext context, List<ShedDetail> sheds) {
    final filters = ['All', ...sheds.map((s) => s.name)];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedShedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(
                filter,
                style: TextStyle(
                  color: isSelected
                      ? const Color(0xFF3E2723)
                      : (isDark ? Colors.white70 : const Color(0xFF475569)),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedShedFilter = filter;
                  });
                }
              },
              selectedColor: const Color(0xFFFFC107),
              backgroundColor: isDark
                  ? Colors.white.withOpacity(0.05)
                  : const Color(0xFFF1F5F9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide.none,
            ),
          );
        },
      ),
    );
  }

  Widget _buildGroupedDateWiseLogs(
    BuildContext context,
    EggFarmProvider provider,
    List<dynamic> filteredLogs,
    List<ShedDetail> visibleSheds,
    bool isDark,
  ) {
    // Group logs by date (yyyy-MM-dd)
    final Map<String, List<dynamic>> groupedMap = {};
    for (final log in filteredLogs) {
      final dateKey = DateFormat('yyyy-MM-dd').format(log.date);
      groupedMap.putIfAbsent(dateKey, () => []).add(log);
    }

    final dateKeys = groupedMap.keys.toList();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: dateKeys.length,
      itemBuilder: (context, index) {
        final dateStr = dateKeys[index];
        final dayLogs = groupedMap[dateStr]!;
        
        final date = DateTime.tryParse(dateStr) ?? dayLogs.first.date;
        final formattedGroupDate = DateFormat('EEEE, MMMM d, yyyy').format(date);

        final totalEggs = dayLogs.fold<int>(0, (sum, log) => sum + (log.eggsCollected as int));
        final traysInt = totalEggs ~/ 30;
        final remainingEggs = totalEggs % 30;
        
        String trayCountDesc = '';
        if (traysInt == 0) {
          trayCountDesc = '$totalEggs eggs';
        } else if (remainingEggs == 0) {
          trayCountDesc = '$traysInt ${traysInt == 1 ? 'tray' : 'trays'}';
        } else {
          trayCountDesc = '$traysInt ${traysInt == 1 ? 'tray' : 'trays'} & $remainingEggs ${remainingEggs == 1 ? 'egg' : 'eggs'}';
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.02) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                        : [const Color(0xFFFFFDF5), const Color(0xFFFFF8E1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark ? Colors.white10 : const Color(0xFFFFF0C2),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formattedGroupDate,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: isDark ? Colors.white : const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Daily Production Summary (30 eggs = 1 tray)',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.white60 : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB300).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🥚 ', style: TextStyle(fontSize: 12)),
                              Text(
                                '$totalEggs pcs',
                                style: const TextStyle(
                                  color: Color(0xFFFF8F00),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('📦 ', style: TextStyle(fontSize: 12)),
                              Text(
                                trayCountDesc,
                                style: const TextStyle(
                                  color: Color(0xFFFF8F00),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: dayLogs.length,
                  itemBuilder: (context, logIndex) {
                    final log = dayLogs[logIndex];
                    final shed = visibleSheds.firstWhere(
                      (s) => s.id == log.shedId,
                      orElse: () => visibleSheds.first,
                    );
                    return _buildLogCard(context, log, shed, isDark);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLogCard(
    BuildContext context,
    dynamic log,
    dynamic shed,
    bool isDark,
  ) {
    final formattedDate = DateFormat('EEE, MMM d, yyyy').format(log.date);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        opacity: 0.04,
        borderRadius: 20,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shed.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formattedDate,
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB300).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🥚 ', style: TextStyle(fontSize: 11)),
                          Text(
                            '${log.eggsCollected} pcs',
                            style: const TextStyle(
                              color: Color(0xFFFF8F00),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${log.trays.toStringAsFixed(1)} trays',
                        style: const TextStyle(
                          color: Color(0xFFFF8F00),
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildLogItem(
                    icon: Icons.dining_outlined,
                    label: 'Feed Consumed',
                    value: '${log.feedConsumedKg.toStringAsFixed(0)} kg',
                  ),
                ),
                Expanded(
                  child: _buildLogItem(
                    icon: Icons.water_drop_outlined,
                    label: 'Water Intake',
                    value: '${log.waterConsumedL.toStringAsFixed(0)} L',
                  ),
                ),
                Expanded(
                  child: _buildLogItem(
                    icon: Icons.trending_up_rounded,
                    label: 'Efficiency',
                    value: shed.activeBirds == 0
                        ? '0%'
                        : '${((log.eggsCollected / shed.activeBirds) * 100).toStringAsFixed(1)}%',
                  ),
                ),
              ],
            ),
            if (log.notes != null && log.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.sticky_note_2_outlined,
                    size: 12,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      log.notes!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLogItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 9),
            ),
          ],
        ),
      ],
    );
  }

  void _showWorkerAddLogDialog(BuildContext context, EggFarmProvider provider) {
    final assignedSheds = provider.assignedSheds;
    if (assignedSheds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No farm is assigned to your account yet.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final shed = assignedSheds.first;
    final formKey = GlobalKey<FormState>();
    int trays = 1;
    double? feedConsumed;
    double? waterConsumed;
    String notes = '';



    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final eggsCollected = trays * 30;

            return AlertDialog(
              backgroundColor: provider.isDarkMode
                  ? const Color(0xFF1E1E1E)
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                'Log Production',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB300).withOpacity(0.10),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Assigned Farm',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              shed.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: trays.toString(),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Trays Filled',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Enter trays quantity';
                          }
                          final parsed = int.tryParse(val.trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Enter valid positive number';
                          }
                          return null;
                        },
                        onChanged: (val) {
                          final parsed = int.tryParse(val.trim()) ?? 0;
                          setDialogState(() {
                            trays = parsed;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Auto calculated eggs: $eggsCollected pcs',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Feed Consumed (kg)',
                          prefixIcon: Icon(Icons.dining_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return null;
                          }
                          if (double.tryParse(val.trim()) == null) {
                            return 'Enter valid decimal';
                          }
                          return null;
                        },
                        onChanged: (val) {
                          setDialogState(() {
                            feedConsumed = double.tryParse(val.trim());
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Water Consumed (L)',
                          prefixIcon: Icon(Icons.water_drop_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return null;
                          }
                          if (double.tryParse(val.trim()) == null) {
                            return 'Enter valid decimal';
                          }
                          return null;
                        },
                        onChanged: (val) {
                          setDialogState(() {
                            waterConsumed = double.tryParse(val.trim());
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Notes/Incidents (optional)',
                          prefixIcon: Icon(Icons.note_alt_outlined),
                        ),
                        onChanged: (val) => notes = val,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    await provider.addProductionLog(
                      shedId: shed.id,
                      eggsCollected: eggsCollected,
                      feedConsumedKg: feedConsumed ?? 0,
                      waterConsumedL: waterConsumed ?? 0,
                      notes: notes.trim().isNotEmpty ? notes.trim() : null,
                    );

                    if (!context.mounted) return;
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Production log saved successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB300),
                    foregroundColor: const Color(0xFF3E2723),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Log',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddLogDialog(BuildContext context, EggFarmProvider provider) {
    if (widget.isWorker) {
      _showWorkerAddLogDialog(context, provider);
      return;
    }

    if (provider.sheds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No sheds are available yet. Please refresh and try again.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final eggController = TextEditingController();
    String selectedShedId = provider.sheds.first.id;
    int eggsCollected = 0;
    double feedConsumed = 0.0;
    double waterConsumed = 0.0;
    String notes = '';

    final isDark = provider.isDarkMode;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                'Log Egg Collection',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: selectedShedId,
                        decoration: const InputDecoration(
                          labelText: 'Shed/Batch',
                        ),
                        items: provider.sheds.map((s) {
                          return DropdownMenuItem(
                            value: s.id,
                            child: Text(s.name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedShedId = val;
                            });
                          }
                        },
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Select a shed';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: eggController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Eggs Collected (pcs)',
                          prefixIcon: Icon(Icons.egg_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty)
                            return 'Enter quantity';
                          if (int.tryParse(val) == null)
                            return 'Enter valid number';
                          return null;
                        },
                        onChanged: (val) {
                          setDialogState(() {});
                        },
                        onSaved: (val) => eggsCollected = int.parse(val!),
                      ),
                      const SizedBox(height: 8),
                      Builder(
                        builder: (context) {
                          final parsedEggs = int.tryParse(eggController.text.trim()) ?? 0;
                          final computedTrays = parsedEggs / 30.0;
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'Auto calculated trays: ${computedTrays.toStringAsFixed(1)} trays',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Feed Consumed (kg)',
                          prefixIcon: Icon(Icons.dining_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return null;
                          if (double.tryParse(val) == null)
                            return 'Enter valid decimal';
                          return null;
                        },
                        onSaved: (val) => feedConsumed = double.tryParse(val ?? '') ?? 0.0,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Water Consumed (liters)',
                          prefixIcon: Icon(Icons.water_drop_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return null;
                          if (double.tryParse(val) == null)
                            return 'Enter valid decimal';
                          return null;
                        },
                        onSaved: (val) => waterConsumed = double.tryParse(val ?? '') ?? 0.0,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Notes/Incidents (optional)',
                          prefixIcon: Icon(Icons.note_alt_outlined),
                        ),
                        onSaved: (val) => notes = val ?? '',
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      provider.addProductionLog(
                        shedId: selectedShedId,
                        eggsCollected: eggsCollected,
                        feedConsumedKg: feedConsumed,
                        waterConsumedL: waterConsumed,
                        notes: notes.isNotEmpty ? notes : null,
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Collection log recorded successfully!',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB300),
                    foregroundColor: const Color(0xFF3E2723),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Log',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
