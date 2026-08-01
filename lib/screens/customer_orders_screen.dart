import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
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
    final orders = state.orders;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: BreadHubTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        title: const Text('My Orders', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => state.loadOrders(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => state.loadOrders(),
        child: orders.isEmpty
            ? Center(
                child: ListView(
                  shrinkWrap: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Center(
                      child: Icon(
                        Icons.receipt_long_outlined,
                        size: 80,
                        color: BreadHubTheme.onSurfaceVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No active orders',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(
                        color: BreadHubTheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Order some delicious bread to see them here!',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: BreadHubTheme.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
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
                              Text(
                                'Order #${order.id}',
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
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
                          // List of items in the order
                          ...items.map((item) {
                            final name = item['name'] ?? 'Item';
                            final qty = item['quantity'] ?? 1;
                            final price = (item['price'] as num?)?.toDouble() ?? 0.0;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${qty}x $name',
                                    style: textTheme.bodyMedium,
                                  ),
                                  Text(
                                    AppState.formatIDR(price * qty),
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: BreadHubTheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.delivery_dining_outlined, size: 16, color: BreadHubTheme.secondaryColor),
                                    SizedBox(width: 6),
                                    Text('Delivery Fee', style: TextStyle(fontSize: 13, color: BreadHubTheme.onSurfaceVariant)),
                                  ],
                                ),
                                Text(
                                  AppState.formatIDR(order.deliveryFee),
                                  style: const TextStyle(fontSize: 13, color: BreadHubTheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 24, color: BreadHubTheme.outlineVariant),
                          // Notes
                          if (order.specialNotes.isNotEmpty) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.note_alt_outlined, size: 16, color: BreadHubTheme.secondaryColor),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    order.specialNotes,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: BreadHubTheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Order Total',
                                style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                AppState.formatIDR(order.total),
                                style: textTheme.headlineMedium?.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: BreadHubTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
