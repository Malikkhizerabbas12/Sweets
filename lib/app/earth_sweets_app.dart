import 'dart:math' as math;
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

part '../core/api_service.dart';
part '../core/app_colors.dart';
part '../core/assets.dart';
part '../models/product.dart';
part '../models/admin_dashboard.dart';
part '../models/category_item.dart';
part '../models/feature.dart';
part '../models/track_step.dart';
part '../providers/auth_session.dart';
part '../providers/cart_session.dart';
part '../utils/sample_data.dart';
part '../utils/layout_utils.dart';
part '../widgets/common_widgets.dart';
part '../widgets/app_header.dart';
part '../widgets/app_footer.dart';
part '../widgets/product_card.dart';
part '../widgets/auth_widgets.dart';
part '../screens/home/home_page.dart';
part '../screens/product/product_page.dart';
part '../screens/auth/login_page.dart';
part '../screens/auth/signup_page.dart';
part '../screens/orders/track_order_page.dart';
part '../screens/orders/customer_orders_page.dart';
part '../screens/cart/cart_page.dart';
part '../screens/store/store_pages.dart';
part '../screens/admin/admin_page.dart';
part '../screens/admin/admin_orders_page.dart';
part '../screens/admin/admin_payments_page.dart';
part '../screens/admin/admin_payment_methods_page.dart';
part '../screens/admin/admin_products_management.dart';

class EarthSweetsApp extends StatelessWidget {
  const EarthSweetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EarthSweets',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.light,
            ).copyWith(
              primary: AppColors.primary,
              surface: AppColors.surface,
              onSurface: AppColors.text,
            ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
          displayMedium: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
          headlineLarge: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
          headlineMedium: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
          titleLarge: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
          titleMedium: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
          bodyLarge: TextStyle(color: AppColors.text),
          bodyMedium: TextStyle(color: AppColors.text),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary, width: 1.4),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomePage(),
        '/shop': (_) => const ShopPage(),
        '/categories': (_) => const ShopPage(),
        '/new-arrivals': (_) => const ShopPage(),
        '/offers': (_) => InfoPage(page: infoPageFor('offers')),
        '/contact-us': (_) => InfoPage(page: infoPageFor('contact-us')),
        '/shipping-info': (_) => InfoPage(page: infoPageFor('shipping-info')),
        '/returns-exchanges': (_) =>
            InfoPage(page: infoPageFor('returns-exchanges')),
        '/faq': (_) => InfoPage(page: infoPageFor('faq')),
        '/about-us': (_) => InfoPage(page: infoPageFor('about-us')),
        '/our-process': (_) => InfoPage(page: infoPageFor('our-process')),
        '/blog': (_) => InfoPage(page: infoPageFor('blog')),
        '/careers': (_) => InfoPage(page: infoPageFor('careers')),
        '/privacy-policy': (_) => InfoPage(page: infoPageFor('privacy-policy')),
        '/product/gur-cube': (_) => const ProductPage(),
        '/login': (_) => const LoginPage(),
        '/signup': (_) => const SignupPage(),
        '/track-order': (_) => const TrackOrderPage(),
        '/orders': (_) => const CustomerOrdersPage(),
        '/cart': (_) => const CartPage(),
        '/admin': (_) => const AdminGate(),
        '/admin/orders': (_) => const AdminOrdersPage(),
        '/admin/payments': (_) => const AdminPaymentsPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name?.startsWith('/product/') ?? false) {
          final slug = settings.name!.split('/').last;
          return MaterialPageRoute(builder: (_) => ProductPage(slug: slug));
        }
        if (settings.name?.startsWith('/shop/') ?? false) {
          final category = Uri.decodeComponent(settings.name!.split('/').last);
          return MaterialPageRoute(
            builder: (_) => ShopPage(initialCategory: category),
          );
        }
        if (settings.name?.startsWith('/search/') ?? false) {
          final query = Uri.decodeComponent(settings.name!.split('/').last);
          return MaterialPageRoute(
            builder: (_) => ShopPage(searchQuery: query),
          );
        }
        return null;
      },
    );
  }
}
