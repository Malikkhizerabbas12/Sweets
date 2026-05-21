part of '../app/earth_sweets_app.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({this.topMargin = 70, super.key});

  final double topMargin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: topMargin),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.62),
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          MaxWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 48),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 900;
                  final brand = SizedBox(
                    width: 320,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BrandMark(),
                        const SizedBox(height: 14),
                        const Text(
                          'Bringing you the goodness of nature with pure and natural products.',
                          style: TextStyle(color: AppColors.muted, height: 1.5),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(99),
                              onTap: () => ApiService.openWhatsApp(
                                'Hi, EarthSweets social page detail chahiye.',
                              ),
                              child: const RoundIcon(
                                icon: Icons.facebook_rounded,
                                size: 38,
                              ),
                            ),
                            const SizedBox(width: 10),
                            InkWell(
                              borderRadius: BorderRadius.circular(99),
                              onTap: () => ApiService.openWhatsApp(
                                'Hi, EarthSweets Instagram/products detail chahiye.',
                              ),
                              child: const RoundIcon(
                                icon: Icons.camera_alt_outlined,
                                size: 38,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                  final columns = [
                    const FooterColumn(
                      title: 'Shop',
                      items: [
                        FooterLink('All Products', '/shop'),
                        FooterLink(
                          'Jaggery & Gur',
                          '/shop/Jaggery%20%26%20Gur',
                        ),
                        FooterLink('Flours', '/shop/Flours'),
                        FooterLink('Nuts & Seeds', '/shop/Nuts%20%26%20Seeds'),
                        FooterLink('Snacks', '/shop/Snacks'),
                        FooterLink('Offers', '/offers'),
                      ],
                    ),
                    const FooterColumn(
                      title: 'Customer Service',
                      items: [
                        FooterLink('Contact Us', '/contact-us'),
                        FooterLink('Shipping Info', '/shipping-info'),
                        FooterLink('Returns & Exchanges', '/returns-exchanges'),
                        FooterLink('FAQ', '/faq'),
                        FooterLink('Track Order', '/track-order'),
                      ],
                    ),
                    const FooterColumn(
                      title: 'Company',
                      items: [
                        FooterLink('About Us', '/about-us'),
                        FooterLink('Our Process', '/our-process'),
                        FooterLink('Blog', '/blog'),
                        FooterLink('Careers', '/careers'),
                        FooterLink('Privacy Policy', '/privacy-policy'),
                      ],
                    ),
                  ];
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        brand,
                        const SizedBox(width: 60),
                        ...columns.map((column) => Expanded(child: column)),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      brand,
                      const SizedBox(height: 30),
                      ResponsiveGrid(
                        columns: 2,
                        spacing: 22,
                        runSpacing: 26,
                        children: columns,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: const Text(
              '2026 EarthSweets. All rights reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class FooterColumn extends StatelessWidget {
  const FooterColumn({required this.title, required this.items, super.key});

  final String title;
  final List<FooterLink> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                alignment: Alignment.centerLeft,
                foregroundColor: AppColors.muted,
              ),
              onPressed: () => Navigator.of(context).pushNamed(item.route),
              child: Text(item.label, style: const TextStyle(fontSize: 13)),
            ),
          ),
        ),
      ],
    );
  }
}

class FooterLink {
  const FooterLink(this.label, this.route);

  final String label;
  final String route;
}
