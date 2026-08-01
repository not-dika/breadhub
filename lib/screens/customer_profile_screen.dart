import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  // Edit Profile Dialog
  void _showEditProfileDialog(BuildContext context) {
    final state = context.read<AppState>();
    final user = state.currentUser;

    final nameController = TextEditingController(text: user?.name ?? '');
    final emailController = TextEditingController(text: user?.email ?? '');
    final phoneController = TextEditingController(
      text: user?.phone ?? '+62 812-3456-7890',
    );
    final addressController = TextEditingController(
      text: user?.address ?? state.userAddress,
    );
    bool isFetchingGps = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Customer Profile'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: addressController,
                      decoration: InputDecoration(
                        labelText: 'Delivery Address',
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
                                    addressController.text = state.userAddress;
                                    isFetchingGps = false;
                                  });
                                },
                        ),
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
                    await state.updateUserProfile(
                      name: nameController.text.trim(),
                      email: emailController.text.trim(),
                      phone: phoneController.text.trim(),
                      address: addressController.text.trim(),
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Save Profile'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Payment Methods Manager Dialog
  void _showPaymentMethodsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manage Payment Methods'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.payments, color: Colors.green),
              title: const Text('Cash on Delivery (COD)'),
              subtitle: const Text('Default for all deliveries'),
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.qr_code_scanner,
                color: BreadHubTheme.primaryColor,
              ),
              title: const Text('QRIS Instant Payment'),
              subtitle: const Text(
                'Scan & Pay via GoPay, OVO, ShopeePay, Dana, BCA Mobile',
              ),
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Linked'),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.credit_card,
                color: BreadHubTheme.secondaryColor,
              ),
              title: const Text('Bank Transfer (BCA / Mandiri)'),
              subtitle: const Text('Virtual Account Auto-verification'),
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Linked'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // Favorite Bakeries Manager Dialog
  void _showFavoriteBakeriesDialog(BuildContext context) {
    final state = context.read<AppState>();
    final favBakeries = state.bakeries
        .where((b) => state.favoriteBakeryIds.contains(b.id))
        .toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.favorite, color: Colors.red),
            const SizedBox(width: 8),
            Text('Saved Bakeries (${favBakeries.length})'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: favBakeries.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No favorite bakeries saved yet. Tap the heart icon on any bakery card to save it here!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: BreadHubTheme.onSurfaceVariant),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: favBakeries.length,
                  itemBuilder: (context, index) {
                    final bakery = favBakeries[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          bakery.imageUrl,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                width: 44,
                                height: 44,
                                color: BreadHubTheme.surfaceContainer,
                                child: const Icon(
                                  Icons.storefront,
                                  color: BreadHubTheme.primaryColor,
                                ),
                              ),
                        ),
                      ),
                      title: Text(
                        bakery.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        bakery.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        onPressed: () {
                          state.toggleFavoriteBakery(bakery.id!);
                          Navigator.pop(context);
                          _showFavoriteBakeriesDialog(context);
                        },
                      ),
                      onTap: () {
                        if (bakery.status.toLowerCase() != 'open') {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${bakery.name} is closed.'),
                              backgroundColor: BreadHubTheme.errorColor,
                            ),
                          );
                          return;
                        }
                        state.selectBakery(bakery);
                        state.setCustomerTabIndex(0);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final user = state.currentUser;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: BreadHubTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        title: const Text(
          'My Customer Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User Card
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
                        user?.name.substring(0, 1).toUpperCase() ?? 'M',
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
                            user?.name ?? 'Marcus Thorne',
                            style: textTheme.headlineMedium?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? 'customer@breadhub.com',
                            style: textTheme.bodyMedium?.copyWith(
                              color: BreadHubTheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.phone ?? '+62 812-3456-7890',
                            style: textTheme.bodySmall?.copyWith(
                              color: BreadHubTheme.secondaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: BreadHubTheme.secondaryColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Customer Account',
                              style: TextStyle(
                                color: BreadHubTheme.secondaryColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Profile Options
            Text(
              'Account Settings & Management',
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
                      Icons.person_outline,
                      color: BreadHubTheme.primaryColor,
                    ),
                    title: const Text('Edit Customer Profile'),
                    subtitle: Text(
                      (user?.address != null && user!.address.isNotEmpty)
                          ? user.address
                          : 'Tap to update profile & address',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showEditProfileDialog(context),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(
                      Icons.payment_outlined,
                      color: BreadHubTheme.primaryColor,
                    ),
                    title: const Text('Payment Methods & QRIS'),
                    subtitle: const Text('COD, QRIS, & Virtual Account'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPaymentMethodsDialog(context),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(
                      Icons.favorite_border,
                      color: BreadHubTheme.primaryColor,
                    ),
                    title: const Text('Favorite Bakeries'),
                    subtitle: Text(
                      '${state.favoriteBakeryIds.length} saved bakeries',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showFavoriteBakeriesDialog(context),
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
