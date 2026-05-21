part of '../../app/earth_sweets_app.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AppHeader(),
            SectionPad(
              top: 36,
              bottom: 36,
              child: ValueListenableBuilder<List<CartItem>>(
                valueListenable: CartSession.items,
                builder: (context, items, _) {
                  final count = CartSession.itemCount;
                  final title = count > 0 ? 'Your Cart ($count)' : 'Your Cart';
                  if (items.isEmpty) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionTitle(title: title),
                        const SizedBox(height: 18),
                        PanelBox(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Your cart is empty',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Browse the shop and add items to place an order.',
                                style: TextStyle(color: AppColors.muted),
                              ),
                              const SizedBox(height: 18),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    Navigator.of(context).pushNamed('/'),
                                icon: const Icon(Icons.storefront_outlined),
                                label: const Text('Start Shopping'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  final subtotal = CartSession.subtotal;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(title: title),
                      const SizedBox(height: 18),
                      PanelBox(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...items.map((item) => _CartItemRow(item: item)),
                            const Divider(color: AppColors.border),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: CartSession.clear,
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Clear Cart'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      PanelBox(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Order Summary',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            PriceLine(
                              label: 'Subtotal',
                              value: _cartMoney(subtotal),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Delivery fee calculated at checkout.',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                            const Divider(color: AppColors.border),
                            PriceLine(
                              label: 'Estimated Total',
                              value: _cartMoney(subtotal),
                              strong: true,
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  Navigator.of(context).pushNamed('/'),
                              icon: const Icon(Icons.storefront_outlined),
                              label: const Text('Continue Shopping'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const AppFooter(topMargin: 12),
          ],
        ),
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 520;
        final qtyControls = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () =>
                  CartSession.updateQuantity(item, item.quantity - 1),
              icon: const Icon(Icons.remove_rounded, size: 18),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(6),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${item.quantity}',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
            IconButton(
              onPressed: () =>
                  CartSession.updateQuantity(item, item.quantity + 1),
              icon: const Icon(Icons.add_rounded, size: 18),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(6),
            ),
          ],
        );

        final productInfo = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Size: ${item.size}',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(_money(item.unitPrice), style: const TextStyle(fontSize: 12)),
          ],
        );

        if (isNarrow) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: ProductImageView(
                        source: item.product.image,
                        width: 52,
                        height: 52,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: productInfo),
                    IconButton(
                      onPressed: () => CartSession.removeItem(item),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    qtyControls,
                    const Spacer(),
                    Text(
                      _money(item.total),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const Divider(color: AppColors.border),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ProductImageView(
                  source: item.product.image,
                  width: 56,
                  height: 56,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: productInfo),
              qtyControls,
              const SizedBox(width: 16),
              SizedBox(
                width: 90,
                child: Text(
                  _money(item.total),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => CartSession.removeItem(item),
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _cartMoney(double value) {
  return 'Rs.${value.toStringAsFixed(2)}';
}
