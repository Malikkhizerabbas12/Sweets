part of '../../app/earth_sweets_app.dart';

class AdminPaymentMethodsPage extends StatefulWidget {
  const AdminPaymentMethodsPage({this.embedded = false, super.key});

  final bool embedded;

  @override
  State<AdminPaymentMethodsPage> createState() =>
      _AdminPaymentMethodsPageState();
}

class _AdminPaymentMethodsPageState extends State<AdminPaymentMethodsPage> {
  late Future<void> _loadFuture;
  List<Map<String, dynamic>> _methods = [];
  String _whatsapp = '923167348579';
  bool _saving = false;

  static const _fallbackMethods = [
    {
      'id': 'cod',
      'name': 'Cash on Delivery',
      'short_name': 'COD',
      'account_name': '',
      'account_number': '',
      'instructions': 'Parcel receive karte waqt cash pay karein.',
      'enabled': true,
    },
    {
      'id': 'jazzcash',
      'name': 'JazzCash',
      'short_name': 'JazzCash',
      'account_name': 'KHIZER ABBAS',
      'account_number': '03167348579',
      'instructions':
          'JazzCash par payment bhej kar WhatsApp par screenshot send karein.',
      'enabled': true,
    },
    {
      'id': 'easypaisa',
      'name': 'EasyPaisa',
      'short_name': 'EasyPaisa',
      'account_name': 'KHIZER ABBAS',
      'account_number': '03167348579',
      'instructions':
          'EasyPaisa par payment bhej kar WhatsApp par screenshot send karein.',
      'enabled': true,
    },
    {
      'id': 'bank_transfer',
      'name': 'Bank Transfer',
      'short_name': 'Bank',
      'account_name': 'KHIZER ABBAS',
      'account_number': '03167348579',
      'instructions': 'Bank transfer ke baad WhatsApp par receipt send karein.',
      'enabled': true,
    },
    {
      'id': 'stripe',
      'name': 'Card Payment',
      'short_name': 'Card',
      'account_name': '',
      'account_number': '',
      'instructions': 'Pay securely by debit or credit card through Stripe.',
      'enabled': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadSettings();
  }

  Future<void> _loadSettings() async {
    final map = await ApiService.getAdminSettings();
    final raw = map['payment_methods_config'];
    Map<String, dynamic> config = {};
    try {
      if (raw is String && raw.trim().isNotEmpty) {
        config = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } else if (raw is Map) {
        config = Map<String, dynamic>.from(raw);
      }
    } catch (_) {
      config = {};
    }

    final list = config['methods'] is List
        ? List<dynamic>.from(config['methods'] as List)
        : _fallbackMethods;
    setState(() {
      _whatsapp = (config['whatsapp'] ?? map['whatsapp'] ?? _whatsapp)
          .toString();
      _methods = list
          .map(
            (item) => _normaliseMethod(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    });
  }

  Map<String, dynamic> _normaliseMethod(Map<String, dynamic> method) {
    final name = method['name']?.toString().trim() ?? '';
    final shortName = method['short_name']?.toString().trim().isNotEmpty == true
        ? method['short_name'].toString().trim()
        : name;
    return {
      'id': _methodId(method['id']?.toString() ?? shortName),
      'name': name.isEmpty ? 'Payment Account' : name,
      'short_name': shortName.isEmpty ? 'Account' : shortName,
      'account_name': method['account_name']?.toString() ?? '',
      'account_number': method['account_number']?.toString() ?? '',
      'instructions': method['instructions']?.toString() ?? '',
      'enabled': method['enabled'] != false,
    };
  }

  String _methodId(String value) {
    final id = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return id.isEmpty ? 'payment_${DateTime.now().millisecondsSinceEpoch}' : id;
  }

  Future<void> _openMethodEditor({
    Map<String, dynamic>? method,
    int? index,
  }) async {
    final isNew = method == null;
    final nameController = TextEditingController(text: method?['name'] ?? '');
    final shortController = TextEditingController(
      text: method?['short_name'] ?? '',
    );
    final accountNameController = TextEditingController(
      text: method?['account_name'] ?? '',
    );
    final accountNumberController = TextEditingController(
      text: method?['account_number'] ?? '',
    );
    final instructionsController = TextEditingController(
      text: method?['instructions'] ?? '',
    );
    var enabled = method?['enabled'] != false;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isNew ? 'Add Payment Account' : 'Edit Payment Account'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Payment Name',
                      hintText: 'JazzCash, EasyPaisa, Bank Account',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: shortController,
                    decoration: const InputDecoration(
                      labelText: 'Short Label',
                      hintText: 'JazzCash',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: accountNameController,
                    decoration: const InputDecoration(
                      labelText: 'Account Holder Name',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: accountNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Account / Wallet Number',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: instructionsController,
                    decoration: const InputDecoration(
                      labelText: 'Instructions',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: enabled,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show to buyer'),
                    onChanged: (value) => setDialogState(() => enabled = value),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                final methodName = nameController.text.trim();
                if (methodName.isEmpty) return;
                final entry = {
                  'id': _methodId(method?['id']?.toString() ?? methodName),
                  'name': methodName,
                  'short_name': shortController.text.trim().isEmpty
                      ? methodName
                      : shortController.text.trim(),
                  'account_name': accountNameController.text.trim(),
                  'account_number': accountNumberController.text.trim(),
                  'instructions': instructionsController.text.trim(),
                  'enabled': enabled,
                };
                Navigator.of(context).pop(entry);
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (result == null) return;
    setState(() {
      if (isNew) {
        _methods.add(result);
      } else if (index != null) {
        _methods[index] = result;
      }
    });
  }

  Future<void> _removeMethod(int index) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete payment account?'),
        content: Text(
          '${_methods[index]['name']} remove karna hai? Save Changes ke baad ye buyer side se hat jayega.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() => _methods.removeAt(index));
    }
  }

  Future<void> _saveAll() async {
    setState(() => _saving = true);
    try {
      final config = {'whatsapp': _whatsapp, 'methods': _methods};
      await ApiService.updateAdminSettings({
        'payment_methods_config': jsonEncode(config),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Payment accounts saved')));
      _loadFuture = _loadSettings();
      await _loadFuture;
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save failed: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = FutureBuilder<void>(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            _methods.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('Payment accounts load failed: ${snapshot.error}'),
          );
        }

        return Column(
          children: [
            if (!widget.embedded)
              AdminSectionHeader(
                title: 'Payment Edit',
                subtitle: 'Payment accounts add, edit aur delete karein',
                actions: _headerActions(),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: AdminPanel(
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Payment Edit',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Add, edit ya delete payment accounts',
                              style: TextStyle(color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      Wrap(spacing: 8, children: _headerActions()),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AdminPanel(
                    child: Row(
                      children: [
                        const RoundIcon(icon: Icons.chat_outlined),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            initialValue: _whatsapp,
                            decoration: const InputDecoration(
                              labelText: 'WhatsApp Number',
                              hintText: '923167348579',
                            ),
                            onChanged: (value) => _whatsapp = value.trim(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_methods.isEmpty)
                    const AdminEmptyState(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'No Payment Accounts',
                      subtitle: 'Add Account button se account add karein.',
                    )
                  else
                    ...List.generate(
                      _methods.length,
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PaymentAccountCard(
                          method: _methods[index],
                          onEdit: () => _openMethodEditor(
                            method: _methods[index],
                            index: index,
                          ),
                          onDelete: () => _removeMethod(index),
                          onToggle: (value) => setState(
                            () => _methods[index]['enabled'] = value,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );

    if (widget.embedded) return content;
    return Scaffold(body: content);
  }

  List<Widget> _headerActions() {
    return [
      OutlinedButton.icon(
        onPressed: () => _openMethodEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Account'),
      ),
      ElevatedButton.icon(
        onPressed: _saving ? null : _saveAll,
        icon: _saving
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save_outlined),
        label: Text(_saving ? 'Saving...' : 'Save Changes'),
      ),
    ];
  }
}

class _PaymentAccountCard extends StatelessWidget {
  const _PaymentAccountCard({
    required this.method,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  final Map<String, dynamic> method;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final enabled = method['enabled'] != false;
    final accountName = method['account_name']?.toString() ?? '';
    final accountNumber = method['account_number']?.toString() ?? '';
    final instructions = method['instructions']?.toString() ?? '';

    return AdminPanel(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 680;
          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  RoundIcon(
                    icon: _iconFor(method['id']?.toString() ?? ''),
                    size: 42,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          method['name']?.toString() ?? 'Payment Account',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          method['short_name']?.toString() ?? '',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  BadgeLabel(label: enabled ? 'Active' : 'Hidden', pale: true),
                ],
              ),
              const SizedBox(height: 14),
              ResponsiveWrap(
                minItemWidth: 180,
                spacing: 12,
                runSpacing: 12,
                children: [
                  _SmallInfo(label: 'Account Name', value: accountName),
                  _SmallInfo(label: 'Account Number', value: accountNumber),
                  _SmallInfo(label: 'Instructions', value: instructions),
                ],
              ),
            ],
          );

          final actions = Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Switch(value: enabled, onChanged: onToggle),
              OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          );

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [details, const SizedBox(height: 12), actions],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: details),
              const SizedBox(width: 16),
              actions,
            ],
          );
        },
      ),
    );
  }

  IconData _iconFor(String id) {
    return switch (id) {
      'cod' => Icons.payments_outlined,
      'jazzcash' => Icons.account_balance_wallet_outlined,
      'easypaisa' => Icons.phone_android_outlined,
      'bank_transfer' => Icons.account_balance_outlined,
      _ => Icons.credit_card_outlined,
    };
  }
}

class _SmallInfo extends StatelessWidget {
  const _SmallInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value.isEmpty ? '-' : value,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
