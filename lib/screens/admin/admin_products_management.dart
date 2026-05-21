part of '../../app/earth_sweets_app.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController(text: '50');
  final _badgeController = TextEditingController(text: 'Fresh');
  final _descriptionController = TextEditingController();

  String? _selectedImage;
  bool _featured = true;
  bool _isLoading = true;
  bool _isSubmitting = false;
  List<String> _availableImages = [];
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _badgeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        ApiService.fetchAdminProducts(),
        ApiService.fetchProductImages(),
      ]);
      final products = results[0] as List<Product>;
      final images = results[1] as List<Map<String, dynamic>>;
      setState(() {
        _products = products;
        _availableImages = images
            .map((item) => item['url'].toString())
            .toList();
        _selectedImage ??= _availableImages.isEmpty
            ? null
            : _availableImages.first;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Products load nahi ho sake: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pehle uploads folder wali image select karein'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ApiService.addProduct(
        nameEn: _nameController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        descriptionEn: _descriptionController.text.trim(),
        imageUrl: _selectedImage,
        badge: _badgeController.text.trim().isEmpty
            ? null
            : _badgeController.text.trim(),
        stockQty: int.tryParse(_stockController.text.trim()) ?? 0,
        isFeatured: _featured,
      );

      _nameController.clear();
      _priceController.clear();
      _descriptionController.clear();
      _stockController.text = '50';
      _badgeController.text = 'Fresh';
      _featured = true;
      await _loadData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product add ho gaya. Home page par show hoga.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Product add nahi hua: $error')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text('${product.name} ko remove karna hai?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await ApiService.deleteProduct(product.id);
    await _loadData();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Product remove ho gaya')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionHeader(
            title: 'Products',
            subtitle:
                'Uploads folder ki images se products add aur manage karein',
            actions: [
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _loadData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Refresh'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ResponsiveWrap(
                  minItemWidth: 220,
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    AdminMetricTile(
                      icon: Icons.inventory_2_outlined,
                      label: 'Database Products',
                      value: '${_products.length}',
                      tint: const Color(0xFFDFF3E6),
                    ),
                    AdminMetricTile(
                      icon: Icons.image_outlined,
                      label: 'Upload Images',
                      value: '${_availableImages.length}',
                      tint: const Color(0xFFE3F0FF),
                    ),
                    AdminMetricTile(
                      icon: Icons.payments_outlined,
                      label: 'Payments',
                      value: '4 Methods',
                      tint: const Color(0xFFFFEBC7),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _AddProductCard(
                  formKey: _formKey,
                  nameController: _nameController,
                  priceController: _priceController,
                  stockController: _stockController,
                  badgeController: _badgeController,
                  descriptionController: _descriptionController,
                  availableImages: _availableImages,
                  selectedImage: _selectedImage,
                  featured: _featured,
                  submitting: _isSubmitting,
                  onImage: (value) => setState(() => _selectedImage = value),
                  onFeatured: (value) => setState(() => _featured = value),
                  onSubmit: _addProduct,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Existing Products',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      'Home page live list',
                      style: TextStyle(
                        color: AppColors.primary.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (_products.isEmpty)
                  const AdminEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'No Products',
                    subtitle:
                        'Add product form se pehla product create karein.',
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 1000
                          ? 3
                          : constraints.maxWidth >= 650
                          ? 2
                          : 1;
                      return ResponsiveGrid(
                        columns: columns,
                        spacing: 14,
                        runSpacing: 14,
                        children: _products
                            .map(
                              (product) => _AdminProductCard(
                                product: product,
                                onDelete: () => _deleteProduct(product),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddProductCard extends StatelessWidget {
  const _AddProductCard({
    required this.formKey,
    required this.nameController,
    required this.priceController,
    required this.stockController,
    required this.badgeController,
    required this.descriptionController,
    required this.availableImages,
    required this.selectedImage,
    required this.featured,
    required this.submitting,
    required this.onImage,
    required this.onFeatured,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController priceController;
  final TextEditingController stockController;
  final TextEditingController badgeController;
  final TextEditingController descriptionController;
  final List<String> availableImages;
  final String? selectedImage;
  final bool featured;
  final bool submitting;
  final ValueChanged<String> onImage;
  final ValueChanged<bool> onFeatured;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return AdminPanel(
      child: Form(
        key: formKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 860;
            final fields = Column(
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Price (Rs.)',
                          prefixIcon: Icon(Icons.currency_rupee_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          return double.tryParse(value.trim()) == null
                              ? 'Valid price likhein'
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stock',
                          prefixIcon: Icon(Icons.warehouse_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: badgeController,
                  decoration: const InputDecoration(
                    labelText: 'Badge',
                    prefixIcon: Icon(Icons.local_offer_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: featured,
                  onChanged: onFeatured,
                  title: const Text(
                    'Featured product',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Home page par pehle show hoga'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: submitting ? null : onSubmit,
                    icon: submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add_rounded),
                    label: Text(submitting ? 'Adding...' : 'Add Product'),
                  ),
                ),
              ],
            );
            final images = _ImagePickerStrip(
              images: availableImages,
              selectedImage: selectedImage,
              onImage: onImage,
            );

            if (!wide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [images, const SizedBox(height: 20), fields],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: images),
                const SizedBox(width: 22),
                Expanded(flex: 6, child: fields),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ImagePickerStrip extends StatelessWidget {
  const _ImagePickerStrip({
    required this.images,
    required this.selectedImage,
    required this.onImage,
  });

  final List<String> images;
  final String? selectedImage;
  final ValueChanged<String> onImage;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return const AdminEmptyState(
        icon: Icons.folder_off_outlined,
        title: 'No Upload Images',
        subtitle: 'Backend uploads/products folder me images add karein.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Product Image',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 300,
          child: GridView.builder(
            itemCount: images.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final image = images[index];
              final selected = image == selectedImage;
              return InkWell(
                onTap: () => onImage(image),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                      width: selected ? 3 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProductImageView(source: image),
                      if (selected)
                        const Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: EdgeInsets.all(6),
                            child: CircleAvatar(
                              radius: 13,
                              backgroundColor: AppColors.primary,
                              child: Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (selectedImage != null) ...[
          const SizedBox(height: 10),
          Text(
            selectedImage!.split('/').last,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _AdminProductCard extends StatelessWidget {
  const _AdminProductCard({required this.product, required this.onDelete});

  final Product product;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AdminPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: AspectRatio(
              aspectRatio: 1.8,
              child: ProductImageView(source: product.image),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    BadgeLabel(
                      label: 'Rs. ${product.price.toStringAsFixed(0)}',
                      pale: true,
                    ),
                    BadgeLabel(label: 'Stock ${product.stock}', pale: true),
                    if (product.badge != null)
                      BadgeLabel(label: product.badge!, pale: true),
                  ],
                ),
                if (product.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
