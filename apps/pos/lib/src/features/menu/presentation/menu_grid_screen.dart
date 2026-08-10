import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data/data.dart';

import '../../cart/presentation/cart_sidebar.dart';
import '../../cart/application/cart_service.dart';

class MenuGridScreen extends ConsumerWidget {
  const MenuGridScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Layout builder to check for tablet/smartphone mode
    return Scaffold(
      appBar: AppBar(
        title: const Text('Warunk Kopi Azhars POS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () {
              // TODO: Implement sync manual
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          )
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTabletLandscape = constraints.maxWidth > 800;

          if (isTabletLandscape) {
            // Tablet mode: Menu grid on left, Cart on right
            return Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildMenuGrid(context, ref),
                ),
                const VerticalDivider(width: 1),
                SizedBox(
                  width: 350,
                  child: CartSidebar(isTablet: true),
                ),
              ],
            );
          } else {
            // Smartphone mode (Portrait/Landscape small): Full menu, Cart via FloatingActionButton or BottomSheet
            return Stack(
              children: [
                _buildMenuGrid(context, ref),
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: FloatingActionButton.extended(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (context) => DraggableScrollableSheet(
                          initialChildSize: 0.9,
                          builder: (_, controller) => 
                            CartSidebar(isTablet: false, scrollController: controller),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Cart'),
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context, WidgetRef ref) {
    final menuItemsAsync = ref.watch(menuItemsProvider);

    return menuItemsAsync.when(
      data: (items) {
        if (items.isEmpty) {
          return const Center(child: Text('No menu available.'));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            childAspectRatio: 0.8,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  ref.read(cartServiceProvider.notifier).addItem(item);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        child: item.imageUrl != null 
                          ? ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              child: Image.network(item.imageUrl!, fit: BoxFit.cover),
                            )
                          : Icon(Icons.fastfood, size: 48, color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.name,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rp ${item.basePrice.toStringAsFixed(0)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }
}
