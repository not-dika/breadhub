import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';

class OwnerOrdersScreen extends StatefulWidget {
  const OwnerOrdersScreen({super.key});

  @override
  State<OwnerOrdersScreen> createState() => _OwnerOrdersScreenState();
}

class _OwnerOrdersScreenState extends State<OwnerOrdersScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Pending', 'In Prep', 'Ready', 'Ready to Deliver', 'Delivering', 'Completed', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadOrders();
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
    
    final filteredOrders = _selectedFilter == 'All'
        ? state.orders
        : state.orders.where((o) => o.status == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: BreadHubTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        title: const Text('Bakery Sales Log & Orders', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => state.loadOrders(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      filter,
                      style: TextStyle(
                        color: isSelected ? Colors.white : BreadHubTheme.onSurfaceVariant,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    selectedColor: BreadHubTheme.primaryColor,
                    backgroundColor: BreadHubTheme.surfaceContainer,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                );
              },
            ),
          ),
          // Orders List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => state.loadOrders(),
              child: filteredOrders.isEmpty
                  ? Center(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 80,
                            color: BreadHubTheme.onSurfaceVariant.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No orders found',
                            textAlign: TextAlign.center,
                            style: textTheme.headlineMedium?.copyWith(
                              color: BreadHubTheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        final order = filteredOrders[index];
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
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          order.customerName,
                                          style: textTheme.labelLarge?.copyWith(color: BreadHubTheme.secondaryColor),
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
                                const Divider(height: 20, color: BreadHubTheme.outlineVariant),
                                // Items
                                ...items.map((item) {
                                  final name = item['name'] ?? 'Item';
                                  final qty = item['quantity'] ?? 1;
                                  final price = (item['price'] as num?)?.toDouble() ?? 0.0;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('${qty}x $name', style: textTheme.bodyMedium),
                                        Text(AppState.formatIDR(price * qty), style: textTheme.bodyMedium),
                                      ],
                                    ),
                                  );
                                }),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 4.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Delivery Fee', style: TextStyle(fontSize: 13, color: BreadHubTheme.onSurfaceVariant)),
                                      Text(
                                        'Rp 12.000',
                                        style: TextStyle(fontSize: 13, color: BreadHubTheme.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 20, color: BreadHubTheme.outlineVariant),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Total Revenue', style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text(
                                      AppState.formatIDR(order.total),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: BreadHubTheme.primaryColor,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Status Action Buttons for Bakery Owners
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
            ),
          ),
        ],
      ),
    );
  }
}
