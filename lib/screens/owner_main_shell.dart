import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'owner_dashboard_screen.dart';
import 'owner_orders_screen.dart';
import 'inventory_screen.dart';
import 'owner_profile_screen.dart';
import '../theme.dart';
import '../app_state.dart';

class OwnerMainShell extends StatefulWidget {
  const OwnerMainShell({super.key});

  @override
  State<OwnerMainShell> createState() => _OwnerMainShellState();
}

class _OwnerMainShellState extends State<OwnerMainShell> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final currentIndex = state.selectedOwnerTabIndex;

    final List<Widget> pages = [
      const OwnerDashboardScreen(),
      const OwnerOrdersScreen(),
      const InventoryScreen(),
      const OwnerProfileScreen(),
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
              context.read<AppState>().setOwnerTabIndex(index);
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: BreadHubTheme.surfaceContainerHigh,
            selectedItemColor: BreadHubTheme.primaryColor,
            unselectedItemColor: BreadHubTheme.onSurfaceVariant.withValues(alpha: 0.6),
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            unselectedLabelStyle: const TextStyle(fontSize: 12),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                activeIcon: Icon(Icons.receipt_long),
                label: 'Orders',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.inventory_2_outlined),
                activeIcon: Icon(Icons.inventory_2),
                label: 'Inventory',
              ),
              BottomNavigationBarItem(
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
