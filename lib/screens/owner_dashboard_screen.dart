import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';


class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadOrders();
      context.read<AppState>().loadOwnerBakery();
    });
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.amber.shade800;
      case 'In Prep':
        return BreadHubTheme.secondaryColor;
      case 'Ready':
        return Colors.blue.shade800;
      case 'Ready to Deliver':
        return Colors.teal.shade800;
      case 'Delivering':
        return Colors.indigo.shade800;
      case 'Completed':
        return Colors.green.shade800;
      case 'Cancelled':
        return Colors.red.shade800;
      default:
        return BreadHubTheme.onSurface;
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.amber.shade100;
      case 'In Prep':
        return BreadHubTheme.secondaryContainer.withValues(alpha: 0.3);
      case 'Ready':
        return Colors.blue.shade100;
      case 'Ready to Deliver':
        return Colors.teal.shade100;
      case 'Delivering':
        return Colors.indigo.shade100;
      case 'Completed':
        return Colors.green.shade100;
      case 'Cancelled':
        return Colors.red.shade100;
      default:
        return BreadHubTheme.surfaceContainerHigh;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final bakery = state.currentBakery;
    
    // Calculate total revenue from COMPLETED orders for this bakery
    final bakeryName = bakery?.name;
    final bakeryOrders = state.orders.where((o) => bakeryName == null || o.bakeryName == bakeryName || o.bakeryName.isEmpty).toList();
    final pendingCount = bakeryOrders.where((o) => o.status == 'Pending').length;

    double completedOrdersTotal = 0.0;
    for (var o in bakeryOrders) {
      if (o.status == 'Completed') {
        completedOrdersTotal += o.total;
      }
    }

    final activeOrders = bakeryOrders.where((o) => o.status != 'Completed' && o.status != 'Cancelled').toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: BreadHubTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        title: Row(
          children: [
            Image.asset('assets/breadhub_icon.png', width: 28, height: 28),
            const SizedBox(width: 8),
            const Text('BreadHub Owner', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '$pendingCount pending orders',
            icon: Badge.count(
              count: pendingCount,
              isLabelVisible: pendingCount > 0,
              backgroundColor: Colors.amber.shade800,
              textColor: Colors.white,
              child: const Icon(Icons.notifications_outlined, color: Colors.white),
            ),
            onPressed: () {
              state.setOwnerTabIndex(1);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await state.loadOrders();
          await state.loadOwnerBakery();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Shop Status Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Shop Status',
                            style: textTheme.headlineMedium?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: (bakery?.status == 'open')
                                  ? Colors.green.shade100
                                  : Colors.red.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              (bakery?.status == 'open') ? 'Open & Accepting Orders' : 'Shop Currently Closed',
                              style: TextStyle(
                                color: (bakery?.status == 'open')
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Action buttons grid
                      Row(
                        children: [
                          // Add Item -> goes to Inventory and opens Add Item dialog
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                state.setOwnerTabIndex(2, openAddItem: true);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: BreadHubTheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: const [
                                    Icon(Icons.add_circle_outline, color: BreadHubTheme.primaryColor),
                                    SizedBox(height: 4),
                                    Text('Add Item', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Close / Open Shop
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                state.toggleBakeryStatus();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: BreadHubTheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      (bakery?.status == 'open') ? Icons.block : Icons.lock_open,
                                      color: (bakery?.status == 'open') ? BreadHubTheme.errorColor : Colors.green,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      (bakery?.status == 'open') ? 'Close Shop' : 'Open Shop',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Daily Revenue Card
              Card(
                color: BreadHubTheme.secondaryContainer.withValues(alpha: 0.2),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.trending_up, color: BreadHubTheme.secondaryColor, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Daily Revenue',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: BreadHubTheme.secondaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppState.formatIDR(completedOrdersTotal),
                            style: textTheme.displayLarge?.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: BreadHubTheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: BreadHubTheme.secondaryColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.attach_money, color: BreadHubTheme.secondaryColor, size: 28),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Today's Active Orders Section
              Text(
                "Today's Active Orders",
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: BreadHubTheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),

              activeOrders.isEmpty
                  ? Center(
                      child: Container(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(Icons.done_all, size: 48, color: Colors.green.shade300),
                            const SizedBox(height: 8),
                            const Text(
                              'All caught up!',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const Text(
                              'No pending or active orders right now.',
                              style: TextStyle(color: BreadHubTheme.onSurfaceVariant, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activeOrders.length,
                      itemBuilder: (context, index) {
                        final order = activeOrders[index];
                        List<dynamic> items = [];
                        try {
                          items = jsonDecode(order.itemsJson);
                        } catch (_) {}

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16.0),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Order #${order.id}',
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: BreadHubTheme.onSurfaceVariant, fontSize: 12),
                                        ),
                                        Text(
                                          order.customerName,
                                          style: textTheme.headlineMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getStatusBgColor(order.status),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        order.status,
                                        style: TextStyle(
                                          color: _getStatusColor(order.status),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24, color: BreadHubTheme.outlineVariant),
                                // Items in order
                                ...items.map((item) {
                                  final name = item['name'] ?? 'Item';
                                  final qty = item['quantity'] ?? 1;
                                  final price = (item['price'] as num?)?.toDouble() ?? 0.0;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                                    child: Row(
                                      children: [
                                        Text(
                                          '${qty}x $name',
                                          style: textTheme.bodyMedium,
                                        ),
                                        const Expanded(child: Divider(indent: 8, endIndent: 8, color: BreadHubTheme.outlineVariant)),
                                        Text(
                                          AppState.formatIDR(price * qty),
                                          style: const TextStyle(color: BreadHubTheme.onSurfaceVariant),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                const SizedBox(height: 12),
                                if (order.specialNotes.isNotEmpty) ...[
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: BreadHubTheme.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: BreadHubTheme.outlineVariant),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(Icons.chat_bubble_outline, size: 16, color: BreadHubTheme.secondaryColor),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            order.specialNotes,
                                            style: textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                 // Action Buttons for Bakery Owners on Dashboard
                                 if (order.status == 'Pending') ...[
                                   Row(
                                     children: [
                                       Expanded(
                                         child: OutlinedButton(
                                           style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                           onPressed: () async {
                                             final confirm = await showDialog<bool>(
                                               context: context,
                                               builder: (ctx) => AlertDialog(
                                                 title: const Text('Cancel Order?'),
                                                 content: Text('Are you sure you want to cancel Order #${order.id}?'),
                                                 actions: [
                                                   TextButton(
                                                     onPressed: () => Navigator.pop(ctx, false),
                                                     child: const Text('Keep Order', style: TextStyle(color: Colors.grey)),
                                                   ),
                                                   ElevatedButton(
                                                     style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                                     onPressed: () => Navigator.pop(ctx, true),
                                                     child: const Text('Yes, Cancel Order'),
                                                   ),
                                                 ],
                                               ),
                                             );
                                             if (confirm == true) {
                                               await state.updateOrderStatus(order.id!, 'Cancelled');
                                             }
                                           },
                                           child: const Text('Cancel Order'),
                                         ),
                                       ),
                                       const SizedBox(width: 8),
                                       Expanded(
                                         child: ElevatedButton(
                                           style: ElevatedButton.styleFrom(backgroundColor: BreadHubTheme.secondaryColor),
                                           onPressed: () => state.updateOrderStatus(order.id!, 'In Prep'),
                                           child: const Text('Start Preparing', style: TextStyle(color: Colors.white)),
                                         ),
                                       ),
                                     ],
                                   ),
                                 ] else if (order.status == 'In Prep') ...[
                                   ElevatedButton.icon(
                                     style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700),
                                     icon: const Icon(Icons.bakery_dining_outlined, color: Colors.white),
                                     label: const Text('Mark as Ready', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                     onPressed: () => state.updateOrderStatus(order.id!, 'Ready'),
                                   ),
                                 ] else if (order.status == 'Ready') ...[
                                   ElevatedButton.icon(
                                     style: ElevatedButton.styleFrom(backgroundColor: Colors.teal.shade700),
                                     icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                                     label: const Text('Mark Ready to Deliver', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                     onPressed: () => state.updateOrderStatus(order.id!, 'Ready to Deliver'),
                                   ),
                                 ] else if (order.status == 'Ready to Deliver') ...[
                                   ElevatedButton.icon(
                                     style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo.shade700),
                                     icon: const Icon(Icons.local_shipping_outlined, color: Colors.white),
                                     label: const Text('Start Delivering', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                     onPressed: () => state.updateOrderStatus(order.id!, 'Delivering'),
                                   ),
                                 ] else if (order.status == 'Delivering') ...[
                                   ElevatedButton.icon(
                                     style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                                     icon: const Icon(Icons.done_all, color: Colors.white),
                                     label: const Text('Mark as Delivered & Complete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                     onPressed: () => state.updateOrderStatus(order.id!, 'Completed'),
                                   ),
                                 ],
                               ],
                             ),
                           ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
