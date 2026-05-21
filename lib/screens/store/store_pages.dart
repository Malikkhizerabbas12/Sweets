part of '../../app/earth_sweets_app.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({this.initialCategory, this.searchQuery, super.key});

  final String? initialCategory;
  final String? searchQuery;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  late String selectedCategory;
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCategory ?? 'All Products';
    searchController = TextEditingController(text: widget.searchQuery ?? '');
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Product> _filterProducts(List<Product> source) {
    final query = searchController.text.trim().toLowerCase();
    return source.where((product) {
      final categoryMatch =
          selectedCategory == 'All Products' ||
          product.category.toLowerCase().contains(
            selectedCategory.toLowerCase(),
          ) ||
          product.name.toLowerCase().contains(selectedCategory.toLowerCase());
      final queryMatch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);
      return categoryMatch && queryMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AppHeader(),
            PageHero(
              title: 'Shop',
              subtitle:
                  'Pure gur, shakar, sugarcane and natural pantry products.',
              icon: Icons.storefront_outlined,
            ),
            SectionPad(
              top: 24,
              child: Column(
                children: [
                  TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search products, category, offer...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children:
                          ['All Products', ...categories.map((c) => c.name)]
                              .map(
                                (category) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    selected: selectedCategory == category,
                                    label: Text(category),
                                    onSelected: (_) => setState(
                                      () => selectedCategory = category,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FutureBuilder<List<Product>>(
                    future: ApiService.fetchProducts(),
                    builder: (context, snapshot) {
                      final all = snapshot.data ?? products;
                      final visible = _filterProducts(all);
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          !snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(36),
                          child: CircularProgressIndicator(),
                        );
                      }
                      if (visible.isEmpty) {
                        return const InfoEmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No Products Found',
                          subtitle:
                              'Search ya category change kar ke dobara try karein.',
                        );
                      }
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          return ResponsiveGrid(
                            columns: productColumns(constraints.maxWidth),
                            spacing: 18,
                            runSpacing: 18,
                            children: visible
                                .map((product) => ProductCard(product: product))
                                .toList(),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const AppFooter(topMargin: 58),
          ],
        ),
      ),
    );
  }
}

class InfoPage extends StatelessWidget {
  const InfoPage({required this.page, super.key});

  final InfoPageData page;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AppHeader(),
            PageHero(
              title: page.title,
              subtitle: page.subtitle,
              icon: page.icon,
            ),
            SectionPad(
              top: 30,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900;
                  final content = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...page.sections.map(
                        (section) => InfoSectionBlock(section: section),
                      ),
                    ],
                  );
                  final side = InfoSidebar(page: page);
                  if (!wide) {
                    return Column(
                      children: [content, const SizedBox(height: 22), side],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: content),
                      const SizedBox(width: 28),
                      Expanded(flex: 3, child: side),
                    ],
                  );
                },
              ),
            ),
            const AppFooter(topMargin: 60),
          ],
        ),
      ),
    );
  }
}

class PageHero extends StatelessWidget {
  const PageHero({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.35),
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SectionPad(
        top: 34,
        bottom: 34,
        child: Row(
          children: [
            RoundIcon(icon: icon, size: 58),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoSectionBlock extends StatelessWidget {
  const InfoSectionBlock({required this.section, super.key});

  final InfoSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
        boxShadow: softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(section.icon, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  section.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            section.body,
            style: const TextStyle(color: AppColors.muted, height: 1.55),
          ),
          if (section.points.isNotEmpty) ...[
            const SizedBox(height: 14),
            BulletList(items: section.points),
          ],
        ],
      ),
    );
  }
}

class InfoSidebar extends StatelessWidget {
  const InfoSidebar({required this.page, super.key});

  final InfoPageData page;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Quick Actions',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed('/shop'),
                  icon: const Icon(Icons.storefront_outlined),
                  label: const Text('Shop Products'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pushNamed('/track-order'),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: const Text('Track Order'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => ApiService.openWhatsApp(
                    'Hi, mujhe ${page.title} ke bare me detail chahiye.',
                  ),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('WhatsApp'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Contact', style: TextStyle(fontWeight: FontWeight.w900)),
              SizedBox(height: 8),
              Text('WhatsApp: 03167348579'),
              Text('Email: support@earthsweets.pk'),
              Text('Location: Sargodha, Punjab'),
              SizedBox(height: 8),
              Text(
                'Mon-Sat: 9:00 AM - 8:00 PM',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class InfoEmptyState extends StatelessWidget {
  const InfoEmptyState({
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(34),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class InfoPageData {
  const InfoPageData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.sections,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<InfoSection> sections;
}

class InfoSection {
  const InfoSection({
    required this.title,
    required this.body,
    required this.icon,
    this.points = const [],
  });

  final String title;
  final String body;
  final IconData icon;
  final List<String> points;
}

InfoPageData infoPageFor(String slug) {
  return _infoPages[slug] ?? _infoPages['about-us']!;
}

const _infoPages = {
  'contact-us': InfoPageData(
    title: 'Contact Us',
    subtitle: 'EarthSweets support, order help and business inquiries.',
    icon: Icons.support_agent_outlined,
    sections: [
      InfoSection(
        title: 'Customer Support',
        icon: Icons.chat_outlined,
        body:
            'Hum orders, payment screenshots, delivery updates aur product guidance ke liye WhatsApp support provide karte hain.',
        points: [
          'WhatsApp: 03167348579',
          'Support time: Monday to Saturday, 9 AM to 8 PM',
          'Order help ke liye order number ready rakhein',
        ],
      ),
      InfoSection(
        title: 'Business Details',
        icon: Icons.storefront_outlined,
        body:
            'EarthSweets natural gur aur wholesome pantry products ka local store hai. Bulk orders aur reseller queries bhi accept ki jati hain.',
        points: [
          'Location: Sargodha, Punjab, Pakistan',
          'Email: support@earthsweets.pk',
          'Bulk and wholesale inquiries welcome',
        ],
      ),
    ],
  ),
  'shipping-info': InfoPageData(
    title: 'Shipping Info',
    subtitle: 'Delivery timelines, fees and parcel handling details.',
    icon: Icons.local_shipping_outlined,
    sections: [
      InfoSection(
        title: 'Delivery Time',
        icon: Icons.schedule_outlined,
        body:
            'Orders confirm hone ke baad packing same day ya next working day hoti hai. City aur courier ke hisaab se delivery time vary kar sakta hai.',
        points: [
          'Sargodha: 1-2 working days',
          'Major cities: 2-4 working days',
          'Remote areas: 4-7 working days',
        ],
      ),
      InfoSection(
        title: 'Shipping Fee',
        icon: Icons.payments_outlined,
        body:
            'Shipping fee city aur order weight ke mutabiq calculate hoti hai. Rs. 2,000 se upar orders par free shipping offers apply ho sakti hain.',
        points: [
          'Courier packed products safe packaging me send hote hain',
          'COD selected ho to payment parcel receive karte waqt hogi',
          'Tracking number order page par update hota hai',
        ],
      ),
    ],
  ),
  'returns-exchanges': InfoPageData(
    title: 'Returns & Exchanges',
    subtitle: 'Simple return policy for damaged or wrong items.',
    icon: Icons.restart_alt_outlined,
    sections: [
      InfoSection(
        title: 'Return Policy',
        icon: Icons.assignment_return_outlined,
        body:
            'Agar product damaged, leaked ya wrong item receive ho, delivery ke 24 hours ke andar WhatsApp par pictures ke saath report karein.',
        points: [
          'Damaged parcel ki clear photos required hain',
          'Opened/used food items normal preference reason par return nahi hote',
          'Approved cases me replacement ya refund process hota hai',
        ],
      ),
      InfoSection(
        title: 'Exchange Process',
        icon: Icons.swap_horiz_outlined,
        body:
            'Exchange request verify hone ke baad pickup/return courier instruction share kar di jati hai.',
        points: [
          'Order number mention karein',
          'Product original packaging me ho',
          'Replacement stock availability par depend karega',
        ],
      ),
    ],
  ),
  'faq': InfoPageData(
    title: 'FAQ',
    subtitle: 'Common questions about products, payment and delivery.',
    icon: Icons.help_outline_rounded,
    sections: [
      InfoSection(
        title: 'Are products natural?',
        icon: Icons.eco_outlined,
        body:
            'EarthSweets ka focus natural, pure aur wholesome products par hai. Gur products traditional process se prepare kiye jate hain.',
      ),
      InfoSection(
        title: 'Which payment methods are available?',
        icon: Icons.account_balance_wallet_outlined,
        body:
            'COD, JazzCash, EasyPaisa aur Bank Transfer available hain. Admin panel se payment accounts add/edit/delete kiye ja sakte hain.',
      ),
      InfoSection(
        title: 'How do I track my order?',
        icon: Icons.local_shipping_outlined,
        body:
            'Track Order page par apna order number enter karein. Wahan status, customer detail, shipping detail aur order items show honge.',
      ),
    ],
  ),
  'about-us': InfoPageData(
    title: 'About Us',
    subtitle:
        'Natural sweetness, honest sourcing and family-friendly products.',
    icon: Icons.eco_outlined,
    sections: [
      InfoSection(
        title: 'Our Story',
        icon: Icons.favorite_border,
        body:
            'EarthSweets ka mission refined sugar alternatives aur natural pantry products ko simple, trustworthy aur affordable banana hai.',
        points: [
          'Pure gur and jaggery focused catalog',
          'Quality packing for daily household use',
          'Customer-first local support',
        ],
      ),
      InfoSection(
        title: 'What We Believe',
        icon: Icons.verified_user_outlined,
        body:
            'Hum clear product information, fair pricing aur reliable delivery ko store experience ka core part samajhte hain.',
      ),
    ],
  ),
  'our-process': InfoPageData(
    title: 'Our Process',
    subtitle: 'From sourcing to packing, every step is handled with care.',
    icon: Icons.precision_manufacturing_outlined,
    sections: [
      InfoSection(
        title: 'Sourcing',
        icon: Icons.grass_outlined,
        body:
            'Products quality-focused sourcing se select hote hain. Gur aur shakar items freshness aur texture ke basis par check kiye jate hain.',
      ),
      InfoSection(
        title: 'Packing',
        icon: Icons.inventory_2_outlined,
        body:
            'Every order clean packing, proper labeling aur courier-safe handling ke saath prepare hota hai.',
        points: [
          'Fresh batch preference',
          'Safe packaging',
          'Order tracking support',
        ],
      ),
    ],
  ),
  'blog': InfoPageData(
    title: 'Blog',
    subtitle: 'Guides, recipes and natural sweetness tips.',
    icon: Icons.article_outlined,
    sections: [
      InfoSection(
        title: 'Gur in Daily Tea',
        icon: Icons.local_cafe_outlined,
        body:
            'Gur powder tea aur kahwa me refined sugar ka natural alternative ban sakta hai. Taste strong hota hai, isliye small quantity se start karein.',
      ),
      InfoSection(
        title: 'Healthy Pantry Ideas',
        icon: Icons.kitchen_outlined,
        body:
            'Natural sweeteners ko oats, desserts, traditional sweets aur winter drinks me use kiya ja sakta hai.',
      ),
    ],
  ),
  'careers': InfoPageData(
    title: 'Careers',
    subtitle: 'Join a growing local natural products brand.',
    icon: Icons.work_outline_rounded,
    sections: [
      InfoSection(
        title: 'Open Roles',
        icon: Icons.groups_outlined,
        body:
            'Sales, packing, customer support aur digital operations me future roles open ho sakte hain.',
        points: [
          'Customer Support Representative',
          'Packing & Dispatch Assistant',
          'Sales Partner / Reseller',
        ],
      ),
      InfoSection(
        title: 'Apply',
        icon: Icons.send_outlined,
        body:
            'WhatsApp par apna name, city, experience aur role interest send karein. Team suitable opening par contact karegi.',
      ),
    ],
  ),
  'privacy-policy': InfoPageData(
    title: 'Privacy Policy',
    subtitle: 'How EarthSweets handles customer information.',
    icon: Icons.privacy_tip_outlined,
    sections: [
      InfoSection(
        title: 'Data We Collect',
        icon: Icons.badge_outlined,
        body:
            'Order process ke liye name, phone, address, city, order items aur payment proof collect ho sakta hai.',
      ),
      InfoSection(
        title: 'How We Use Data',
        icon: Icons.lock_outline_rounded,
        body:
            'Customer data sirf order delivery, support, payment verification aur service improvement ke liye use hota hai.',
        points: [
          'Customer details third-party marketing ke liye sell nahi hoti',
          'Courier ko delivery ke liye zaroori detail share hoti hai',
          'Payment proofs admin verification ke liye store ho sakte hain',
        ],
      ),
    ],
  ),
  'offers': InfoPageData(
    title: 'Offers',
    subtitle: 'Current deals, bundles and seasonal discounts.',
    icon: Icons.local_offer_outlined,
    sections: [
      InfoSection(
        title: 'Available Offers',
        icon: Icons.discount_outlined,
        body:
            'Seasonal bundles aur free delivery offers time to time update hote hain. Current featured products shop page par visible hain.',
        points: [
          'Free shipping on eligible orders over Rs. 2,000',
          'Bulk order pricing available on request',
          'WhatsApp par bundle quote mil sakta hai',
        ],
      ),
    ],
  ),
};
