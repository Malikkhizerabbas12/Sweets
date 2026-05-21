part of '../../app/earth_sweets_app.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppHeader(),
            HomeHero(),
            TrustBand(),
            CategorySection(),
            BestSellerSection(),
            TrustStorySection(),
            NewsletterSection(),
            AppFooter(),
          ],
        ),
      ),
    );
  }
}

class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPad(
      top: 24,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primaryDark, AppColors.primary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;
            final text = Padding(
              padding: EdgeInsets.all(isWide ? 48 : 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Pure by Nature,\nSweet by Choice.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isWide ? 54 : 38,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    '100% Natural Jaggery & Sweeteners. Good for you. Good for nature.',
                    style: TextStyle(
                      color: Color(0xFFE9F0E3),
                      fontSize: 17,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed('/product/gur-cube'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.background,
                          foregroundColor: AppColors.primary,
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('Shop Now'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => const ContactMessageDialog(),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(
                            color: Colors.white,
                            width: 1.4,
                          ),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        label: const Text('Message'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Wrap(
                    spacing: 18,
                    runSpacing: 10,
                    children: [
                      HeroBadge(
                        icon: Icons.grass_outlined,
                        label: '100% Natural',
                      ),
                      HeroBadge(
                        icon: Icons.science_outlined,
                        label: 'No Chemicals',
                      ),
                      HeroBadge(
                        icon: Icons.eco_outlined,
                        label: 'Rich in Minerals',
                      ),
                    ],
                  ),
                ],
              ),
            );
            final image = Padding(
              padding: EdgeInsets.fromLTRB(isWide ? 0 : 24, 24, 24, 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: AspectRatio(
                  aspectRatio: 1.35,
                  child: Image.asset(Assets.hero, fit: BoxFit.cover),
                ),
              ),
            );

            if (isWide) {
              return Row(
                children: [
                  Expanded(child: text),
                  Expanded(child: image),
                ],
              );
            }
            return Column(children: [text, image]);
          },
        ),
      ),
    );
  }
}

class HeroBadge extends StatelessWidget {
  const HeroBadge({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFFEAD37D), size: 18),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class ContactMessageDialog extends StatefulWidget {
  const ContactMessageDialog({super.key});

  @override
  State<ContactMessageDialog> createState() => _ContactMessageDialogState();
}

class _ContactMessageDialogState extends State<ContactMessageDialog> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final messageController = TextEditingController();
  bool submitting = false;
  String? feedback;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Send Message'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Your Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Email Address'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: messageController,
                minLines: 4,
                maxLines: 6,
                decoration: const InputDecoration(labelText: 'Message'),
              ),
              if (feedback != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    feedback!,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: submitting ? null : _send,
          icon: submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined),
          label: Text(submitting ? 'Sending...' : 'Send Message'),
        ),
      ],
    );
  }

  Future<void> _send() async {
    setState(() {
      submitting = true;
      feedback = null;
    });
    try {
      await ApiService.sendContactMessage(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim(),
        message: messageController.text.trim(),
      );
      if (!mounted) return;
      setState(() => feedback = 'Message sent to admin successfully.');
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => feedback = error.toString());
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }
}

class TrustBand extends StatelessWidget {
  const TrustBand({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPad(
      top: 30,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(22),
        ),
        child: ResponsiveWrap(
          minItemWidth: 220,
          spacing: 16,
          children: storeFeatures
              .map(
                (feature) => Row(
                  children: [
                    RoundIcon(icon: feature.icon, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            feature.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            feature.subtitle,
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
              )
              .toList(),
        ),
      ),
    );
  }
}

class CategorySection extends StatelessWidget {
  const CategorySection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPad(
      top: 58,
      child: Column(
        children: [
          const SectionTitle(title: 'Shop by Category', centered: true),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 7
                  : constraints.maxWidth >= 560
                  ? 4
                  : 3;
              return ResponsiveGrid(
                columns: columns,
                spacing: 14,
                runSpacing: 24,
                children: categories
                    .map((category) => CategoryButton(category: category))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 26),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pushNamed('/categories'),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('View All Categories'),
          ),
        ],
      ),
    );
  }
}

class CategoryButton extends StatelessWidget {
  const CategoryButton({required this.category, super.key});

  final CategoryItem category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(70),
      onTap: () => Navigator.of(
        context,
      ).pushNamed('/shop/${Uri.encodeComponent(category.name)}'),
      child: Column(
        children: [
          ClipOval(
            child: Container(
              width: 94,
              height: 94,
              color: AppColors.secondary,
              child: Image.asset(category.image, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 11),
          Text(
            category.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class BestSellerSection extends StatelessWidget {
  const BestSellerSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPad(
      top: 60,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(child: SectionTitle(title: 'Best Sellers')),
              TextButton(
                onPressed: () => Navigator.of(context).pushNamed('/shop'),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = productColumns(constraints.maxWidth);
              return FutureBuilder<List<Product>>(
                future: ApiService.fetchProducts(),
                builder: (context, snapshot) {
                  final items = snapshot.data ?? products;
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return ResponsiveGrid(
                    columns: columns,
                    spacing: 18,
                    runSpacing: 18,
                    children: items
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

class TrustStorySection extends StatelessWidget {
  const TrustStorySection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPad(
      top: 70,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(28),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 800;
            final content = Padding(
              padding: EdgeInsets.all(isWide ? 42 : 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Goodness You Can Trust,\nQuality You Can Taste.',
                    style: TextStyle(
                      fontSize: isWide ? 38 : 30,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Made from the finest sugarcane with traditional methods and lots of care.',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/product/gur-cube'),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Explore Products'),
                  ),
                  const SizedBox(height: 28),
                  ResponsiveWrap(
                    minItemWidth: 128,
                    spacing: 16,
                    runSpacing: 18,
                    children: promiseFeatures
                        .map(
                          (feature) => Column(
                            children: [
                              RoundIcon(icon: feature.icon),
                              const SizedBox(height: 8),
                              Text(
                                feature.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                feature.subtitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            );
            final image = Image.asset(
              Assets.caneDecor,
              fit: BoxFit.cover,
              width: double.infinity,
              height: isWide ? 460 : 260,
            );
            if (isWide) {
              return Row(
                children: [
                  Expanded(flex: 6, child: content),
                  Expanded(flex: 5, child: SizedBox(height: 470, child: image)),
                ],
              );
            }
            return Column(children: [content, image]);
          },
        ),
      ),
    );
  }
}

class NewsletterSection extends StatefulWidget {
  const NewsletterSection({super.key});

  @override
  State<NewsletterSection> createState() => _NewsletterSectionState();
}

class _NewsletterSectionState extends State<NewsletterSection> {
  final emailController = TextEditingController();
  bool submitting = false;
  String? message;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionPad(
      top: 56,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(22),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 800;
            final intro = const Row(
              children: [
                RoundIcon(icon: Icons.mail_outline_rounded, size: 52),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Subscribe to Our Newsletter',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Get the latest updates on new products and exclusive offers.',
                        style: TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            );
            final form = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'Enter your email',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: submitting ? null : _subscribe,
                      child: submitting
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Subscribe'),
                    ),
                  ],
                ),
                if (message != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    message!,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            );
            if (isWide) {
              return Row(
                children: [
                  Expanded(child: intro),
                  const SizedBox(width: 28),
                  SizedBox(width: 430, child: form),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [intro, const SizedBox(height: 20), form],
            );
          },
        ),
      ),
    );
  }

  Future<void> _subscribe() async {
    setState(() {
      submitting = true;
      message = null;
    });
    try {
      await ApiService.subscribeNewsletter(emailController.text.trim());
      emailController.clear();
      setState(() => message = 'Subscribed successfully.');
    } catch (error) {
      setState(() => message = error.toString());
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }
}
