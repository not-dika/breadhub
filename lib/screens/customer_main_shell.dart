import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'explore_screen.dart';
import 'customer_orders_screen.dart';
import 'cart_screen.dart';
import 'customer_profile_screen.dart';
import '../theme.dart';
import '../app_state.dart';

class CustomerMainShell extends StatefulWidget {
  const CustomerMainShell({super.key});

  @override
  State<CustomerMainShell> createState() => _CustomerMainShellState();
}

class _CustomerMainShellState extends State<CustomerMainShell> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final cartCount = state.cart.fold<int>(0, (sum, i) => sum + i.quantity);
    final currentIndex = state.selectedCustomerTabIndex;

    final List<Widget> pages = [
      ExploreScreen(
        onSelectBakery: () {
          Navigator.pushNamed(context, '/customer/menu');
        },
      ),
      const CustomerOrdersScreen(),
      const CartScreen(),
      const CustomerProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF78350F).withValues(alpha: 0.08),
              offset: const Offset(0, -4),
              blurRadius: 20,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) {
              context.read<AppState>().setCustomerTabIndex(index);
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: BreadHubTheme.surfaceContainerHigh,
            selectedItemColor: BreadHubTheme.primaryColor,
            unselectedItemColor: BreadHubTheme.onSurfaceVariant.withValues(alpha: 0.6),
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            unselectedLabelStyle: const TextStyle(fontSize: 12),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.storefront_outlined),
                activeIcon: Icon(Icons.storefront),
                label: 'Boulangerie',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                activeIcon: Icon(Icons.receipt_long),
                label: 'Orders',
              ),
              BottomNavigationBarItem(
                icon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: const Icon(Icons.shopping_basket_outlined),
                ),
                activeIcon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: const Icon(Icons.shopping_basket),
                ),
                label: 'Cart',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
