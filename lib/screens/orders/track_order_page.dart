part of '../../app/earth_sweets_app.dart';

class TrackOrderPage extends StatefulWidget {
  const TrackOrderPage({super.key});

  @override
  State<TrackOrderPage> createState() => _TrackOrderPageState();
}

class _TrackOrderPageState extends State<TrackOrderPage> {
  final TextEditingController controller = TextEditingController();
  bool isLoading = false;
  bool hasSearched = false;
  String? errorText;
  Map<String, dynamic>? order;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _trackOrder() async {
    final orderNumber = _cleanOrderNumber(controller.text);
    if (orderNumber.isEmpty) {
      setState(() {
        hasSearched = true;
        errorText = 'Please enter an Order ID.';
        order = null;
      });
      return;
    }

    if (controller.text.trim() != orderNumber) {
      controller.text = orderNumber;
      controller.selection = TextSelection.collapsed(
        offset: orderNumber.length,
      );
    }

    setState(() {
      isLoading = true;
      hasSearched = true;
      errorText = null;
    });

    try {
      final response = await ApiService.trackOrder(orderNumber.toUpperCase());
      final data = Map<String, dynamic>.from(response['order'] as Map);
      setState(() {
        order = data;
        errorText = null;
      });
    } catch (e) {
      final rawError = e.toString();
      final friendlyError = rawError.contains('Route /api/orders/')
          ? 'Order not found. Please check the Order ID.'
          : rawError;
      setState(() {
        order = null;
        errorText = friendlyError;
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  String _cleanOrderNumber(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    var cleaned = trimmed.replaceAll(
      RegExp(r'order', caseSensitive: false),
      '',
    );
    cleaned = cleaned.replaceAll('#', '');
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), '');
    cleaned = cleaned.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '');
    return cleaned;
  }

  void _clearError() {
    if (errorText != null) {
      setState(() => errorText = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AppHeader(),
            TrackHero(
              controller: controller,
              onTrack: _trackOrder,
              onChanged: _clearError,
              isLoading: isLoading,
              errorText: errorText,
            ),
            SectionPad(
              top: 30,
              child: order == null
                  ? _TrackOrderEmpty(
                      hasSearched: hasSearched,
                      errorText: errorText,
                    )
                  : Column(
                      children: [
                        OrderSummaryCard(order: order!),
                        const SizedBox(height: 22),
                        TrackTimeline(
                          steps: _buildSteps(order!),
                          currentStatus: order!['status']?.toString() ?? '',
                        ),
                        const SizedBox(height: 22),
                        TrackDetailGrid(order: order!),
                        const SizedBox(height: 22),
                        _TrackingHistoryTable(rows: _buildHistory(order!)),
                        const SizedBox(height: 28),
                        const TrackHelpBand(),
                      ],
                    ),
            ),
            const AppFooter(topMargin: 36),
          ],
        ),
      ),
    );
  }

  List<TrackStep> _buildSteps(Map<String, dynamic> order) {
    final placedAt = _parseDateTime(order['created_at']);
    final confirmedAt = _parseDateTime(order['confirmed_at']);
    final processingAt = _parseDateTime(order['processing_at']);
    final shippedAt = _parseDateTime(order['shipped_at']);
    final deliveredAt = _parseDateTime(order['delivered_at']);

    return [
      TrackStep(
        Icons.fact_check_outlined,
        'Order Placed',
        _formatDate(placedAt),
        _formatTime(placedAt),
      ),
      TrackStep(
        Icons.inventory_2_outlined,
        'Confirmed',
        _formatDate(confirmedAt),
        _formatTime(confirmedAt),
      ),
      TrackStep(
        Icons.autorenew_outlined,
        'Processing',
        _formatDate(processingAt),
        _formatTime(processingAt),
      ),
      TrackStep(
        Icons.local_shipping_outlined,
        'Shipped',
        _formatDate(shippedAt),
        _formatTime(shippedAt),
      ),
      TrackStep(
        Icons.check_circle_outline_rounded,
        'Delivered',
        _formatDate(deliveredAt),
        _formatTime(deliveredAt),
      ),
    ];
  }

  List<_TrackingRow> _buildHistory(Map<String, dynamic> order) {
    final location = (order['customer_city'] ?? '').toString().trim();
    final safeLocation = location.isEmpty ? 'N/A' : location;
    final createdAt = _parseDateTime(order['created_at']);
    final confirmedAt = _parseDateTime(order['confirmed_at']);
    final processingAt = _parseDateTime(order['processing_at']);
    final shippedAt = _parseDateTime(order['shipped_at']);
    final deliveredAt = _parseDateTime(order['delivered_at']);
    final cancelledAt = _parseDateTime(order['cancelled_at']);
    final status = (order['status'] ?? 'pending').toString().toLowerCase();

    int statusIndex(String value) {
      switch (value.toLowerCase()) {
        case 'confirmed':
          return 1;
        case 'processing':
          return 2;
        case 'shipped':
          return 3;
        case 'delivered':
          return 4;
        case 'cancelled':
        case 'pending':
        default:
          return 0;
      }
    }

    String dateText(DateTime? value) {
      final formatted = _formatDateTime(value);
      return formatted.isEmpty ? '--' : formatted;
    }

    final steps = [
      {
        'label': 'Order Placed',
        'time': createdAt,
        'desc': 'We received your order.',
      },
      {
        'label': 'Confirmed',
        'time': confirmedAt,
        'desc': 'Your order has been confirmed.',
      },
      {
        'label': 'Processing',
        'time': processingAt,
        'desc': 'Your order is being prepared.',
      },
      {
        'label': 'Shipped',
        'time': shippedAt,
        'desc': 'Your order has been shipped.',
      },
      {
        'label': 'Delivered',
        'time': deliveredAt,
        'desc': 'Your order has been delivered.',
      },
    ];

    final rows = <_TrackingRow>[];

    void addRow(String label, DateTime? time, String description) {
      rows.add(
        _TrackingRow(
          dateTime: dateText(time),
          status: label,
          location: safeLocation,
          description: description,
          sortTime: time,
        ),
      );
    }

    if (status == 'cancelled') {
      addRow(
        'Cancelled',
        cancelledAt ?? createdAt,
        'Your order was cancelled.',
      );
      addRow('Order Placed', createdAt, 'We received your order.');
      return rows;
    }

    final currentIndex = statusIndex(status).clamp(0, steps.length - 1);
    for (var i = currentIndex; i >= 0; i--) {
      final step = steps[i];
      addRow(
        step['label'] as String,
        step['time'] as DateTime?,
        step['desc'] as String,
      );
    }

    return rows;
  }
}

class TrackHero extends StatelessWidget {
  const TrackHero({
    required this.controller,
    required this.onTrack,
    required this.onChanged,
    required this.isLoading,
    this.errorText,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onTrack;
  final VoidCallback onChanged;
  final bool isLoading;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final showError = errorText != null && errorText!.trim().isNotEmpty;
    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0.2,
            child: Image.asset(Assets.caneDecor, fit: BoxFit.cover),
          ),
        ),
        Container(
          color: AppColors.secondary.withValues(alpha: 0.85),
          child: SectionPad(
            top: 36,
            bottom: 36,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 780;
                final title = const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Track Your Order',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Stay updated with your order status in real-time',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                );
                final form = Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        textInputAction: TextInputAction.search,
                        onChanged: (_) => onChanged(),
                        onSubmitted: (_) => onTrack(),
                        decoration: InputDecoration(
                          hintText: 'Enter Order ID or AWB Number',
                          prefixIcon: const Icon(Icons.search_rounded),
                          errorText: showError ? errorText : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: isLoading ? null : onTrack,
                      child: isLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text('Track Order'),
                    ),
                  ],
                );
                if (isWide) {
                  return Row(
                    children: [
                      Expanded(child: title),
                      const SizedBox(width: 28),
                      Expanded(child: form),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 22), form],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _TrackOrderEmpty extends StatelessWidget {
  const _TrackOrderEmpty({required this.hasSearched, this.errorText});

  final bool hasSearched;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final error = errorText?.trim() ?? '';
    final title = hasSearched ? 'Order not found' : 'Track your order';
    final subtitle = hasSearched
        ? (error.isEmpty ? 'Please check the Order ID and try again.' : error)
        : 'Enter your Order ID above to see the latest status.';

    return PanelBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RoundIcon(icon: Icons.local_shipping_outlined),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(subtitle, style: const TextStyle(color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({required this.order, super.key});

  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    final orderNumber = (order['order_number'] ?? 'N/A').toString();
    final status = _statusLabel((order['status'] ?? 'pending').toString());
    final createdAt = _parseDateTime(order['created_at']);
    final placedLine = createdAt == null
        ? 'Placed on: --'
        : 'Placed on: ${_formatDate(createdAt)} at ${_formatTime(createdAt)}';
    final payment = _paymentLabel(order['payment_method']);

    final customerLines = _compactLines([
      order['customer_name']?.toString(),
      order['customer_phone']?.toString(),
      order['customer_city']?.toString(),
    ]);
    final addressLines = _compactLines([
      order['customer_name']?.toString(),
      order['delivery_address']?.toString(),
      order['customer_city']?.toString(),
    ]);
    final infoLines = _compactLines([
      'Status: $status',
      'Payment: $payment',
      if ((order['notes'] ?? '').toString().trim().isNotEmpty)
        'Notes: ${order['notes']}',
    ]);

    return PanelBox(
      child: ResponsiveWrap(
        minItemWidth: 235,
        spacing: 22,
        runSpacing: 24,
        children: [
          SummaryBlock(
            title: 'Order ID',
            lines: ['#$orderNumber', status, placedLine, 'Payment: $payment'],
            highlightFirst: true,
            badgeText: status,
          ),
          SummaryBlock(
            title: 'Customer Details',
            icon: Icons.person_outline_rounded,
            lines: customerLines,
          ),
          SummaryBlock(
            title: 'Shipping Address',
            icon: Icons.location_on_outlined,
            lines: addressLines,
          ),
          SummaryBlock(
            title: 'Order Details',
            icon: Icons.local_shipping_outlined,
            lines: infoLines,
          ),
        ],
      ),
    );
  }
}

class TrackTimeline extends StatelessWidget {
  const TrackTimeline({
    required this.steps,
    required this.currentStatus,
    super.key,
  });

  final List<TrackStep> steps;
  final String currentStatus;

  int _statusIndex(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 1;
      case 'processing':
        return 2;
      case 'shipped':
        return 3;
      case 'delivered':
        return 4;
      case 'cancelled':
      case 'pending':
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final trackWidth = math.max(760.0, MediaQuery.sizeOf(context).width - 80);
    final totalSegments = math.max(1, steps.length - 1);
    final activeIndex = _statusIndex(currentStatus);
    final clampedIndex = activeIndex.clamp(0, steps.length - 1);
    final activeSegments = math.min(clampedIndex, totalSegments);
    final lineWidth = trackWidth - 140;
    final activeLineWidth = lineWidth * (activeSegments / totalSegments);

    return PanelBox(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: trackWidth,
          child: Stack(
            children: [
              Positioned(
                left: 70,
                right: 70,
                top: 24,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              Positioned(
                left: 70,
                top: 24,
                child: Container(
                  height: 4,
                  width: activeLineWidth,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: steps.asMap().entries.map((entry) {
                  final index = entry.key;
                  final step = entry.value;
                  final isActive = index <= clampedIndex;
                  final titleColor = isActive
                      ? AppColors.text
                      : AppColors.muted;
                  final metaColor = isActive
                      ? AppColors.muted
                      : AppColors.border;
                  return SizedBox(
                    width: 138,
                    child: Column(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.primary
                                : AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isActive
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            step.icon,
                            color: isActive ? Colors.white : AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          step.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          step.date,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: metaColor, fontSize: 10),
                        ),
                        Text(
                          step.time,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: metaColor, fontSize: 10),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrackDetailGrid extends StatelessWidget {
  const TrackDetailGrid({required this.order, super.key});

  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final children = [
          OrderItemsPanel(order: order),
          ShipmentInfoPanel(order: order),
        ];
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: children[0]),
              const SizedBox(width: 22),
              Expanded(child: children[1]),
            ],
          );
        }
        return Column(
          children: [children[0], const SizedBox(height: 22), children[1]],
        );
      },
    );
  }
}

class OrderItemsPanel extends StatelessWidget {
  const OrderItemsPanel({required this.order, super.key});

  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    final rawItems = order['items'];
    final items = rawItems is List
        ? rawItems
              .map((item) => Map<String, dynamic>.from(item as Map))
              .toList()
        : <Map<String, dynamic>>[];

    final subtotal = _asDouble(order['subtotal']);
    final deliveryFee = _asDouble(order['delivery_fee']);
    final total = _asDouble(order['total_amount']);
    final itemsTotal = items.fold<double>(
      0,
      (sum, item) => sum + _asDouble(item['total_price'] ?? item['total']),
    );
    final safeSubtotal = subtotal > 0 ? subtotal : itemsTotal;
    final safeTotal = total > 0 ? total : safeSubtotal + deliveryFee;

    return PanelBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Items (${items.length})',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const Text(
              'No items found for this order.',
              style: TextStyle(color: AppColors.muted),
            )
          else
            ...items.map((item) {
              final name = (item['product_name'] ?? item['name'] ?? 'Item')
                  .toString();
              final unit = (item['product_unit'] ?? '').toString().trim();
              final quantity = item['quantity'] ?? item['qty'] ?? 1;
              final unitPrice = _asDouble(item['unit_price'] ?? item['price']);
              final lineTotal = _asDouble(item['total_price'] ?? item['total']);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (unit.isNotEmpty)
                            Text(
                              unit,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 10,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      _money(unitPrice),
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 14),
                    Text('$quantity', style: const TextStyle(fontSize: 12)),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 80,
                      child: Text(
                        _money(lineTotal),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          const Divider(color: AppColors.border),
          PriceLine(label: 'Subtotal', value: _money(safeSubtotal)),
          PriceLine(label: 'Shipping Charge', value: _money(deliveryFee)),
          const Divider(color: AppColors.border),
          PriceLine(
            label: 'Total Amount',
            value: _money(safeTotal),
            strong: true,
          ),
        ],
      ),
    );
  }
}

class ShipmentInfoPanel extends StatelessWidget {
  const ShipmentInfoPanel({required this.order, super.key});

  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    final status = _statusLabel((order['status'] ?? 'pending').toString());
    final payment = _paymentLabel(order['payment_method']);
    final city = (order['customer_city'] ?? 'N/A').toString();
    final address = (order['delivery_address'] ?? 'N/A').toString();
    final placedAt = _formatDateTime(_parseDateTime(order['created_at']));
    final deliveredAt = _formatDateTime(_parseDateTime(order['delivered_at']));

    return PanelBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shipment Information',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
          ),
          const SizedBox(height: 16),
          InfoRow(label: 'Payment Method', value: payment),
          InfoRow(label: 'Delivery City', value: city),
          InfoRow(label: 'Delivery Address', value: address),
          if (placedAt.isNotEmpty) InfoRow(label: 'Placed At', value: placedAt),
          if (deliveredAt.isNotEmpty)
            InfoRow(label: 'Delivered At', value: deliveredAt),
          InfoRow(label: 'Current Status', value: status, badge: true),
        ],
      ),
    );
  }
}

class _TrackingHistoryTable extends StatelessWidget {
  const _TrackingHistoryTable({required this.rows});

  final List<_TrackingRow> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const PanelBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tracking History',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
            ),
            SizedBox(height: 10),
            Text(
              'No tracking history available yet.',
              style: TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      );
    }

    return PanelBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tracking History',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingTextStyle: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
              dataTextStyle: const TextStyle(
                color: AppColors.text,
                fontSize: 12,
              ),
              columns: const [
                DataColumn(label: Text('Date & Time')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Location')),
                DataColumn(label: Text('Description')),
              ],
              rows: rows
                  .map(
                    (row) => DataRow(
                      cells: [
                        DataCell(Text(row.dateTime)),
                        DataCell(BadgeLabel(label: row.status, pale: true)),
                        DataCell(Text(row.location)),
                        DataCell(Text(row.description)),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class TrackHelpBand extends StatelessWidget {
  const TrackHelpBand({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      Feature(Icons.grass_outlined, '100% Natural', 'No Chemicals'),
      Feature(Icons.eco_outlined, 'Traditional Process', 'Hygienically Made'),
      Feature(Icons.science_outlined, 'Rich in Nutrients', 'Good for Health'),
      Feature(Icons.verified_user_outlined, 'Trusted Quality', 'Pure & Safe'),
      Feature(Icons.headphones_outlined, 'Need Help?', 'Call: +91 98765 43210'),
    ];
    return ResponsiveWrap(
      minItemWidth: 170,
      spacing: 14,
      runSpacing: 16,
      children: items
          .map(
            (feature) => Row(
              children: [
                RoundIcon(icon: feature.icon, size: 40),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feature.title,
                        style: const TextStyle(
                          color: AppColors.primary,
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
    );
  }
}

class _TrackingRow {
  const _TrackingRow({
    required this.dateTime,
    required this.status,
    required this.location,
    required this.description,
    this.sortTime,
  });

  final String dateTime;
  final String status;
  final String location;
  final String description;
  final DateTime? sortTime;
}

DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

String _formatDate(DateTime? date) {
  if (date == null) return '--';
  const months = [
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
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String _formatTime(DateTime? date) {
  if (date == null) return '--';
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}

String _formatDateTime(DateTime? date) {
  if (date == null) return '';
  return '${_formatDate(date)} ${_formatTime(date)}';
}

String _statusLabel(String status) {
  final cleaned = status.replaceAll('_', ' ').trim();
  if (cleaned.isEmpty) return '';
  return cleaned
      .split(' ')
      .map(
        (word) => word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1),
      )
      .join(' ');
}

String _paymentLabel(dynamic value) {
  final method = (value ?? 'cod').toString().toLowerCase();
  return switch (method) {
    'cod' => 'Cash on Delivery',
    'jazzcash' => 'JazzCash',
    'easypaisa' => 'EasyPaisa',
    'bank_transfer' => 'Bank Transfer',
    _ => method.toUpperCase(),
  };
}

String _money(dynamic value, {int decimals = 2}) {
  final amount = _asDouble(value);
  return 'Rs.${amount.toStringAsFixed(decimals)}';
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

List<String> _compactLines(List<String?> lines) {
  final filtered = lines
      .map((line) => line?.trim())
      .whereType<String>()
      .where((line) => line.isNotEmpty)
      .toList();
  return filtered.isEmpty ? ['Not available'] : filtered;
}
