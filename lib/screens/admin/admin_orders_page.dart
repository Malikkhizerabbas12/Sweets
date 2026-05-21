part of '../../app/earth_sweets_app.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({this.embedded = false, super.key});

  final bool embedded;

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  String selectedStatus = 'all';
  String searchQuery = '';
  late Future<Map<String, dynamic>> ordersFuture;
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    _loadOrders();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _loadOrders() {
    ordersFuture = selectedStatus == 'all'
        ? ApiService.getAdminOrders()
        : ApiService.getAdminOrders(status: selectedStatus);
    setState(() {});
  }

  List<Map<String, dynamic>> _filterOrders(List orders) {
    final query = searchQuery.trim().toLowerCase();
    final mapped = orders
        .map((order) => Map<String, dynamic>.from(order as Map))
        .toList();
    if (query.isEmpty) return mapped;
    return mapped.where((order) {
      final orderNumber = (order['order_number'] ?? '')
          .toString()
          .toLowerCase();
      final customerName = (order['customer_name'] ?? '')
          .toString()
          .toLowerCase();
      final customerPhone = (order['customer_phone'] ?? '')
          .toString()
          .toLowerCase();
      return orderNumber.contains(query) ||
          customerName.contains(query) ||
          customerPhone.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        if (widget.embedded)
          const AdminSectionHeader(
            title: 'Orders',
            subtitle: 'Order status update, WhatsApp follow-up aur print tools',
          ),
        // Status filter chips
        Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Wrap(
              spacing: 8,
              children:
                  [
                        'all',
                        'pending',
                        'confirmed',
                        'processing',
                        'shipped',
                        'delivered',
                        'cancelled',
                      ]
                      .map(
                        (status) => FilterChip(
                          label: Text(
                            status.replaceAll('_', ' ').toUpperCase(),
                          ),
                          selected: selectedStatus == status,
                          onSelected: (_) {
                            setState(() => selectedStatus = status);
                            _loadOrders();
                          },
                        ),
                      )
                      .toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() => searchQuery = value);
            },
            decoration: const InputDecoration(
              hintText: 'Search by order ID, customer, phone',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<Map<String, dynamic>>(
            future: ordersFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError || snapshot.data == null) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final orders = (snapshot.data?['orders'] ?? []) as List;
              final filteredOrders = _filterOrders(orders);

              if (filteredOrders.isEmpty) {
                final hasQuery = searchQuery.trim().isNotEmpty;
                return Center(
                  child: AdminEmptyState(
                    icon: Icons.inbox_outlined,
                    title: hasQuery ? 'No Matches' : 'No Orders',
                    subtitle: hasQuery
                        ? 'Is query se koi order nahi mila.'
                        : 'Is status me abhi koi order nahi.',
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredOrders.length,
                itemBuilder: (context, index) {
                  final order = filteredOrders[index];
                  return AdminOrderCard(
                    order: order,
                    onStatusChange: _loadOrders,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
    if (widget.embedded) return content;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders Management'),
        centerTitle: true,
        elevation: 0,
      ),
      body: content,
    );
  }
}

class AdminOrderCard extends StatefulWidget {
  final Map<String, dynamic> order;
  final VoidCallback onStatusChange;

  const AdminOrderCard({
    super.key,
    required this.order,
    required this.onStatusChange,
  });

  @override
  State<AdminOrderCard> createState() => _AdminOrderCardState();
}

class _AdminOrderCardState extends State<AdminOrderCard> {
  late String currentStatus;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    currentStatus = widget.order['status'] ?? 'pending';
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => isUpdating = true);
    try {
      await ApiService.updateOrderStatus(widget.order['id'] as int, newStatus);
      setState(() => currentStatus = newStatus);
      widget.onStatusChange();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order status updated to $newStatus')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => isUpdating = false);
    }
  }

  Color _getStatusColor() {
    return switch (currentStatus) {
      'pending' => Colors.orange,
      'confirmed' => Colors.blue,
      'processing' => Colors.purple,
      'shipped' => Colors.indigo,
      'delivered' => Colors.green,
      'cancelled' => Colors.red,
      _ => Colors.grey,
    };
  }

  @override
  Widget build(BuildContext context) {
    final orderNumber = widget.order['order_number'] ?? 'N/A';
    final customerName = widget.order['customer_name'] ?? 'N/A';
    final customerPhone = widget.order['customer_phone'] ?? 'N/A';
    final amount = _asDouble(widget.order['total_amount']);
    final date = widget.order['created_at'] ?? 'N/A';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SelectableText(
                          'Order #$orderNumber',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Copy Order ID',
                          onPressed: () => _copyOrderNumber(orderNumber),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.copy_rounded, size: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    currentStatus.replaceAll('_', ' ').toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[300]),
            const SizedBox(height: 12),

            // Customer details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      customerPhone,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Rs. ${amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Status update dropdown
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: currentStatus,
                    items:
                        [
                              'pending',
                              'confirmed',
                              'processing',
                              'shipped',
                              'delivered',
                              'cancelled',
                            ]
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(
                                  status.replaceAll('_', ' ').toUpperCase(),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: isUpdating
                        ? null
                        : (newStatus) =>
                              _updateStatus(newStatus ?? currentStatus),
                  ),
                ),
                const SizedBox(width: 12),
                // SELL button
                SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: isUpdating
                        ? null
                        : () => _updateStatus('delivered'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: isUpdating
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : const Text(
                            'SELL',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),

            // Action buttons
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _sendWhatsApp(customerPhone),
                    icon: const Icon(Icons.chat),
                    label: const Text('WhatsApp'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _printOrder(),
                    icon: const Icon(Icons.print),
                    label: const Text('Print'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendWhatsApp(String phone) async {
    final name = _titleCase(widget.order['customer_name']);
    final placedAt = _formatDateTime(widget.order['created_at']);
    final address = _orderAddress();
    final orderNumber = _orderNumber.toUpperCase();
    final message = [
      'Hi${name.isNotEmpty ? ' $name' : ''},',
      'Your order #$orderNumber update:',
      'Status: ${_formatStatus(currentStatus)}',
      'Total: ${_formatMoney(widget.order['total_amount'])}',
      'Payment: ${_formatPayment(widget.order['payment_method'])}',
      if (placedAt.isNotEmpty) 'Placed: $placedAt',
      if (address.isNotEmpty) 'Delivery: $address',
      'Track: Use your Order ID on the Track Order page.',
      'Thank you for shopping with EarthSweets.com.',
    ].join('\n');
    await ApiService.openWhatsApp(message, phone: phone);
  }

  void _printOrder() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Print ready: ${widget.order['order_number']}')),
    );
  }

  String get _orderNumber => widget.order['order_number'] ?? 'N/A';

  Future<void> _copyOrderNumber(dynamic value) async {
    final orderNumber = value.toString().trim();
    if (orderNumber.isEmpty || orderNumber == 'N/A') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order ID not available yet.')),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: orderNumber));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Order ID copied.')));
  }

  String _formatStatus(String status) {
    final cleaned = status.replaceAll('_', ' ').trim();
    if (cleaned.isEmpty) return 'Pending';
    return cleaned
        .split(' ')
        .map(
          (word) =>
              word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1),
        )
        .join(' ');
  }

  String _formatPayment(dynamic value) {
    final method = (value ?? 'cod').toString().toLowerCase();
    return switch (method) {
      'cod' => 'Cash on Delivery',
      'jazzcash' => 'JazzCash',
      'easypaisa' => 'EasyPaisa',
      'bank_transfer' => 'Bank Transfer',
      _ => method.toUpperCase(),
    };
  }

  String _formatMoney(dynamic value) {
    final amount = _asDouble(value);
    return 'Rs.${amount.toStringAsFixed(2)}';
  }

  String _orderAddress() {
    final address = (widget.order['delivery_address'] ?? '').toString().trim();
    final city = (widget.order['customer_city'] ?? '').toString().trim();
    if (address.isEmpty && city.isEmpty) return '';
    if (address.isEmpty) return city;
    if (city.isEmpty) return address;
    return '$address, $city';
  }

  String _formatDateTime(dynamic value) {
    if (value == null) return '';
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return '';
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
    final minute = parsed.minute.toString().padLeft(2, '0');
    final suffix = parsed.hour >= 12 ? 'PM' : 'AM';
    return '${months[parsed.month - 1]} ${parsed.day}, ${parsed.year} $hour:$minute $suffix';
  }

  String _titleCase(dynamic value) {
    final name = value?.toString().trim() ?? '';
    if (name.isEmpty) return '';
    return name
        .split(RegExp(r'\s+'))
        .map(
          (word) => word.isEmpty
              ? ''
              : word[0].toUpperCase() + word.substring(1).toLowerCase(),
        )
        .join(' ');
  }

  double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
