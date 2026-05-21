part of '../app/earth_sweets_app.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  static const nav = [
    ('Home', '/'),
    ('Shop', '/shop'),
    ('Categories', '/categories'),
    ('New Arrivals', '/new-arrivals'),
    ('Offers', '/offers'),
    ('Track Order', '/track-order'),
    ('Admin', '/admin'),
  ];

  void _navigate(BuildContext context, String route) {
    if (route == '/') {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      return;
    }
    Navigator.of(context).pushNamed(route);
  }

  Future<void> _openSearch(BuildContext context) async {
    final controller = TextEditingController();
    final query = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Products'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Gur, powder, sugarcane...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Search'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (query == null || query.trim().isEmpty || !context.mounted) return;
    Navigator.of(
      context,
    ).pushNamed('/search/${Uri.encodeComponent(query.trim())}');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Container(
            color: AppColors.primary,
            width: double.infinity,
            child: MaxWidth(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                child: Wrap(
                  spacing: 24,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  children: const [
                    Text(
                      'Free shipping on orders over Rs. 2,000',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Cash on Delivery Available',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '7 Days Easy Returns',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFFFEFCF5),
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: MaxWidth(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 980;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => _navigate(context, '/'),
                          child: const BrandMark(),
                        ),
                        const Spacer(),
                        if (isWide)
                          Row(
                            children: nav
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: TextButton(
                                      onPressed: () =>
                                          _navigate(context, item.$2),
                                      child: Text(item.$1),
                                    ),
                                  ),
                                )
                                .toList(),
                          )
                        else
                          PopupMenuButton<String>(
                            tooltip: 'Menu',
                            icon: const Icon(Icons.menu_rounded),
                            onSelected: (route) => _navigate(context, route),
                            itemBuilder: (_) => nav
                                .map(
                                  (item) => PopupMenuItem(
                                    value: item.$2,
                                    child: Text(item.$1),
                                  ),
                                )
                                .toList(),
                          ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Search',
                          onPressed: () => _openSearch(context),
                          icon: const Icon(Icons.search_rounded),
                        ),
                        if (AuthSession.isSignedIn)
                          PopupMenuButton<String>(
                            tooltip: 'Account',
                            onSelected: (value) {
                              if (value == 'logout') {
                                AuthSession.signOut();
                                Navigator.of(context).pushNamedAndRemoveUntil(
                                  '/',
                                  (route) => false,
                                );
                              } else if (value == 'orders') {
                                Navigator.of(context).pushNamed('/orders');
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'profile',
                                enabled: false,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.account_circle_outlined,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(AuthSession.name ?? 'User'),
                                  ],
                                ),
                              ),
                              const PopupMenuDivider(),
                              const PopupMenuItem(
                                value: 'orders',
                                child: Row(
                                  children: [
                                    Icon(Icons.shopping_bag_outlined, size: 20),
                                    SizedBox(width: 8),
                                    Text('My Orders'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'logout',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.logout_outlined,
                                      size: 20,
                                      color: Colors.red,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Logout',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.account_circle_outlined),
                                  const SizedBox(width: 4),
                                  Text(
                                    AuthSession.name?.split(' ').first ??
                                        'User',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          IconButton(
                            tooltip: 'Account',
                            onPressed: () => _navigate(context, '/login'),
                            icon: const Icon(Icons.person_outline_rounded),
                          ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              tooltip: 'Cart',
                              onPressed: () => _navigate(context, '/cart'),
                              icon: const Icon(Icons.shopping_bag_outlined),
                            ),
                            ValueListenableBuilder<List<CartItem>>(
                              valueListenable: CartSession.items,
                              builder: (context, items, _) {
                                final count = CartSession.itemCount;
                                if (count <= 0) return const SizedBox.shrink();
                                return Positioned(
                                  right: 2,
                                  top: 0,
                                  child: Container(
                                    height: 18,
                                    width: 18,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '$count',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.admin = false});

  final bool admin;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const RoundIcon(icon: Icons.eco_outlined, size: 42),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'EarthSweets',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                admin ? 'ADMIN PANEL' : 'NATURAL / PURE / WHOLESOME',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
