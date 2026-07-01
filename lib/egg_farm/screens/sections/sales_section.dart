import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/egg_farm_models.dart';
import '../../state/egg_farm_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_skeleton.dart';

class SalesSection extends StatefulWidget {
  final bool isWorker;
  const SalesSection({super.key, this.isWorker = false});

  @override
  State<SalesSection> createState() => _SalesSectionState();
}

class _SalesSectionState extends State<SalesSection> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatusFilter = 'All';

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

    // Filter sales based on search and status
    final filteredSales = provider.sales
        .where((sale) {
          final matchesSearch = sale.buyerName.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          );
          final matchesStatus =
              _selectedStatusFilter == 'All' ||
              (sale.paymentStatus == PaymentStatus.paid &&
                  _selectedStatusFilter == 'Paid') ||
              (sale.paymentStatus == PaymentStatus.pending &&
                  _selectedStatusFilter == 'Pending');
          return matchesSearch && matchesStatus;
        })
        .toList()
        .reversed
        .toList(); // newest first

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.isWorker) ...[
                _buildMetricsHeader(provider),
                const SizedBox(height: 20),
              ],
              _buildSearchAndFilters(provider),
              const SizedBox(height: 20),
              _buildSectionTitle(theme, 'Recent Sales Receipts'),
              const SizedBox(height: 12),
              if (filteredSales.isEmpty)
                EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No Sales Logs Found',
                  description: 'No sale transactions found with your criteria.',
                  actionLabel: 'Add Egg Sale',
                  onActionPressed: () => _showAddSaleDialog(context, provider),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredSales.length,
                  itemBuilder: (context, index) {
                    final sale = filteredSales[index];
                    return _buildSaleCard(sale, isDark);
                  },
                ),
              if (!widget.isWorker) ...[
                const SizedBox(height: 24),
                _buildSectionTitle(theme, 'Top Customers & Buyers'),
                const SizedBox(height: 12),
                _buildTopBuyersList(provider),
              ],
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSaleDialog(context, provider),
        backgroundColor: const Color(0xFFFFB300),
        foregroundColor: const Color(0xFF3E2723),
        child: const Icon(Icons.add_shopping_cart_rounded),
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

  Widget _buildMetricsHeader(EggFarmProvider provider) {
    return Row(
      children: [
        Expanded(
          child: GlassCard(
            opacity: 0.05,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Column(
              children: [
                const Icon(Icons.monetization_on_outlined, color: Colors.green),
                const SizedBox(height: 8),
                Text(
                  '\$${provider.avgEggSellingPrice.toStringAsFixed(3)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Avg Selling Price',
                  style: TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GlassCard(
            opacity: 0.05,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Column(
              children: [
                const Icon(
                  Icons.hourglass_bottom_rounded,
                  color: Colors.orange,
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${provider.totalPendingPayments.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pending Payments',
                  style: TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters(EggFarmProvider provider) {
    final isDark = provider.isDarkMode;

    return Column(
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search buyers...',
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
            _buildStatusChip('All'),
            const SizedBox(width: 8),
            _buildStatusChip('Paid'),
            const SizedBox(width: 8),
            _buildStatusChip('Pending'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    final isSelected = _selectedStatusFilter == status;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ChoiceChip(
      label: Text(
        status,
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
            _selectedStatusFilter = status;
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

  Widget _buildSaleCard(SaleRecord sale, bool isDark) {
    final formattedDate = DateFormat('MMM d, yyyy').format(sale.date);
    final isPaid = sale.paymentStatus == PaymentStatus.paid;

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
                color: (isPaid ? Colors.green : Colors.orange).withOpacity(
                  0.12,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isPaid
                    ? Icons.check_circle_outline_rounded
                    : Icons.pending_actions_rounded,
                color: isPaid ? Colors.green : Colors.orange,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sale.buyerName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${sale.quantityEggs} Eggs @ \$${sale.pricePerEgg.toStringAsFixed(2)}  •  $formattedDate',
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                  if (sale.notes != null && sale.notes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Note: ${sale.notes}',
                      style: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black54,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${sale.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: (isPaid ? Colors.green : Colors.orange).withOpacity(
                      0.15,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isPaid ? 'PAID' : 'PENDING',
                    style: TextStyle(
                      color: isPaid ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBuyersList(EggFarmProvider provider) {
    // Generate top buyers from sales record
    final map = <String, double>{};
    for (var sale in provider.sales) {
      map[sale.buyerName] = (map[sale.buyerName] ?? 0.0) + sale.totalAmount;
    }
    final sortedBuyers = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final displayBuyers = sortedBuyers.take(3).toList();

    return GlassCard(
      opacity: 0.04,
      child: Column(
        children: displayBuyers.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == displayBuyers.length - 1 ? 0 : 16.0,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFFFB300).withOpacity(0.2),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Color(0xFFFF8F00),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.key,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const Text(
                        'Premium Account Customer',
                        style: TextStyle(color: Colors.grey, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Text(
                  '\$${item.value.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showAddSaleDialog(BuildContext context, EggFarmProvider provider) {
    final formKey = GlobalKey<FormState>();
    String buyerName = '';
    int quantityEggs = 0;
    double pricePerEgg = provider.avgEggSellingPrice > 0
        ? provider.avgEggSellingPrice
        : 0.12;
    PaymentStatus paymentStatus = PaymentStatus.paid;
    String notes = '';
    final availableEggStock = provider.availableEggStock;
    bool isSaving = false;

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
                'Log New Egg Sale',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available Egg Stock: ${availableEggStock.toStringAsFixed(0)} pcs',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Buyer Name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty)
                            return 'Enter buyer name';
                          return null;
                        },
                        onSaved: (val) => buyerName = val!,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Eggs Quantity (pcs)',
                          prefixIcon: Icon(Icons.egg_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty)
                            return 'Enter quantity';
                          final numVal = int.tryParse(val);
                          if (numVal == null) return 'Enter valid integer';
                          if (numVal > availableEggStock)
                            return 'Exceeds available stock!';
                          return null;
                        },
                        onSaved: (val) => quantityEggs = int.parse(val!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        initialValue: pricePerEgg.toStringAsFixed(3),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Price per Egg (\$)',
                          prefixIcon: Icon(Icons.monetization_on_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Enter price';
                          if (double.tryParse(val) == null)
                            return 'Enter valid decimal';
                          return null;
                        },
                        onSaved: (val) => pricePerEgg = double.parse(val!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Notes / Remarks',
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                        maxLines: 2,
                        onSaved: (val) => notes = val ?? '',
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Payment Status',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Center(child: Text('PAID')),
                              selected: paymentStatus == PaymentStatus.paid,
                              onSelected: (selected) {
                                if (selected) {
                                  setDialogState(() {
                                    paymentStatus = PaymentStatus.paid;
                                  });
                                }
                              },
                              selectedColor: Colors.green.withOpacity(0.2),
                              labelStyle: TextStyle(
                                color: paymentStatus == PaymentStatus.paid
                                    ? Colors.green
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ChoiceChip(
                              label: const Center(child: Text('PENDING')),
                              selected: paymentStatus == PaymentStatus.pending,
                              onSelected: (selected) {
                                if (selected) {
                                  setDialogState(() {
                                    paymentStatus = PaymentStatus.pending;
                                  });
                                }
                              },
                              selectedColor: Colors.orange.withOpacity(0.2),
                              labelStyle: TextStyle(
                                color: paymentStatus == PaymentStatus.pending
                                    ? Colors.orange
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (formKey.currentState!.validate()) {
                            formKey.currentState!.save();
                            setDialogState(() {
                              isSaving = true;
                            });

                            final success = await provider.addSaleRecord(
                              buyerName: buyerName,
                              quantityEggs: quantityEggs,
                              pricePerEgg: pricePerEgg,
                              paymentStatus: paymentStatus,
                              notes: notes.isNotEmpty ? notes : null,
                            );

                            if (context.mounted) {
                              if (success) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Sale to $buyerName recorded successfully!',
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              } else {
                                setDialogState(() {
                                  isSaving = false;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      provider.errorMessage ?? 'Failed to record sale.',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB300),
                    foregroundColor: const Color(0xFF3E2723),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF3E2723),
                          ),
                        )
                      : const Text(
                          'Save Sale',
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
