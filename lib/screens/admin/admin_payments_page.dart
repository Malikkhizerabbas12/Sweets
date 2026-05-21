part of '../../app/earth_sweets_app.dart';

class AdminPaymentsPage extends StatefulWidget {
  const AdminPaymentsPage({this.embedded = false, super.key});

  final bool embedded;

  @override
  State<AdminPaymentsPage> createState() => _AdminPaymentsPageState();
}

class _AdminPaymentsPageState extends State<AdminPaymentsPage> {
  String selectedStatus = 'all';
  String searchQuery = '';
  late Future<Map<String, dynamic>> paymentsFuture;
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    _loadPayments();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _loadPayments() {
    paymentsFuture = selectedStatus == 'all'
        ? ApiService.getAdminPayments()
        : ApiService.getAdminPayments(status: selectedStatus);
    setState(() {});
  }

  List<Map<String, dynamic>> _filterPayments(List records) {
    final query = searchQuery.trim().toLowerCase();
    final mapped = records
        .map((record) => Map<String, dynamic>.from(record as Map))
        .toList();
    if (query.isEmpty) return mapped;

    return mapped.where((record) {
      final orderNumber = (record['order_number'] ?? '')
          .toString()
          .toLowerCase();
      final customerName = (record['customer_name'] ?? '')
          .toString()
          .toLowerCase();
      final customerPhone = (record['customer_phone'] ?? '')
          .toString()
          .toLowerCase();
      final paymentMethod = (record['payment_method'] ?? '')
          .toString()
          .toLowerCase();
      return orderNumber.contains(query) ||
          customerName.contains(query) ||
          customerPhone.contains(query) ||
          paymentMethod.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final recordsTab = Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Wrap(
              spacing: 8,
              children: ['all', 'unpaid', 'paid', 'refunded']
                  .map(
                    (status) => FilterChip(
                      label: Text(status.toUpperCase()),
                      selected: selectedStatus == status,
                      onSelected: (_) {
                        setState(() => selectedStatus = status);
                        _loadPayments();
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
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: const InputDecoration(
              hintText: 'Search by order ID, customer, phone, method',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<Map<String, dynamic>>(
            future: paymentsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || snapshot.data == null) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final records = (snapshot.data?['payments'] ?? []) as List;
              final filtered = _filterPayments(records);

              if (filtered.isEmpty) {
                final hasQuery = searchQuery.trim().isNotEmpty;
                return Center(
                  child: AdminEmptyState(
                    icon: Icons.payments_outlined,
                    title: hasQuery ? 'No Matches' : 'No Payments',
                    subtitle: hasQuery
                        ? 'Is query se koi payment record nahi mila.'
                        : 'Abhi tak koi payment record available nahi hai.',
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final payment = filtered[index];
                  return _AdminPaymentCard(
                    payment: payment,
                    onChanged: _loadPayments,
                  );
                },
              );
            },
          ),
        ),
      ],
    );

    final content = DefaultTabController(
      length: 2,
      child: Column(
        children: [
          if (widget.embedded)
            const AdminSectionHeader(
              title: 'Payments',
              subtitle:
                  'Payment records aur payment account edit dono yahan manage karein',
            ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.muted,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(
                  icon: Icon(Icons.receipt_long_outlined),
                  text: 'Payment Records',
                ),
                Tab(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  text: 'Payment Edit',
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                recordsTab,
                const AdminPaymentMethodsPage(embedded: true),
              ],
            ),
          ),
        ],
      ),
    );

    if (widget.embedded) return content;

    return Scaffold(
      appBar: AppBar(title: const Text('Payments Management')),
      body: content,
    );
  }
}

class _AdminPaymentCard extends StatefulWidget {
  const _AdminPaymentCard({required this.payment, required this.onChanged});

  final Map<String, dynamic> payment;
  final VoidCallback onChanged;

  @override
  State<_AdminPaymentCard> createState() => _AdminPaymentCardState();
}

class _AdminPaymentCardState extends State<_AdminPaymentCard> {
  late String paymentStatus;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    paymentStatus = (widget.payment['payment_status'] ?? 'unpaid').toString();
  }

  Color _statusColor(String status) {
    return switch (status) {
      'paid' => Colors.green,
      'refunded' => Colors.deepOrange,
      _ => Colors.orange,
    };
  }

  String _formatMethod(String method) {
    final cleaned = method.toLowerCase();
    return switch (cleaned) {
      'cod' => 'Cash on Delivery',
      'easypaisa' => 'EasyPaisa',
      'jazzcash' => 'JazzCash',
      'bank_transfer' => 'Bank Transfer',
      _ => cleaned.toUpperCase(),
    };
  }

  Future<void> _updatePaymentStatus(String status) async {
    setState(() => isUpdating = true);
    try {
      await ApiService.updatePaymentStatus(widget.payment['id'] as int, status);
      if (!mounted) return;
      setState(() => paymentStatus = status);
      widget.onChanged();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment status updated to ${status.toUpperCase()}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status update failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final proofUrl = (widget.payment['payment_proof_url'] ?? '').toString();
    final hasProof = proofUrl.isNotEmpty;
    final amount = _asDouble(widget.payment['total_amount']);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${widget.payment['order_number'] ?? 'N/A'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.payment['customer_name'] ?? 'N/A'} - ${widget.payment['customer_phone'] ?? ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Method: ${_formatMethod((widget.payment['payment_method'] ?? '').toString())}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Rs. ${amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor(
                          paymentStatus,
                        ).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        paymentStatus.toUpperCase(),
                        style: TextStyle(
                          color: _statusColor(paymentStatus),
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[300]),
            const SizedBox(height: 12),
            if (hasProof)
              GestureDetector(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => Dialog(
                    child: InteractiveViewer(
                      child: Image.network(
                        proofUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox(
                          height: 220,
                          child: Center(child: Text('Image load failed')),
                        ),
                      ),
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      proofUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.secondary,
                        child: const Center(
                          child: Text('Screenshot load failed'),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Center(child: Text('No screenshot uploaded yet')),
              ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: paymentStatus,
              items: const [
                DropdownMenuItem(value: 'unpaid', child: Text('UNPAID')),
                DropdownMenuItem(value: 'paid', child: Text('PAID')),
                DropdownMenuItem(value: 'refunded', child: Text('REFUNDED')),
              ],
              onChanged: isUpdating
                  ? null
                  : (value) {
                      if (value == null || value == paymentStatus) return;
                      _updatePaymentStatus(value);
                    },
              decoration: const InputDecoration(labelText: 'Payment Status'),
            ),
          ],
        ),
      ),
    );
  }

  double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
