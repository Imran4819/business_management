import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/egg_farm_models.dart';
import '../../state/egg_farm_provider.dart';
import '../../widgets/glass_card.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EggFarmProvider>(context);
    final isDark = provider.isDarkMode;
    final theme = Theme.of(context);
    final isWorker = provider.isWorkerRole;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileCard(provider),
              const SizedBox(height: 20),
              _buildSectionTitle(theme, 'App Preferences'),
              const SizedBox(height: 12),
              _buildPreferencesList(provider),
              const SizedBox(height: 20),
              if (!isWorker) ...[
                _buildSectionTitle(theme, 'Farm Management'),
                const SizedBox(height: 12),
                _buildFarmManagementCard(context, provider),
                const SizedBox(height: 20),
                _buildSectionTitle(theme, 'Existing Farms'),
                const SizedBox(height: 12),
                _buildExistingFarms(provider),
                const SizedBox(height: 20),
              ],
              _buildSectionTitle(theme, 'Support & System'),
              const SizedBox(height: 12),
              _buildSupportList(),
              const SizedBox(height: 40),
              Center(
                child: Column(
                  children: [
                    Text(
                      'EggFarm ERP v2.4.0-Premium',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Connected to Cloud Silo Sync',
                      style: TextStyle(
                        color: Colors.green[400],
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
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
        fontSize: 15,
      ),
    );
  }

  Widget _buildProfileCard(EggFarmProvider provider) {
    final role = provider.currentUserRole.toLowerCase();
    final roleLabel = role == 'worker' ? 'Worker' : 'Business Owner';

    return GlassCard(
      opacity: 0.05,
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB300), Color(0xFFFF8F00)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              role == 'worker' ? 'WK' : 'BO',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF3E2723),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role == 'worker' ? 'Assigned Worker Profile' : 'Business Owner Profile',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  provider.currentUserId?.isNotEmpty == true
                      ? 'User ID: ${provider.currentUserId}'
                      : 'Signed in with role: $roleLabel',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB300).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              roleLabel,
              style: const TextStyle(
                color: Color(0xFFFF8F00),
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesList(EggFarmProvider provider) {
    return GlassCard(
      opacity: 0.04,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            value: provider.isDarkMode,
            onChanged: (_) {
              provider.toggleTheme();
            },
            title: const Text(
              'Theme Mode (Dark Mode)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'Enable dark mode display for night operations',
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
            activeColor: const Color(0xFFFFB300),
            secondary: const Icon(
              Icons.dark_mode_outlined,
              color: Color(0xFFFF8F00),
            ),
          ),
          const Divider(height: 1),
          const SwitchListTile(
            value: true,
            onChanged: null,
            title: Text(
              'Push Notifications',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Notify me of production drops and stock alerts',
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
            activeColor: Color(0xFFFFB300),
            secondary: Icon(
              Icons.notifications_active_outlined,
              color: Colors.indigo,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFarmManagementCard(
    BuildContext context,
    EggFarmProvider provider,
  ) {
    return GlassCard(
      opacity: 0.04,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create Egg Farm',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Create a farm and optionally assign it to a worker by ID.',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showCreateFarmDialog(context, provider),
            icon: const Icon(Icons.add_business_outlined, size: 18),
            label: const Text('Create Farm / Assign Worker'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB300),
              foregroundColor: const Color(0xFF3E2723),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExistingFarms(EggFarmProvider provider) {
    final sheds = provider.sheds;
    if (sheds.isEmpty) {
      return GlassCard(
        opacity: 0.04,
        child: const Text(
          'No farms created yet.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      );
    }

    return Column(
      children: sheds
          .map(
            (shed) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                opacity: 0.04,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB300).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.egg_rounded, color: Color(0xFFFF8F00)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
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
                            'Active birds: ${shed.activeBirds}',
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      shed.workerId?.isNotEmpty == true
                          ? 'Worker assigned'
                          : 'Unassigned',
                      style: TextStyle(
                        color: shed.workerId?.isNotEmpty == true
                            ? Colors.green
                            : Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildSupportList() {
    return GlassCard(
      opacity: 0.04,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSettingsTile(
            icon: Icons.cloud_sync_outlined,
            iconColor: Colors.teal,
            title: 'Cloud Backup & Sync',
            subtitle: 'Force export of local logs database to server',
          ),
          const Divider(height: 1),
          _buildSettingsTile(
            icon: Icons.lock_outline_rounded,
            iconColor: Colors.red,
            title: 'Security & PIN lock',
            subtitle: 'Change access PIN for logging and sales entries',
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 10, color: Colors.grey),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 12,
        color: Colors.grey,
      ),
      onTap: () {},
    );
  }

  void _showCreateFarmDialog(BuildContext context, EggFarmProvider provider) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final activeBirdsController = TextEditingController();
    String? selectedWorkerId;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                'Create Egg Farm',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Farm Name',
                          prefixIcon: Icon(Icons.egg_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Enter farm name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: activeBirdsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Active Birds',
                          prefixIcon: Icon(Icons.pets_rounded),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Enter active birds count';
                          }
                          if (int.tryParse(val) == null) {
                            return 'Enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedWorkerId,
                        decoration: const InputDecoration(
                          labelText: 'Assign Worker (optional)',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Unassigned (No Worker)'),
                          ),
                          ...provider.workers.map((worker) {
                            final wMap = worker as Map<String, dynamic>;
                            final name = wMap['fullName'] ?? wMap['name'] ?? wMap['email'] ?? wMap['id'];
                            return DropdownMenuItem<String>(
                              value: wMap['id']?.toString(),
                              child: Text(
                                name.toString(),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                        ],
                        onChanged: (val) {
                          setDialogState(() {
                            selectedWorkerId = val;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Select a worker from your client account to assign to this farm.',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() {
                            isSaving = true;
                          });

                          final success = await provider.createShed(
                            name: nameController.text.trim(),
                            activeBirds: int.parse(activeBirdsController.text.trim()),
                            workerId: selectedWorkerId,
                          );

                          if (!context.mounted) return;

                          Navigator.pop(dialogContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? 'Farm created successfully'
                                    : provider.errorMessage ?? 'Failed to create farm',
                              ),
                              backgroundColor: success ? Colors.green : Colors.red,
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
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF3E2723),
                          ),
                        )
                      : const Text(
                          'Save Farm',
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
