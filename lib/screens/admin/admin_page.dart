part of '../../app/earth_sweets_app.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  String currentPage = 'Dashboard';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final showSidebar = constraints.maxWidth >= 1080;
          return Row(
            children: [
              if (showSidebar)
                AdminSidebar(
                  currentPage: currentPage,
                  onPageChange: (page) => setState(() => currentPage = page),
                ),
              Expanded(
                child: Column(
                  children: [
                    if (!showSidebar)
                      AdminMobileNav(
                        currentPage: currentPage,
                        onPageChange: (page) =>
                            setState(() => currentPage = page),
                      ),
                    Expanded(child: _buildPageContent()),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPageContent() {
    return switch (currentPage) {
      'Dashboard' => const AdminDashboardContent(),
      'Products' => const AdminProductsPage(),
      'Orders' => const AdminOrdersPage(embedded: true),
      'Payments' => const AdminPaymentsPage(embedded: true),
      'Payment Methods' => const AdminPaymentsPage(embedded: true),
      'Categories' => const AdminCategoriesContent(),
      'Customers' => const AdminCustomersContent(),
      'Messages' => const AdminMessagesContent(),
      'Settings' => const AdminSettingsContent(),
      _ => AdminSimpleContent(title: currentPage),
    };
  }
}

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    required this.currentPage,
    required this.onPageChange,
    super.key,
  });

  final String currentPage;
  final ValueChanged<String> onPageChange;

  static const items = [
    (Icons.dashboard_outlined, 'Dashboard'),
    (Icons.inventory_2_outlined, 'Products'),
    (Icons.sell_outlined, 'Categories'),
    (Icons.shopping_bag_outlined, 'Orders'),
    (Icons.payments_outlined, 'Payments'),
    (Icons.people_alt_outlined, 'Customers'),
    (Icons.mark_email_unread_outlined, 'Messages'),
    (Icons.star_border_rounded, 'Reviews'),
    (Icons.local_offer_outlined, 'Coupons'),
    (Icons.image_outlined, 'Banners'),
    (Icons.bar_chart_rounded, 'Reports'),
    (Icons.settings_outlined, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 268,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: GestureDetector(
                onTap: () => Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/', (route) => false),
                child: const BrandMark(admin: true),
              ),
            ),
            const Divider(color: AppColors.border, height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  ...items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _AdminNavTile(
                        icon: item.$1,
                        label: item.$2,
                        selected: currentPage == item.$2,
                        onTap: () => onPageChange(item.$2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _AdminNavTile(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    selected: false,
                    onTap: () {
                      AuthSession.signOut();
                      Navigator.of(
                        context,
                      ).pushNamedAndRemoveUntil('/login', (route) => false);
                    },
                  ),
                ],
              ),
            ),
            const AdminAccountCard(),
          ],
        ),
      ),
    );
  }
}

class AdminMobileNav extends StatelessWidget {
  const AdminMobileNav({
    required this.currentPage,
    required this.onPageChange,
    super.key,
  });

  final String currentPage;
  final ValueChanged<String> onPageChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(
        14,
        MediaQuery.paddingOf(context).top + 10,
        14,
        10,
      ),
      child: Row(
        children: [
          const Expanded(child: BrandMark(admin: true)),
          PopupMenuButton<String>(
            initialValue: currentPage,
            onSelected: onPageChange,
            itemBuilder: (_) => AdminSidebar.items
                .map(
                  (item) => PopupMenuItem(
                    value: item.$2,
                    child: Row(
                      children: [
                        Icon(item.$1, size: 18),
                        const SizedBox(width: 8),
                        Text(item.$2),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _AdminNavTile extends StatelessWidget {
  const _AdminNavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        selected: selected,
        selectedColor: Colors.white,
        iconColor: selected ? Colors.white : AppColors.text,
        textColor: selected ? Colors.white : AppColors.text,
        leading: Icon(icon),
        title: Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: onTap,
      ),
    );
  }
}

class AdminAccountCard extends StatelessWidget {
  const AdminAccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFDDEACD),
            child: Text(
              'A',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AuthSession.name ?? 'Admin',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const Text(
                  '03167348579',
                  style: TextStyle(color: AppColors.muted, fontSize: 10),
                ),
                const Text(
                  'Online',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminDashboardContent extends StatelessWidget {
  const AdminDashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AdminDashboardData>(
      future: ApiService.fetchAdminDashboard(),
      builder: (context, snapshot) {
        final dashboard = snapshot.data ?? AdminDashboardData.fallback();
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminSectionHeader(
                title: 'Dashboard',
                subtitle:
                    'Products, orders, customers aur payments ka live overview',
                actions: [
                  OutlinedButton.icon(
                    onPressed: () => ApiService.openWhatsApp(
                      'Hi, EarthSweets admin se baat karni hai.',
                    ),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('WhatsApp'),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const LinearProgressIndicator(minHeight: 2),
                    if (snapshot.hasError) ...[
                      AdminNotice(
                        icon: Icons.cloud_off_outlined,
                        text:
                            'Backend se dashboard load nahi hua. Fallback data show ho raha hai.',
                      ),
                      const SizedBox(height: 14),
                    ],
                    ResponsiveWrap(
                      minItemWidth: 210,
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        AdminMetricTile(
                          icon: Icons.shopping_bag_outlined,
                          label: dashboard.statAt(0).label,
                          value: dashboard.statAt(0).value,
                          helper: dashboard.statAt(0).delta,
                          tint: const Color(0xFFDFF3E6),
                        ),
                        AdminMetricTile(
                          icon: Icons.payments_outlined,
                          label: dashboard.statAt(1).label,
                          value: dashboard.statAt(1).value,
                          helper: dashboard.statAt(1).delta,
                          tint: const Color(0xFFE3F0FF),
                        ),
                        AdminMetricTile(
                          icon: Icons.people_alt_outlined,
                          label: dashboard.statAt(2).label,
                          value: dashboard.statAt(2).value,
                          helper: dashboard.statAt(2).delta,
                          tint: const Color(0xFFFFEBC7),
                        ),
                        AdminMetricTile(
                          icon: Icons.inventory_2_outlined,
                          label: dashboard.statAt(3).label,
                          value: dashboard.statAt(3).value,
                          helper: dashboard.statAt(3).delta,
                          tint: const Color(0xFFEDE3FF),
                        ),
                        AdminMetricTile(
                          icon: Icons.account_balance_wallet_outlined,
                          label: dashboard.statAt(4).label,
                          value: dashboard.statAt(4).value,
                          helper: dashboard.statAt(4).delta,
                          tint: const Color(0xFFFFE2CC),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 900;
                        final sales = AdminChartPanel(
                          title: 'Sales Overview',
                          chart: dashboard.sales,
                          currency: true,
                        );
                        final orders = AdminChartPanel(
                          title: 'Orders Overview',
                          chart: dashboard.orders,
                        );
                        return wide
                            ? Row(
                                children: [
                                  Expanded(child: sales),
                                  const SizedBox(width: 18),
                                  Expanded(child: orders),
                                ],
                              )
                            : Column(
                                children: [
                                  sales,
                                  const SizedBox(height: 18),
                                  orders,
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 900;
                        final recent = RecentOrdersPanel(
                          rows: dashboard.recentOrders,
                        );
                        final top = TopProductsPanel(
                          rows: dashboard.topProducts,
                        );
                        return wide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: recent),
                                  const SizedBox(width: 18),
                                  Expanded(child: top),
                                ],
                              )
                            : Column(
                                children: [
                                  recent,
                                  const SizedBox(height: 18),
                                  top,
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 18),
                    ResponsiveWrap(
                      minItemWidth: 190,
                      spacing: 14,
                      runSpacing: 14,
                      children: dashboard.miniStats
                          .map(
                            (item) => AdminMiniTile(
                              label: item.label,
                              value: item.value,
                              link: item.link,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AdminSectionHeader extends StatelessWidget {
  const AdminSectionHeader({
    required this.title,
    required this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(
        22,
        MediaQuery.paddingOf(context).top + 18,
        22,
        18,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(subtitle, style: const TextStyle(color: AppColors.muted)),
              ],
            ),
          ),
          if (actions.isNotEmpty)
            Wrap(spacing: 10, runSpacing: 10, children: actions),
        ],
      ),
    );
  }
}

class AdminPanel extends StatelessWidget {
  const AdminPanel({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
        boxShadow: softShadow,
      ),
      child: child,
    );
  }
}

class AdminMetricTile extends StatelessWidget {
  const AdminMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
    this.helper,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? helper;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return AdminPanel(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.muted)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (helper != null)
                  Text(
                    helper!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminNotice extends StatelessWidget {
  const AdminNotice({required this.icon, required this.text, super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminChartPanel extends StatelessWidget {
  const AdminChartPanel({
    required this.title,
    required this.chart,
    this.currency = false,
    super.key,
  });

  final String title;
  final DashboardChartData chart;
  final bool currency;

  @override
  Widget build(BuildContext context) {
    final maxValue = chart.values.isEmpty
        ? 1.0
        : chart.values
              .reduce((a, b) => math.max(a, b))
              .clamp(1, double.infinity);
    return AdminPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const BadgeLabel(label: 'Live', pale: true),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 210,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < chart.values.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            currency
                                ? '${(chart.values[i] / 1000).toStringAsFixed(0)}k'
                                : chart.values[i].toStringAsFixed(0),
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Flexible(
                            child: FractionallySizedBox(
                              heightFactor: chart.values[i] / maxValue,
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.82,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            i < chart.labels.length ? chart.labels[i] : '',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RecentOrdersPanel extends StatelessWidget {
  const RecentOrdersPanel({required this.rows, super.key});

  final List<DashboardOrderData> rows;

  @override
  Widget build(BuildContext context) {
    return AdminPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Orders',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            const AdminEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'No Orders Yet',
              subtitle: 'New orders yahan show honge.',
            )
          else
            ...rows.map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const RoundIcon(
                      icon: Icons.receipt_long_outlined,
                      size: 38,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${row.id} - ${row.customer}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          Text(
                            row.date,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          row.amount,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        BadgeLabel(label: row.status, pale: true),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TopProductsPanel extends StatelessWidget {
  const TopProductsPanel({required this.rows, super.key});

  final List<DashboardProductData> rows;

  @override
  Widget build(BuildContext context) {
    return AdminPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Products',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            const AdminEmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No Products Yet',
              subtitle: 'Admin products se product add karein.',
            )
          else
            ...rows.map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: ProductImageView(
                        source: row.image,
                        width: 46,
                        height: 46,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        row.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${row.sold} sold',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Rs. ${row.revenue.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AdminMiniTile extends StatelessWidget {
  const AdminMiniTile({
    required this.label,
    required this.value,
    required this.link,
    super.key,
  });

  final String label;
  final String value;
  final String link;

  @override
  Widget build(BuildContext context) {
    return AdminPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            link,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class AdminEmptyState extends StatelessWidget {
  const AdminEmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return AdminPanel(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.muted),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminCategoriesContent extends StatelessWidget {
  const AdminCategoriesContent({super.key});

  @override
  Widget build(BuildContext context) {
    const rows = [
      ('Gur', 'Pure traditional jaggery products', Icons.hive_outlined),
      ('Shakar', 'Natural raw sugar products', Icons.grain_outlined),
      ('Sugarcane', 'Fresh sugarcane and juice products', Icons.grass_outlined),
    ];
    return SingleChildScrollView(
      child: Column(
        children: [
          const AdminSectionHeader(
            title: 'Categories',
            subtitle: 'Product groups jo store aur admin me use hote hain',
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: ResponsiveWrap(
              minItemWidth: 240,
              spacing: 14,
              runSpacing: 14,
              children: rows
                  .map(
                    (row) => AdminPanel(
                      child: Row(
                        children: [
                          RoundIcon(icon: row.$3),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.$1,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  row.$2,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

class AdminCustomersContent extends StatelessWidget {
  const AdminCustomersContent({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: ApiService.fetchAdminCustomers(),
      builder: (context, snapshot) {
        final customers = snapshot.data ?? const <Map<String, dynamic>>[];
        return SingleChildScrollView(
          child: Column(
            children: [
              const AdminSectionHeader(
                title: 'Customers',
                subtitle: 'Registered customers aur order activity',
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const LinearProgressIndicator(minHeight: 2),
                    if (snapshot.hasError)
                      AdminNotice(
                        icon: Icons.people_alt_outlined,
                        text: 'Customers load nahi ho sake: ${snapshot.error}',
                      ),
                    const SizedBox(height: 14),
                    if (customers.isEmpty)
                      const AdminEmptyState(
                        icon: Icons.people_alt_outlined,
                        title: 'No Customers',
                        subtitle: 'Signup ke baad customers yahan show honge.',
                      )
                    else
                      AdminPanel(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: customers
                              .map(
                                (customer) => ListTile(
                                  leading: const RoundIcon(
                                    icon: Icons.person_outline_rounded,
                                    size: 42,
                                  ),
                                  title: Text(
                                    customer['full_name']?.toString() ??
                                        'Customer',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${customer['phone'] ?? ''}  ${customer['city'] ?? ''}',
                                  ),
                                  trailing: BadgeLabel(
                                    label:
                                        '${customer['total_orders'] ?? 0} orders',
                                    pale: true,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AdminMessagesContent extends StatelessWidget {
  const AdminMessagesContent({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: ApiService.fetchAdminMessages(),
      builder: (context, snapshot) {
        final messages = snapshot.data ?? const <Map<String, dynamic>>[];
        return SingleChildScrollView(
          child: Column(
            children: [
              const AdminSectionHeader(
                title: 'Messages',
                subtitle: 'Home page se aaye customer messages',
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const LinearProgressIndicator(minHeight: 2),
                    if (snapshot.hasError)
                      AdminNotice(
                        icon: Icons.mark_email_unread_outlined,
                        text: 'Messages load nahi ho sake: ${snapshot.error}',
                      ),
                    const SizedBox(height: 14),
                    if (messages.isEmpty)
                      const AdminEmptyState(
                        icon: Icons.mark_email_unread_outlined,
                        title: 'No Messages',
                        subtitle:
                            'Home ka Message button use hone par yahan show honge.',
                      )
                    else
                      AdminPanel(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: messages
                              .map(
                                (item) => ListTile(
                                  leading: RoundIcon(
                                    icon:
                                        item['is_read'] == 1 ||
                                            item['is_read'] == true
                                        ? Icons.mark_email_read_outlined
                                        : Icons.mark_email_unread_outlined,
                                    size: 42,
                                  ),
                                  title: Text(
                                    item['name']?.toString() ?? 'Customer',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        [
                                              item['phone']?.toString() ?? '',
                                              item['email']?.toString() ?? '',
                                            ]
                                            .where((value) => value.isNotEmpty)
                                            .join('  '),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(item['message']?.toString() ?? ''),
                                    ],
                                  ),
                                  trailing: BadgeLabel(
                                    label:
                                        item['is_read'] == 1 ||
                                            item['is_read'] == true
                                        ? 'Read'
                                        : 'New',
                                    pale: true,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AdminSettingsContent extends StatefulWidget {
  const AdminSettingsContent({super.key});

  @override
  State<AdminSettingsContent> createState() => _AdminSettingsContentState();
}

class _AdminSettingsContentState extends State<AdminSettingsContent> {
  late Future<Map<String, dynamic>> settingsFuture;
  final whatsappController = TextEditingController();
  final codInstructionsController = TextEditingController();
  final jazzNameController = TextEditingController();
  final jazzNumberController = TextEditingController();
  final jazzInstructionsController = TextEditingController();
  final easyNameController = TextEditingController();
  final easyNumberController = TextEditingController();
  final easyInstructionsController = TextEditingController();
  final bankNameController = TextEditingController();
  final bankNumberController = TextEditingController();
  final bankInstructionsController = TextEditingController();
  bool isSaving = false;
  bool hasLoaded = false;

  @override
  void initState() {
    super.initState();
    settingsFuture = ApiService.getAdminSettings();
  }

  @override
  void dispose() {
    whatsappController.dispose();
    codInstructionsController.dispose();
    jazzNameController.dispose();
    jazzNumberController.dispose();
    jazzInstructionsController.dispose();
    easyNameController.dispose();
    easyNumberController.dispose();
    easyInstructionsController.dispose();
    bankNameController.dispose();
    bankNumberController.dispose();
    bankInstructionsController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _configFromSettings(Map<String, dynamic> settings) {
    final raw = settings['payment_methods_config'];
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        return Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {}
    }
    return {
      'whatsapp': '923167348579',
      'methods': [
        {
          'id': 'cod',
          'name': 'Cash on Delivery',
          'short_name': 'COD',
          'account_name': '',
          'account_number': '',
          'instructions': 'Parcel receive karte waqt cash pay karein.',
        },
        {
          'id': 'jazzcash',
          'name': 'JazzCash',
          'short_name': 'JazzCash',
          'account_name': 'KHIZER ABBAS',
          'account_number': '03167348579',
          'instructions':
              'JazzCash par payment bhej kar WhatsApp par confirm karein.',
        },
        {
          'id': 'easypaisa',
          'name': 'EasyPaisa',
          'short_name': 'EasyPaisa',
          'account_name': 'KHIZER ABBAS',
          'account_number': '03167348579',
          'instructions':
              'EasyPaisa par payment bhej kar WhatsApp par confirm karein.',
        },
        {
          'id': 'bank_transfer',
          'name': 'Bank Transfer',
          'short_name': 'Bank',
          'account_name': 'KHIZER ABBAS',
          'account_number': '03167348579',
          'instructions':
              'Bank transfer ke baad WhatsApp par receipt send karein.',
        },
        {
          'id': 'stripe',
          'name': 'Card Payment',
          'short_name': 'Card',
          'account_name': '',
          'account_number': '',
          'instructions':
              'Pay securely by debit or credit card through Stripe.',
        },
      ],
    };
  }

  void _fillControllers(Map<String, dynamic> settings) {
    if (hasLoaded) return;
    final config = _configFromSettings(settings);
    final methods = (config['methods'] as List? ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    Map<String, dynamic> byId(String id) {
      for (final method in methods) {
        if (method['id']?.toString() == id) return method;
      }
      return <String, dynamic>{};
    }

    whatsappController.text = (config['whatsapp'] ?? '923167348579').toString();
    codInstructionsController.text =
        byId('cod')['instructions']?.toString() ?? '';
    jazzNameController.text =
        byId('jazzcash')['account_name']?.toString() ?? '';
    jazzNumberController.text =
        byId('jazzcash')['account_number']?.toString() ?? '';
    jazzInstructionsController.text =
        byId('jazzcash')['instructions']?.toString() ?? '';
    easyNameController.text =
        byId('easypaisa')['account_name']?.toString() ?? '';
    easyNumberController.text =
        byId('easypaisa')['account_number']?.toString() ?? '';
    easyInstructionsController.text =
        byId('easypaisa')['instructions']?.toString() ?? '';
    bankNameController.text =
        byId('bank_transfer')['account_name']?.toString() ?? '';
    bankNumberController.text =
        byId('bank_transfer')['account_number']?.toString() ?? '';
    bankInstructionsController.text =
        byId('bank_transfer')['instructions']?.toString() ?? '';
    hasLoaded = true;
  }

  Map<String, dynamic> _buildConfig() {
    return {
      'whatsapp': whatsappController.text.trim(),
      'methods': [
        {
          'id': 'cod',
          'name': 'Cash on Delivery',
          'short_name': 'COD',
          'account_name': '',
          'account_number': '',
          'instructions': codInstructionsController.text.trim(),
        },
        {
          'id': 'jazzcash',
          'name': 'JazzCash',
          'short_name': 'JazzCash',
          'account_name': jazzNameController.text.trim(),
          'account_number': jazzNumberController.text.trim(),
          'instructions': jazzInstructionsController.text.trim(),
        },
        {
          'id': 'easypaisa',
          'name': 'EasyPaisa',
          'short_name': 'EasyPaisa',
          'account_name': easyNameController.text.trim(),
          'account_number': easyNumberController.text.trim(),
          'instructions': easyInstructionsController.text.trim(),
        },
        {
          'id': 'bank_transfer',
          'name': 'Bank Transfer',
          'short_name': 'Bank',
          'account_name': bankNameController.text.trim(),
          'account_number': bankNumberController.text.trim(),
          'instructions': bankInstructionsController.text.trim(),
        },
        {
          'id': 'stripe',
          'name': 'Card Payment',
          'short_name': 'Card',
          'account_name': '',
          'account_number': '',
          'instructions':
              'Pay securely by debit or credit card through Stripe.',
        },
      ],
    };
  }

  Future<void> _saveSettings() async {
    setState(() => isSaving = true);
    try {
      await ApiService.updateAdminSettings({
        'payment_methods_config': jsonEncode(_buildConfig()),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment settings saved successfully.')),
      );
      setState(() => settingsFuture = ApiService.getAdminSettings());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  Widget _buildMethodCard({
    required String title,
    required IconData icon,
    required bool showAccountFields,
    required TextEditingController nameController,
    required TextEditingController numberController,
    required TextEditingController instructionsController,
    required Color tint,
  }) {
    return AdminPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 12),
          if (showAccountFields) ...[
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Account Holder Name',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: numberController,
              decoration: const InputDecoration(
                labelText: 'Account / Wallet Number',
              ),
            ),
            const SizedBox(height: 10),
          ],
          TextField(
            controller: instructionsController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Instructions'),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'This section is shown to buyers on the product/payment page.',
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: isSaving ? null : _saveSettings,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: settingsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || snapshot.data == null) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        _fillControllers(snapshot.data!);
        final settings = snapshot.data!;

        return SingleChildScrollView(
          child: Column(
            children: [
              const AdminSectionHeader(
                title: 'Payment Methods',
                subtitle: 'Admin apni account details edit kar sakta hai',
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: ResponsiveWrap(
                  minItemWidth: 300,
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    AdminPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'WhatsApp Number',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: whatsappController,
                            decoration: const InputDecoration(
                              labelText: 'WhatsApp Number',
                              hintText: '923167348579',
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: isSaving ? null : _saveSettings,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              isSaving ? 'Saving...' : 'Save Payment Settings',
                            ),
                          ),
                        ],
                      ),
                    ),
                    AdminMetricTile(
                      icon: Icons.chat_outlined,
                      label: 'WhatsApp',
                      value: whatsappController.text.isEmpty
                          ? 'N/A'
                          : whatsappController.text,
                      helper: 'wa.me/${whatsappController.text}',
                      tint: const Color(0xFFDFF3E6),
                    ),
                    AdminMetricTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Payment Methods',
                      value: 'Editable live config',
                      helper: 'Buyer page reads from this data',
                      tint: const Color(0xFFFFEBC7),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
                child: ResponsiveWrap(
                  minItemWidth: 300,
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _buildMethodCard(
                      title: 'Cash on Delivery',
                      icon: Icons.payments_outlined,
                      showAccountFields: false,
                      nameController: whatsappController,
                      numberController: whatsappController,
                      instructionsController: codInstructionsController,
                      tint: const Color(0xFFEFEFEF),
                    ),
                    _buildMethodCard(
                      title: 'JazzCash',
                      icon: Icons.account_balance_wallet_outlined,
                      showAccountFields: true,
                      nameController: jazzNameController,
                      numberController: jazzNumberController,
                      instructionsController: jazzInstructionsController,
                      tint: const Color(0xFFFFEBC7),
                    ),
                    _buildMethodCard(
                      title: 'EasyPaisa',
                      icon: Icons.phone_android_outlined,
                      showAccountFields: true,
                      nameController: easyNameController,
                      numberController: easyNumberController,
                      instructionsController: easyInstructionsController,
                      tint: const Color(0xFFDFF3E6),
                    ),
                    _buildMethodCard(
                      title: 'Bank Transfer',
                      icon: Icons.account_balance_outlined,
                      showAccountFields: true,
                      nameController: bankNameController,
                      numberController: bankNumberController,
                      instructionsController: bankInstructionsController,
                      tint: const Color(0xFFE3F0FF),
                    ),
                    AdminPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Live Preview',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 10),
                          const Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              BadgeLabel(label: 'COD', pale: true),
                              BadgeLabel(label: 'JazzCash', pale: true),
                              BadgeLabel(label: 'EasyPaisa', pale: true),
                              BadgeLabel(label: 'Bank Transfer', pale: true),
                              BadgeLabel(label: 'Card', pale: true),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Payment data saved in settings: ${settings['payment_methods_config'] != null ? 'custom' : 'default'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AdminSimpleContent extends StatelessWidget {
  const AdminSimpleContent({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          AdminSectionHeader(
            title: title,
            subtitle: '$title tools admin dashboard me ready placeholder hain',
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: AdminEmptyState(
              icon: Icons.tune_outlined,
              title: '$title Module',
              subtitle:
                  'Products, orders, customers, payments aur WhatsApp active hain.',
            ),
          ),
        ],
      ),
    );
  }
}
