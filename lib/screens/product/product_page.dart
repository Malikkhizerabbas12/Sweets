part of '../../app/earth_sweets_app.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({this.slug = 'gur-cube', super.key});

  final String slug;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int active = 0;
  String size = '500g';
  String paymentMethod = 'cod';
  int quantity = 1;
  late final Future<Product> productFuture;
  late final Future<List<PaymentMethodInfo>> paymentMethodsFuture;

  @override
  void initState() {
    super.initState();
    productFuture = ApiService.fetchProduct(widget.slug);
    paymentMethodsFuture = ApiService.fetchPaymentMethods();
    paymentMethodsFuture
        .then((methods) {
          if (!mounted || methods.isEmpty) return;
          if (methods.every((method) => method.id != paymentMethod)) {
            setState(() => paymentMethod = methods.first.id);
          }
        })
        .catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product>(
      future: productFuture,
      builder: (context, snapshot) {
        final product = snapshot.data ?? products.first;
        final gallery = List<String>.filled(4, product.image);
        return Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                const AppHeader(),
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData)
                  const LinearProgressIndicator(minHeight: 2),
                SectionPad(
                  top: 22,
                  bottom: 0,
                  child: Breadcrumb(
                    items: ['Home', product.category, product.name],
                    onHome: () => Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil('/', (route) => false),
                  ),
                ),
                SectionPad(
                  top: 18,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 900;
                      final galleryWidget = ProductGallery(
                        active: active,
                        images: gallery,
                        onSelect: (index) => setState(() => active = index),
                      );
                      final details = FutureBuilder<List<PaymentMethodInfo>>(
                        future: paymentMethodsFuture,
                        builder: (context, methodsSnapshot) {
                          return ProductDetails(
                            product: product,
                            size: size,
                            paymentMethod: paymentMethod,
                            paymentMethods: methodsSnapshot.data ?? const [],
                            quantity: quantity,
                            onSize: (value) => setState(() => size = value),
                            onPayment: (value) => setState(() {
                              paymentMethod = value;
                            }),
                            onMinus: () => setState(
                              () => quantity = math.max(1, quantity - 1),
                            ),
                            onPlus: () => setState(() => quantity += 1),
                          );
                        },
                      );
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: galleryWidget),
                            const SizedBox(width: 42),
                            Expanded(child: details),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          galleryWidget,
                          const SizedBox(height: 30),
                          details,
                        ],
                      );
                    },
                  ),
                ),
                ProductInfoTabs(product: product),
                const RelatedProductsSection(),
                const AppFooter(topMargin: 58),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ProductGallery extends StatelessWidget {
  const ProductGallery({
    required this.active,
    required this.images,
    required this.onSelect,
    super.key,
  });

  final int active;
  final List<String> images;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 520;
        final thumbs = List.generate(
          images.length,
          (index) => GestureDetector(
            onTap: () => onSelect(index),
            child: Container(
              height: 68,
              width: 68,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: active == index ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ProductImageView(source: images[index]),
            ),
          ),
        );
        final image = ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 1,
            child: ProductImageView(source: images[active]),
          ),
        );
        if (isNarrow) {
          return Column(
            children: [
              image,
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: thumbs
                      .map(
                        (t) => Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: t,
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: thumbs
                  .map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: t,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(width: 16),
            Expanded(child: image),
          ],
        );
      },
    );
  }
}

class _DeliveryInfo {
  const _DeliveryInfo({required this.city, required this.address});

  final String city;
  final String address;
}

class ProductDetails extends StatelessWidget {
  const ProductDetails({
    required this.product,
    required this.size,
    required this.paymentMethod,
    required this.paymentMethods,
    required this.quantity,
    required this.onSize,
    required this.onPayment,
    required this.onMinus,
    required this.onPlus,
    super.key,
  });

  final Product product;
  final String size;
  final String paymentMethod;
  final List<PaymentMethodInfo> paymentMethods;
  final int quantity;
  final ValueChanged<String> onSize;
  final ValueChanged<String> onPayment;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  static const List<PaymentMethodInfo> fallbackPaymentMethods = [
    PaymentMethodInfo(
      id: 'cod',
      name: 'Cash on Delivery',
      shortName: 'COD',
      instructions: 'Parcel receive karte waqt cash pay karein.',
    ),
    PaymentMethodInfo(
      id: 'jazzcash',
      name: 'JazzCash',
      shortName: 'JazzCash',
      instructions: 'JazzCash payment details will appear here.',
    ),
    PaymentMethodInfo(
      id: 'easypaisa',
      name: 'EasyPaisa',
      shortName: 'EasyPaisa',
      instructions: 'EasyPaisa payment details will appear here.',
    ),
    PaymentMethodInfo(
      id: 'bank_transfer',
      name: 'Bank Transfer',
      shortName: 'Bank',
      instructions: 'Bank transfer details will appear here.',
    ),
    PaymentMethodInfo(
      id: 'stripe',
      name: 'Card Payment',
      shortName: 'Card',
      instructions: 'Pay securely by debit or credit card through Stripe.',
    ),
  ];

  List<PaymentMethodInfo> _resolvedPaymentMethods() {
    return paymentMethods.isNotEmpty ? paymentMethods : fallbackPaymentMethods;
  }

  PaymentMethodInfo _selectedPaymentMethod() {
    final methods = _resolvedPaymentMethods();
    return methods.firstWhere(
      (method) => method.id == paymentMethod,
      orElse: () => methods.first,
    );
  }

  IconData _paymentIcon(String id) {
    return switch (id) {
      'cod' => Icons.payments_outlined,
      'jazzcash' => Icons.account_balance_wallet_outlined,
      'easypaisa' => Icons.phone_android_outlined,
      'bank_transfer' => Icons.account_balance_outlined,
      _ => Icons.credit_card_outlined,
    };
  }

  String _paymentNotes(PaymentMethodInfo method) {
    final instructions = method.instructions.trim();
    if (method.id == 'cod') {
      return instructions.isNotEmpty ? instructions : 'Cash on delivery';
    }
    final buffer = StringBuffer();
    final hasAccount =
        method.accountName.isNotEmpty || method.accountNumber.isNotEmpty;
    if (hasAccount) {
      buffer.write('Account: ');
      if (method.accountName.isNotEmpty) {
        buffer.write(method.accountName);
      }
      if (method.accountNumber.isNotEmpty) {
        if (method.accountName.isNotEmpty) buffer.write(' ');
        buffer.write(method.accountNumber);
      }
    }
    if (instructions.isNotEmpty) {
      if (hasAccount) buffer.write('. ');
      buffer.write(instructions);
    }
    final text = buffer.toString().trim();
    return text.isEmpty ? 'Payment details will be shared on WhatsApp.' : text;
  }

  void _copyValue(BuildContext context, String label, String value) {
    final text = value.trim();
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$label copied')));
  }

  Widget _paymentMethodCard(
    BuildContext context,
    PaymentMethodInfo method,
    PaymentMethodInfo selectedMethod,
  ) {
    final isSelected = paymentMethod == method.id;
    final hasAccount =
        method.accountName.isNotEmpty || method.accountNumber.isNotEmpty;
    final accent = isSelected ? AppColors.primary : AppColors.border;

    return InkWell(
      onTap: () => onPayment(method.id),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.08)
              : Colors.white,
          border: Border.all(color: accent, width: isSelected ? 1.4 : 1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.05 : 0.02),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.accent.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _paymentIcon(method.id),
                    color: isSelected ? Colors.white : AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.shortName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                      if (method.name != method.shortName)
                        Text(
                          method.name,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 18,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (hasAccount) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      method.accountName.isNotEmpty
                          ? method.accountName
                          : method.accountNumber,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _copyValue(
                      context,
                      'Account number',
                      method.accountNumber.isNotEmpty
                          ? method.accountNumber
                          : method.accountName,
                    ),
                    child: const Text('Copy'),
                  ),
                ],
              ),
              if (method.accountNumber.isNotEmpty)
                Text(
                  method.accountNumber,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    letterSpacing: 0.2,
                  ),
                ),
            ] else
              Text(
                method.instructions.isNotEmpty
                    ? method.instructions
                    : 'No account details needed.',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }

  double _calculatePrice() {
    // Base price is for 500g
    final basePrice = product.price;
    return switch (size) {
      '250g' => basePrice / 2,
      '500g' => basePrice,
      '1kg' => basePrice * 2,
      _ => basePrice,
    };
  }

  Future<_DeliveryInfo?> _collectDeliveryInfo(BuildContext context) async {
    final cityController = TextEditingController();
    final addressController = TextEditingController();
    String? errorText;

    final info = await showDialog<_DeliveryInfo>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Delivery Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: cityController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Delivery Address',
                ),
              ),
              if (errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  errorText!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final city = cityController.text.trim();
                final address = addressController.text.trim();
                if (city.isEmpty || address.isEmpty) {
                  setState(
                    () => errorText =
                        'Please enter both city and delivery address.',
                  );
                  return;
                }
                Navigator.of(
                  context,
                ).pop(_DeliveryInfo(city: city, address: address));
              },
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );

    cityController.dispose();
    addressController.dispose();
    return info;
  }

  void _addToCart(BuildContext context) {
    final unitPrice = _calculatePrice();
    CartSession.addItem(
      product: product,
      size: size,
      quantity: quantity,
      unitPrice: unitPrice,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart.'),
        action: SnackBarAction(
          label: 'View Cart',
          onPressed: () => Navigator.of(context).pushNamed('/cart'),
        ),
      ),
    );
  }

  Future<void> _buyNow(BuildContext context) async {
    if (!AuthSession.isSignedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to place an order')),
      );
      Navigator.of(context).pushNamed('/login');
      return;
    }

    final deliveryInfo = await _collectDeliveryInfo(context);
    if (deliveryInfo == null) return;

    try {
      final calculatedPrice = _calculatePrice();
      final totalPrice = calculatedPrice * quantity;
      final selectedMethod = _selectedPaymentMethod();

      final response = await ApiService.placeOrder(
        customerName: AuthSession.name ?? 'Customer',
        customerPhone: AuthSession.phone ?? '',
        customerCity: deliveryInfo.city,
        deliveryAddress: deliveryInfo.address,
        paymentMethod: paymentMethod,
        notes: _paymentNotes(selectedMethod),
        items: [
          {
            'product_id': product.id,
            'product_name': product.name,
            'size': size,
            'quantity': quantity,
            'price': calculatedPrice.toInt(),
            'total': totalPrice.toInt(),
          },
        ],
        customerId: AuthSession.userId,
      );

      if (!context.mounted) return;
      if (response['success'] == true) {
        final checkoutUrl = response['checkout_url']?.toString();
        if (paymentMethod == 'stripe' &&
            checkoutUrl != null &&
            checkoutUrl.isNotEmpty) {
          await launchUrl(
            Uri.parse(checkoutUrl),
            mode: LaunchMode.externalApplication,
          );
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Order #${response['order_number']} placed successfully!',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pushNamed('/orders');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Order failed')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final calculatedPrice = _calculatePrice();
    final totalPrice = calculatedPrice * quantity;
    final methods = _resolvedPaymentMethods();
    final selectedMethod = _selectedPaymentMethod();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.badge != null) BadgeLabel(label: product.badge!),
        const SizedBox(height: 12),
        Text(
          product.name,
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Rs. ${totalPrice.toStringAsFixed(0)}',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 25,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'Inclusive of all taxes',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 18),
        Text(
          product.description,
          style: const TextStyle(color: AppColors.muted, height: 1.55),
        ),
        const SizedBox(height: 22),
        ResponsiveWrap(
          minItemWidth: 116,
          spacing: 12,
          runSpacing: 14,
          children: const [
            MiniPromise(icon: Icons.science_outlined, title: '100% Natural'),
            MiniPromise(icon: Icons.eco_outlined, title: 'No Chemicals'),
            MiniPromise(icon: Icons.grass_outlined, title: 'Rich in Minerals'),
            MiniPromise(icon: Icons.favorite_border, title: 'Healthy Choice'),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Size:', style: TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: ['250g', '500g', '1kg']
              .map(
                (value) => ChoiceChip(
                  selected: size == value,
                  onSelected: (_) => onSize(value),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: size == value ? Colors.white : AppColors.text,
                    fontWeight: FontWeight.w800,
                  ),
                  label: Text(value),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 22),
        const Text('Quantity:', style: TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onMinus,
                icon: const Icon(Icons.remove_rounded),
              ),
              Container(
                width: 58,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  border: Border.symmetric(
                    vertical: BorderSide(color: AppColors.border),
                  ),
                ),
                child: Text(
                  '$quantity',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              IconButton(
                onPressed: onPlus,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Payment Method:',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        const Text(
          'Select how you want to pay',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 10),
        ResponsiveWrap(
          minItemWidth: 200,
          spacing: 12,
          runSpacing: 12,
          children: methods
              .map(
                (method) => _paymentMethodCard(context, method, selectedMethod),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _paymentIcon(selectedMethod.id),
                    color: AppColors.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Payment Details',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  Text(
                    selectedMethod.shortName,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Selected method: ${selectedMethod.name}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              if (selectedMethod.accountName.isNotEmpty ||
                  selectedMethod.accountNumber.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (selectedMethod.accountName.isNotEmpty) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Name: ${selectedMethod.accountName}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _copyValue(
                                context,
                                'Account name',
                                selectedMethod.accountName,
                              ),
                              icon: const Icon(Icons.copy_rounded, size: 18),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],
                      if (selectedMethod.accountNumber.isNotEmpty)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Number: ${selectedMethod.accountNumber}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _copyValue(
                                context,
                                'Account number',
                                selectedMethod.accountNumber,
                              ),
                              icon: const Icon(Icons.copy_rounded, size: 18),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              if (selectedMethod.instructions.isNotEmpty) ...[
                if (selectedMethod.accountName.isNotEmpty ||
                    selectedMethod.accountNumber.isNotEmpty)
                  const SizedBox(height: 8),
                Text(
                  selectedMethod.instructions,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
              if (selectedMethod.id != 'cod') ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pay to the account above, then confirm order on WhatsApp if needed.',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 420;
            final buttons = [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _addToCart(context),
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('Add to Cart'),
                ),
              ),
              const SizedBox(width: 12, height: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _buyNow(context),
                  child: const Text('Buy Now'),
                ),
              ),
            ];
            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [buttons[0], buttons[1], buttons[2]],
              );
            }
            return Row(children: buttons);
          },
        ),
        TextButton.icon(
          onPressed: () => ApiService.openWhatsApp(
            'Hi, mujhe ${product.name} order karna hai. Qty: $quantity, Payment: ${selectedMethod.shortName}',
          ),
          icon: const Icon(Icons.chat_outlined, size: 18),
          label: const Text('Order on WhatsApp'),
        ),
        const SizedBox(height: 16),
        const Divider(color: AppColors.border),
        const SizedBox(height: 14),
        ResponsiveWrap(
          minItemWidth: 170,
          spacing: 16,
          runSpacing: 16,
          children: storeFeatures
              .map(
                (feature) => Row(
                  children: [
                    RoundIcon(icon: feature.icon, size: 38),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            feature.title,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            feature.subtitle,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class ProductInfoTabs extends StatefulWidget {
  const ProductInfoTabs({required this.product, super.key});

  final Product product;

  @override
  State<ProductInfoTabs> createState() => _ProductInfoTabsState();
}

class _ProductInfoTabsState extends State<ProductInfoTabs> {
  int activeTab = 0;

  Widget _infoTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    final product = widget.product;
    return LayoutBuilder(
      builder: (context, constraints) {
        final left = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.description,
              style: const TextStyle(color: AppColors.muted, height: 1.55),
            ),
            const SizedBox(height: 16),
            const BulletList(
              items: [
                '100% Pure & Natural Jaggery',
                'No Chemicals, No Preservatives',
                'Rich in Iron, Calcium & Minerals',
                'Boosts Immunity & Energy',
                'Good for Digestion',
                'Ideal for Tea, Sweets, Cooking & Daily Use',
              ],
            ),
          ],
        );
        final right = Column(
          children: const [
            DetailPromise(
              title: '100% Natural',
              subtitle: 'Made from pure sugarcane juice',
            ),
            DetailPromise(
              title: 'Traditional Process',
              subtitle: 'Prepared in hygienic traditional way',
            ),
            DetailPromise(
              title: 'Rich in Nutrients',
              subtitle: 'Good source of minerals & energy',
            ),
            DetailPromise(
              title: 'No Artificial Additives',
              subtitle: 'Free from chemicals & preservatives',
            ),
          ],
        );
        if (constraints.maxWidth >= 760) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 38),
              Expanded(child: right),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [left, const SizedBox(height: 24), right],
        );
      },
    );
  }

  Widget _buildAdditionalInfo() {
    final product = widget.product;
    return ResponsiveWrap(
      minItemWidth: 180,
      spacing: 16,
      runSpacing: 16,
      children: [
        _infoTile('Category', product.category),
        _infoTile('Stock Available', product.stock.toString()),
        _infoTile('Units Sold', product.sold.toString()),
        _infoTile('Rating', product.rating.toStringAsFixed(1)),
        _infoTile('Reviews', product.reviews.toString()),
        _infoTile('SKU', product.slug),
      ],
    );
  }

  Widget _buildReviews() {
    final product = widget.product;
    final ratingText = product.rating.toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer Reviews',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(
            5,
            (index) => Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                index < product.rating.round()
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$ratingText / 5.0 based on ${product.reviews} reviews',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Text(
            'Reviews are being collected. Your feedback helps other customers.',
            style: TextStyle(color: AppColors.muted, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveContent() {
    return switch (activeTab) {
      1 => _buildAdditionalInfo(),
      2 => _buildReviews(),
      _ => _buildDescription(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return SectionPad(
      top: 54,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                TabLabel(
                  label: 'Description',
                  selected: activeTab == 0,
                  onTap: () => setState(() => activeTab = 0),
                ),
                TabLabel(
                  label: 'Additional Information',
                  selected: activeTab == 1,
                  onTap: () => setState(() => activeTab = 1),
                ),
                TabLabel(
                  label: 'Reviews (${widget.product.reviews})',
                  selected: activeTab == 2,
                  onTap: () => setState(() => activeTab = 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(22),
            ),
            child: _buildActiveContent(),
          ),
        ],
      ),
    );
  }
}

class RelatedProductsSection extends StatelessWidget {
  const RelatedProductsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPad(
      top: 54,
      child: Column(
        children: [
          const SectionTitle(title: 'You May Also Like', centered: true),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 580
                  ? 3
                  : 2;
              return FutureBuilder<List<Product>>(
                future: ApiService.fetchProducts(),
                builder: (context, snapshot) {
                  final related = (snapshot.data ?? products).take(4).toList();
                  return ResponsiveGrid(
                    columns: columns,
                    spacing: 18,
                    runSpacing: 18,
                    children: related
                        .map((product) => ProductCard(product: product))
                        .toList(),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
