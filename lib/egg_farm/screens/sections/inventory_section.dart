import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/egg_farm_models.dart';
import '../../state/egg_farm_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_skeleton.dart';

class InventorySection extends StatefulWidget {
  final bool isWorker;
  const InventorySection({super.key, this.isWorker = false});

  @override
  State<InventorySection> createState() => _InventorySectionState();
}

class _InventorySectionState extends State<InventorySection> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategoryFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EggFarmProvider>(context);
    final theme = Theme.of(context);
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
            Expanded(child: DashboardListSkeleton()),
          ],
        ),
      );
    }

    // Filter inventory items
    final filteredItems = provider.inventory.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(
        _searchController.text.toLowerCase(),
      );
      final matchesCategory =
          _selectedCategoryFilter == 'All' ||
          (item.category == InventoryCategory.feed &&
              _selectedCategoryFilter == 'Feed') ||
          (item.category == InventoryCategory.egg &&
              _selectedCategoryFilter == 'Eggs') ||
          (item.category == InventoryCategory.medicine &&
              _selectedCategoryFilter == 'Medicines');
      return matchesSearch && matchesCategory;
    }).toList();

    // Check for low stock items to show alerts
    final lowStockItems = provider.inventory
        .where((i) => i.isLowStock)
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (lowStockItems.isNotEmpty) ...[
                _buildLowStockWarning(lowStockItems, isDark),
                const SizedBox(height: 20),
              ],
              _buildFeedCapacityWidget(provider),
              const SizedBox(height: 24),
              _buildSearchAndFilters(provider),
              const SizedBox(height: 20),
              _buildSectionTitle(theme, 'Stock Levels'),
              const SizedBox(height: 12),
              if (filteredItems.isEmpty)
                EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'No Items Found',
                  description:
                      'No inventory items match the selected category or search filter.',
                  actionLabel: 'Show All Stock',
                  onActionPressed: () {
                    setState(() {
                      _selectedCategoryFilter = 'All';
                      _searchController.clear();
                    });
                  },
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return _buildInventoryCard(context, item, provider);
                  },
                ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    );
  }

  Widget _buildLowStockWarning(List<InventoryItem> lowStockItems, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.withOpacity(0.3), width: 1.2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'Critical Stock Warnings (${lowStockItems.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...lowStockItems.map((item) {
            return Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                '• ${item.name} is running extremely low! Only ${item.quantity.toStringAsFixed(0)} ${item.unit} left (Threshold: ${item.minThreshold.toStringAsFixed(0)} ${item.unit}).',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white70 : const Color(0xFF3E2723),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFeedCapacityWidget(EggFarmProvider provider) {
    final isDark = provider.isDarkMode;

    // Calculate total feed currently in inventory vs max limit (e.g. 20000kg)
    final totalFeed = provider.inventory
        .where((i) => i.category == InventoryCategory.feed)
        .fold(0.0, (sum, i) => sum + i.quantity);
    const double maxCapacity = 20000.0;
    final double feedPercentage = (totalFeed / maxCapacity).clamp(0.0, 1.0);

    return GlassCard(
      opacity: 0.05,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Feed Silo Capacity',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  'Combined storage status of Layer and Grower Mash',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : const Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${totalFeed.toStringAsFixed(0)} / ${maxCapacity.toStringAsFixed(0)} kg stored',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFFFF8F00),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 72,
                height: 72,
                child: CircularProgressIndicator(
                  value: feedPercentage,
                  strokeWidth: 10,
                  backgroundColor: (isDark ? Colors.white : Colors.black)
                      .withOpacity(0.08),
                  color: feedPercentage < 0.35
                      ? Colors.red
                      : const Color(0xFFFFB300),
                ),
              ),
              Text(
                '${(feedPercentage * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(EggFarmProvider provider) {
    final isDark = provider.isDarkMode;

    return Column(
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search items...',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 16),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                : null,
            filled: true,
            fillColor: isDark
                ? Colors.white.withOpacity(0.05)
                : const Color(0xFFF1F5F9),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onChanged: (value) {
            setState(() {});
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildCategoryChip('All'),
            const SizedBox(width: 8),
            _buildCategoryChip('Feed'),
            const SizedBox(width: 8),
            _buildCategoryChip('Eggs'),
            const SizedBox(width: 8),
            _buildCategoryChip('Medicines'),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategoryFilter == category;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ChoiceChip(
      label: Text(
        category,
        style: TextStyle(
          color: isSelected
              ? const Color(0xFF3E2723)
              : (isDark ? Colors.white70 : const Color(0xFF475569)),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 11,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedCategoryFilter = category;
          });
        }
      },
      selectedColor: const Color(0xFFFFC107),
      backgroundColor: isDark
          ? Colors.white.withOpacity(0.05)
          : const Color(0xFFF1F5F9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide.none,
    );
  }

  Widget _buildInventoryCard(
    BuildContext context,
    InventoryItem item,
    EggFarmProvider provider,
  ) {
    final isDark = provider.isDarkMode;
    final formattedTime = DateFormat('MM/dd HH:mm').format(item.lastUpdated);

    Color indicatorColor = Colors.green;
    IconData itemIcon = Icons.inventory_2_outlined;

    switch (item.category) {
      case InventoryCategory.feed:
        indicatorColor = Colors.amber;
        itemIcon = Icons.dining_outlined;
        break;
      case InventoryCategory.egg:
        indicatorColor = Colors.orange;
        itemIcon = Icons.egg_outlined;
        break;
      case InventoryCategory.medicine:
        indicatorColor = Colors.blue;
        itemIcon = Icons.vaccines_rounded;
        break;
      case InventoryCategory.general:
        indicatorColor = Colors.grey;
        itemIcon = Icons.storefront_rounded;
        break;
    }

    if (item.isLowStock) {
      indicatorColor = Colors.red;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        opacity: 0.04,
        borderRadius: 20,
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: indicatorColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(itemIcon, color: indicatorColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (item.isLowStock) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'LOW STOCK',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Updated: $formattedTime  •  Min threshold: ${item.minThreshold.toStringAsFixed(0)} ${item.unit}',
                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: item.isLowStock
                        ? Colors.red
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
                if (item.category == InventoryCategory.egg) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${(item.quantity / 30.0).toStringAsFixed(1)} trays',
                    style: const TextStyle(
                      color: Color(0xFFFF8F00),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                ElevatedButton(
                  onPressed: () =>
                      _showReplenishDialog(context, item, provider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: indicatorColor.withOpacity(0.1),
                    foregroundColor: indicatorColor,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Restock',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showReplenishDialog(
    BuildContext context,
    InventoryItem item,
    EggFarmProvider provider,
  ) {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    double restockAmount = 0.0;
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
              title: Text(
                'Restock ${item.name}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Current Level: ${item.quantity.toStringAsFixed(0)} ${item.unit}${item.category == InventoryCategory.egg ? " (${(item.quantity / 30.0).toStringAsFixed(1)} trays)" : ""}',
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Restock Quantity (${item.unit})',
                        prefixIcon: const Icon(Icons.add_box_outlined),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Enter quantity';
                        final numVal = double.tryParse(val);
                        if (numVal == null || numVal <= 0)
                          return 'Enter a positive number';
                        return null;
                      },
                      onChanged: (val) {
                        setDialogState(() {});
                      },
                      onSaved: (val) => restockAmount = double.parse(val!),
                    ),
                    if (item.category == InventoryCategory.egg) ...[
                      const SizedBox(height: 8),
                      Builder(
                        builder: (context) {
                          final parsedVal = double.tryParse(amountController.text.trim()) ?? 0.0;
                          final computedTrays = parsedVal / 30.0;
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
                                fontSize: 12,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  provider.replenishInventoryItem(item.id, restockAmount);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Restocked ${item.name} with ${restockAmount.toStringAsFixed(0)} ${item.unit}!',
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
                'Confirm',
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
