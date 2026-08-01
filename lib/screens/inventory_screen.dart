import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AppState>();
      if (state.currentBakery != null) {
        state.loadItemsForBakery(state.currentBakery!.id!);
      }
    });
  }

  // Dialog for Add / Edit Item
  void _showItemFormDialog([BakeryItem? existingItem]) {
    final isEdit = existingItem != null;
    final nameController = TextEditingController(text: existingItem?.name ?? '');
    final descController = TextEditingController(text: existingItem?.description ?? '');
    final priceController = TextEditingController(text: existingItem?.price.toInt().toString() ?? '');
    final imageController = TextEditingController(
      text: existingItem?.imageUrl ?? 'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=500&auto=format&fit=crop&q=80',
    );
    String selectedCategory = existingItem?.category ?? 'Sourdough';
    bool inStock = existingItem?.inStock ?? true;
    final categories = ['Sourdough', 'Pastries', 'Donuts', 'Cakes & Tarts'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Bakery Item' : 'Add New Bakery Item'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Item Name', hintText: 'e.g. Garlic Herb Sourdough'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Price in IDR', hintText: 'e.g. 45000'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedCategory = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: imageController,
                      decoration: const InputDecoration(labelText: 'Image URL'),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Available in Stock'),
                      subtitle: Text(inStock ? 'Item is listed for ordering' : 'Item marked as Out of Stock'),
                      value: inStock,
                      activeThumbColor: Colors.green,
                      onChanged: (val) {
                        setDialogState(() {
                          inStock = val;
                        });
                      },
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
                    final name = nameController.text.trim();
                    final price = double.tryParse(priceController.text.trim()) ?? 0.0;
                    if (name.isEmpty || price <= 0) return;

                    final state = context.read<AppState>();
                    final bakeryId = state.currentBakery?.id ?? 1;

                    if (isEdit) {
                      await state.updateItem(existingItem.copyWith(
                        name: name,
                        price: price,
                        category: selectedCategory,
                        description: descController.text.trim(),
                        imageUrl: imageController.text.trim(),
                        inStock: inStock,
                      ));
                    } else {
                      await state.addItem(BakeryItem(
                        name: name,
                        price: price,
                        category: selectedCategory,
                        description: descController.text.trim(),
                        imageUrl: imageController.text.trim(),
                        inStock: inStock,
                        bakeryId: bakeryId,
                      ));
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Text(isEdit ? 'Save Changes' : 'Add Item'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Delete Confirmation Dialog
  void _confirmDelete(BakeryItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item?'),
        content: Text('Are you sure you want to delete "${item.name}" from your bakery menu?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: BreadHubTheme.errorColor),
            onPressed: () async {
              await context.read<AppState>().deleteItem(item.id!);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final items = state.items;

    if (state.shouldOpenAddItemDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && state.shouldOpenAddItemDialog) {
          state.consumeOpenAddItemDialogFlag();
          _showItemFormDialog();
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: BreadHubTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        title: const Text('Bakery Inventory', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              if (state.currentBakery != null) {
                state.loadItemsForBakery(state.currentBakery!.id!);
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemFormDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add New Item'),
        backgroundColor: BreadHubTheme.primaryColor,
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 80,
                    color: BreadHubTheme.onSurfaceVariant.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No items in inventory',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => _showItemFormDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Your First Bakery Item'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.imageUrl,
                                width: 75,
                                height: 75,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 75,
                                  height: 75,
                                  color: BreadHubTheme.surfaceContainer,
                                  child: Center(
                                    child: Image.asset('assets/breadhub_icon.png', width: 36, height: 36),
                                  ),
                                ),
                              ),
                            ),
                            if (!item.inStock)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'OUT OF\nSTOCK',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),

                        // Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppState.formatIDR(item.price),
                                style: textTheme.bodySmall?.copyWith(
                                  color: BreadHubTheme.secondaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: BreadHubTheme.surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      item.category,
                                      style: const TextStyle(fontSize: 10, color: BreadHubTheme.onSurfaceVariant),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Stock Toggle Switch & Actions
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  item.inStock ? 'In Stock' : 'Out of Stock',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: item.inStock ? Colors.green.shade700 : Colors.red.shade700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Transform.scale(
                                  scale: 0.75,
                                  child: Switch(
                                    value: item.inStock,
                                    activeThumbColor: Colors.green.shade700,
                                    onChanged: (val) {
                                      state.updateItem(item.copyWith(inStock: val));
                                    },
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: BreadHubTheme.primaryColor, size: 20),
                                  onPressed: () => _showItemFormDialog(item),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: BreadHubTheme.errorColor, size: 20),
                                  onPressed: () => _confirmDelete(item),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
