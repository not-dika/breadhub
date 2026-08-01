import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';

class OwnerProfileScreen extends StatelessWidget {
  const OwnerProfileScreen({super.key});

  // Edit Bakery Details Dialog
  void _showEditBakeryDialog(BuildContext context) {
    final state = context.read<AppState>();
    final bakery = state.currentBakery;

    final nameController = TextEditingController(text: bakery?.name ?? '');
    final descController = TextEditingController(
      text: bakery?.description ?? '',
    );
    final addressController = TextEditingController(
      text: bakery?.address ?? 'Yogyakarta',
    );
    final imageController = TextEditingController(text: bakery?.imageUrl ?? '');

    double? updatedLat = bakery?.latitude;
    double? updatedLng = bakery?.longitude;
    bool isFetchingGps = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Bakery Details'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Bakery Name',
                        prefixIcon: Icon(Icons.storefront),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: addressController,
                      decoration: InputDecoration(
                        labelText: 'Street Address',
                        prefixIcon: const Icon(Icons.place_outlined),
                        suffixIcon: IconButton(
                          tooltip: 'Detect Current GPS Location',
                          icon: isFetchingGps
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: BreadHubTheme.primaryColor,
                                  ),
                                )
                              : const Icon(
                                  Icons.my_location,
                                  color: BreadHubTheme.primaryColor,
                                ),
                          onPressed: isFetchingGps
                              ? null
                              : () async {
                                  setDialogState(() {
                                    isFetchingGps = true;
                                  });
                                  await state.fetchUserLocation();
                                  setDialogState(() {
                                    updatedLat = state.userLat;
                                    updatedLng = state.userLng;
                                    addressController.text = state.userAddress;
                                    isFetchingGps = false;
                                  });
                                },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: imageController,
                      decoration: const InputDecoration(
                        labelText: 'Banner Image URL',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await state.updateBakeryDetails(
                      name: nameController.text.trim(),
                      description: descController.text.trim(),
                      address: addressController.text.trim(),
                      imageUrl: imageController.text.trim(),
                      latitude: updatedLat,
                      longitude: updatedLng,
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Save Bakery Info'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final user = state.currentUser;
    final bakery = state.currentBakery;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: BreadHubTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        title: const Text(
          'Bakery Owner Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Owner & Bakery Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: BreadHubTheme.primaryColor.withValues(
                        alpha: 0.1,
                      ),
                      child: Text(
                        user?.name.substring(0, 1).toUpperCase() ?? 'O',
                        style: const TextStyle(
                          fontSize: 28,
                          color: BreadHubTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Bakery Owner',
                            style: textTheme.headlineMedium?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? '',
                            style: textTheme.bodyMedium?.copyWith(
                              color: BreadHubTheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.phone ?? '',
                            style: textTheme.bodySmall?.copyWith(
                              color: BreadHubTheme.secondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Shop Operations Status Card
            Card(
              color: (bakery?.status == 'open')
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              child: ListTile(
                leading: Icon(
                  bakery?.status == 'open'
                      ? Icons.storefront
                      : Icons.store_outlined,
                  color: bakery?.status == 'open'
                      ? Colors.green.shade800
                      : Colors.red.shade800,
                  size: 32,
                ),
                title: Text(
                  bakery?.status == 'open'
                      ? 'Shop is Currently OPEN'
                      : 'Shop is Currently CLOSED',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: bakery?.status == 'open'
                        ? Colors.green.shade900
                        : Colors.red.shade900,
                  ),
                ),
                subtitle: Text(
                  bakery?.status == 'open'
                      ? 'Accepting customer orders'
                      : 'Closed for new incoming orders',
                ),
                trailing: Switch(
                  value: bakery?.status == 'open',
                  activeThumbColor: Colors.green.shade800,
                  onChanged: (val) {
                    state.toggleBakeryStatus();
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Profile Options
            Text(
              'Bakery Management',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: BreadHubTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.storefront_outlined,
                      color: BreadHubTheme.primaryColor,
                    ),
                    title: const Text('Edit Bakery Profile & Banner'),
                    subtitle: Text(bakery?.name ?? 'Via Via Bakery'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showEditBakeryDialog(context),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(
                      Icons.inventory_2_outlined,
                      color: BreadHubTheme.primaryColor,
                    ),
                    title: const Text('Manage Bakery Inventory'),
                    subtitle: Text('${state.items.length} active menu items'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => state.setOwnerTabIndex(2),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(
                      Icons.receipt_long_outlined,
                      color: BreadHubTheme.primaryColor,
                    ),
                    title: const Text('Sales Log & Orders'),
                    subtitle: Text('${state.orders.length} total orders'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => state.setOwnerTabIndex(1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Log Out Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: BreadHubTheme.errorColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                await state.logout();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Log Out'),
            ),
          ],
        ),
      ),
    );
  }
}
