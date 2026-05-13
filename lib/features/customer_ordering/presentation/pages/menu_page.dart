import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/cart_entities.dart';
import '../../domain/entities/menu_entities.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/menu_cubit.dart';
import '../cubits/order_cubit.dart';
import 'order_confirmation_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key, required this.tableId});

  final String tableId;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<MenuCubit>().loadMenu(widget.tableId);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MenuCubit, MenuState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final menuData = state.menuData;
        if (state.isLoading || menuData == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Loading the menu...')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        return DefaultTabController(
          length: menuData.categories.length,
          child: Scaffold(
            body: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return <Widget>[
                  SliverAppBar(
                    expandedHeight: 160,
                    pinned: true,
                    title: Text(menuData.restaurant.name),
                    flexibleSpace: FlexibleSpaceBar(
                      background: _MenuHeader(
                        restaurant: menuData.restaurant,
                        tableId: widget.tableId,
                      ),
                    ),
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(88),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.search),
                                hintText: 'Search menu items',
                                filled: true,
                                border: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          TabBar(
                            isScrollable: true,
                            tabAlignment: TabAlignment.start,
                            labelColor: Theme.of(context).colorScheme.onPrimary,
                            unselectedLabelColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary.withValues(alpha: 0.85),
                            indicatorColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                            indicatorWeight: 3,
                            labelStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                            tabs: menuData.categories
                                .map((category) => Tab(text: category.name))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ];
              },
              body: TabBarView(
                children: menuData.categories.map((category) {
                  final filteredItems = menuData.items
                      .where((item) {
                        final matchesCategory = item.categoryId == category.id;
                        final query = _searchController.text
                            .trim()
                            .toLowerCase();
                        final matchesQuery =
                            query.isEmpty ||
                            item.name.toLowerCase().contains(query) ||
                            item.description.toLowerCase().contains(query);
                        return matchesCategory && matchesQuery;
                      })
                      .toList(growable: false);

                  if (filteredItems.isEmpty) {
                    return const Center(
                      child: Text('No matching items found.'),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                    itemCount: filteredItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return _MenuItemCard(
                        item: item,
                        onAdd: () => _showCustomizationSheet(context, item),
                      );
                    },
                  );
                }).toList(),
              ),
            ),
            bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
              builder: (context, cartState) {
                if (cartState.items.isEmpty) {
                  return const SizedBox.shrink();
                }

                return SafeArea(
                  minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: FilledButton(
                    onPressed: () =>
                        _openCartSheet(context, menuData.restaurant.tableId),
                    child: Text(
                      'View cart • ${cartState.totalQuantity} items • ${_formatCurrency(cartState.subtotal)}',
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _showCustomizationSheet(
    BuildContext context,
    MenuItem item,
  ) async {
    final selectedQuantities = <int, int>{};

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        int quantity = 1;
        return StatefulBuilder(
          builder: (context, setState) {
            return SafeArea(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 16,
                      bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          item.name,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(item.description),
                        const SizedBox(height: 16),
                        for (final group
                            in item.customizationGroups) ...<Widget>[
                          Text(
                            group.name,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: group.options.map((option) {
                              final isSelected =
                                  selectedQuantities[option.id] != null;
                              final colorScheme = Theme.of(context).colorScheme;
                              return FilterChip(
                                selected: isSelected,
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.surface,
                                selectedColor: colorScheme.primary,
                                checkmarkColor: Colors.white,
                                side: BorderSide(
                                  color: isSelected
                                      ? colorScheme.primary
                                      : Colors.black12,
                                ),
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight: FontWeight.w600,
                                ),
                                label: Text(
                                  '${option.name} (+${_formatCurrency(option.priceModifier)})',
                                ),
                                onSelected: (selected) {
                                  setState(() {
                                    if (!selected) {
                                      selectedQuantities.remove(option.id);
                                      return;
                                    }
                                    if (group.maxSelections == 1) {
                                      for (final optionId in group.options.map(
                                        (o) => o.id,
                                      )) {
                                        selectedQuantities.remove(optionId);
                                      }
                                    }
                                    selectedQuantities[option.id] = 1;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            IconButton(
                              onPressed: quantity > 1
                                  ? () => setState(() => quantity -= 1)
                                  : null,
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text(
                              'Quantity: $quantity',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            IconButton(
                              onPressed: () => setState(() => quantity += 1),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: () {
                            final customizations = item.customizationGroups
                                .expand((group) => group.options)
                                .where(
                                  (option) =>
                                      selectedQuantities.containsKey(option.id),
                                )
                                .map(
                                  (option) => SelectedCustomization(
                                    optionId: option.id,
                                    name: option.name,
                                    quantity:
                                        selectedQuantities[option.id] ?? 1,
                                    priceModifier: option.priceModifier,
                                  ),
                                )
                                .toList(growable: false);
                            context.read<CartCubit>().addItem(
                              item,
                              customizations,
                            );
                            Navigator.of(sheetContext).pop();
                          },
                          child: const Text('Add to cart'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openCartSheet(BuildContext context, String tableId) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: BlocBuilder<CartCubit, CartState>(
                builder: (context, cartState) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            MediaQuery.of(sheetContext).size.height * 0.45,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'Your cart',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          if (cartState.items.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: Center(child: Text('Your cart is empty.')),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: cartState.items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final item = cartState.items[index];
                                return Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Expanded(
                                              child: Text(
                                                item.menuItem.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              _formatCurrency(item.totalPrice),
                                            ),
                                          ],
                                        ),
                                        if (item
                                            .customizations
                                            .isNotEmpty) ...<Widget>[
                                          const SizedBox(height: 6),
                                          Text(
                                            item.customizations
                                                .map(
                                                  (customization) =>
                                                      customization.name,
                                                )
                                                .join(', '),
                                            style: const TextStyle(
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 8),
                                        Row(
                                          children: <Widget>[
                                            IconButton(
                                              onPressed: () => context
                                                  .read<CartCubit>()
                                                  .decrease(item.id),
                                              icon: const Icon(
                                                Icons.remove_circle_outline,
                                              ),
                                            ),
                                            Text('${item.quantity}'),
                                            IconButton(
                                              onPressed: () => context
                                                  .read<CartCubit>()
                                                  .increase(item.id),
                                              icon: const Icon(
                                                Icons.add_circle_outline,
                                              ),
                                            ),
                                            const Spacer(),
                                            TextButton(
                                              onPressed: () => context
                                                  .read<CartCubit>()
                                                  .remove(item.id),
                                              child: const Text('Remove'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _noteController,
                            maxLines: 3,
                            minLines: 2,
                            textAlignVertical: TextAlignVertical.top,
                            decoration: const InputDecoration(
                              labelText: 'Customer note',
                              hintText: 'For example: No MSG, please',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          BlocConsumer<OrderCubit, OrderState>(
                            listener: (context, orderState) {
                              if (orderState.errorMessage != null) {
                                ScaffoldMessenger.of(sheetContext).showSnackBar(
                                  SnackBar(
                                    content: Text(orderState.errorMessage!),
                                  ),
                                );
                              }
                            },
                            builder: (context, orderState) {
                              return FilledButton(
                                onPressed:
                                    cartState.items.isEmpty ||
                                        orderState.isSubmitting
                                    ? null
                                    : () async {
                                        final receipt = await context
                                            .read<OrderCubit>()
                                            .submitOrder(
                                              tableId: tableId,
                                              cartItems: cartState.items,
                                              customerNote:
                                                  _noteController.text
                                                      .trim()
                                                      .isEmpty
                                                  ? null
                                                  : _noteController.text.trim(),
                                            );
                                        if (receipt == null ||
                                            !context.mounted) {
                                          return;
                                        }
                                        context.read<CartCubit>().clear();
                                        Navigator.of(sheetContext).pop();
                                        await Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                OrderConfirmationPage(
                                                  orderId: receipt.orderId,
                                                ),
                                          ),
                                        );
                                      },
                                child: Text(
                                  orderState.isSubmitting
                                      ? 'Submitting...'
                                      : 'Submit order • ${_formatCurrency(cartState.subtotal)}',
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader({required this.restaurant, required this.tableId});

  final Restaurant restaurant;
  final String tableId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 88, 16, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[Color(0xFF0F766E), Color(0xFF134E4A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Text(
            restaurant.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text('Table $tableId', style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  const _MenuItemCard({required this.item, required this.onAdd});

  final MenuItem item;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.description,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _formatCurrency(item.price),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            if (item.customizationGroups.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                '${item.customizationGroups.length} customization group(s)',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.black54),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: onAdd,
                child: const Text('Customize & add'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatCurrency(double value) {
  return '\$${value.toStringAsFixed(2)}';
}