part of '../app/earth_sweets_app.dart';

class AdminDashboardData {
  const AdminDashboardData({
    required this.stats,
    required this.sales,
    required this.orders,
    required this.recentOrders,
    required this.topProducts,
    required this.miniStats,
  });

  final List<DashboardStatData> stats;
  final DashboardChartData sales;
  final DashboardChartData orders;
  final List<DashboardOrderData> recentOrders;
  final List<DashboardProductData> topProducts;
  final List<DashboardMiniData> miniStats;

  factory AdminDashboardData.fromJson(Map<String, dynamic> json) {
    return AdminDashboardData(
      stats: ((json['stats'] as List?) ?? [])
          .map((item) => DashboardStatData.fromJson(item))
          .toList(),
      sales: DashboardChartData.fromJson(json['sales'] ?? {}),
      orders: DashboardChartData.fromJson(json['orders'] ?? {}),
      recentOrders: ((json['recent_orders'] as List?) ?? [])
          .map((item) => DashboardOrderData.fromJson(item))
          .toList(),
      topProducts: ((json['top_products'] as List?) ?? [])
          .map((item) => DashboardProductData.fromJson(item))
          .toList(),
      miniStats: ((json['mini_stats'] as List?) ?? [])
          .map((item) => DashboardMiniData.fromJson(item))
          .toList(),
    );
  }

  factory AdminDashboardData.fallback() {
    return AdminDashboardData(
      stats: const [
        DashboardStatData(
          label: 'Total Orders',
          value: '1,248',
          delta: '15.6%',
        ),
        DashboardStatData(
          label: 'Total Sales',
          value: 'Rs. 245,850',
          delta: '18.3%',
        ),
        DashboardStatData(
          label: 'Total Customers',
          value: '856',
          delta: '12.8%',
        ),
        DashboardStatData(label: 'Total Products', value: '48', delta: '5.2%'),
        DashboardStatData(label: 'Avg. Rating', value: '4.7', delta: '2.1%'),
      ],
      sales: const DashboardChartData(
        labels: [
          'May 29',
          'May 30',
          'May 31',
          'Jun 1',
          'Jun 2',
          'Jun 3',
          'Jun 4',
        ],
        values: [22000, 28000, 38000, 42000, 65000, 45000, 70000],
      ),
      orders: const DashboardChartData(
        labels: [
          'May 29',
          'May 30',
          'May 31',
          'Jun 1',
          'Jun 2',
          'Jun 3',
          'Jun 4',
        ],
        values: [145, 110, 160, 130, 210, 175, 195],
      ),
      recentOrders: const [
        DashboardOrderData(
          id: '#ORD-1258',
          customer: 'Ramesh Kumar',
          date: 'Jun 4, 2025',
          amount: 'Rs. 1250.00',
          status: 'Delivered',
        ),
        DashboardOrderData(
          id: '#ORD-1257',
          customer: 'Priya Sharma',
          date: 'Jun 4, 2025',
          amount: 'Rs. 850.00',
          status: 'Shipped',
        ),
      ],
      topProducts: products
          .map(
            (product) => DashboardProductData(
              name: product.name,
              image: product.image,
              sold: product.sold == 0 ? 100 : product.sold,
              revenue: product.price * (product.sold == 0 ? 100 : product.sold),
            ),
          )
          .toList(),
      miniStats: const [
        DashboardMiniData(
          label: 'Low Stock Products',
          value: '5',
          link: 'View Products',
        ),
        DashboardMiniData(
          label: 'Out of Stock Products',
          value: '2',
          link: 'View Products',
        ),
        DashboardMiniData(
          label: 'New Customers',
          value: '34',
          link: 'View Customers',
        ),
        DashboardMiniData(
          label: 'Pending Reviews',
          value: '7',
          link: 'View Reviews',
        ),
        DashboardMiniData(
          label: 'Active Coupons',
          value: '12',
          link: 'View Coupons',
        ),
      ],
    );
  }

  DashboardStatData statAt(int index) {
    if (index < stats.length) return stats[index];
    return AdminDashboardData.fallback().stats[index];
  }

  DashboardMiniData miniAt(int index) {
    if (index < miniStats.length) return miniStats[index];
    return AdminDashboardData.fallback().miniStats[index];
  }
}

class DashboardStatData {
  const DashboardStatData({
    required this.label,
    required this.value,
    required this.delta,
  });

  final String label;
  final String value;
  final String delta;

  factory DashboardStatData.fromJson(dynamic json) {
    final map = Map<String, dynamic>.from(json as Map);
    return DashboardStatData(
      label: map['label']?.toString() ?? '',
      value: map['value']?.toString() ?? '',
      delta: map['delta']?.toString() ?? '',
    );
  }
}

class DashboardChartData {
  const DashboardChartData({required this.labels, required this.values});

  final List<String> labels;
  final List<double> values;

  factory DashboardChartData.fromJson(dynamic json) {
    final map = Map<String, dynamic>.from(json as Map);
    return DashboardChartData(
      labels: ((map['labels'] as List?) ?? []).map((item) => '$item').toList(),
      values: ((map['values'] as List?) ?? [])
          .map((item) => (item as num).toDouble())
          .toList(),
    );
  }
}

class DashboardOrderData {
  const DashboardOrderData({
    required this.id,
    required this.customer,
    required this.date,
    required this.amount,
    required this.status,
  });

  final String id;
  final String customer;
  final String date;
  final String amount;
  final String status;

  factory DashboardOrderData.fromJson(dynamic json) {
    final map = Map<String, dynamic>.from(json as Map);
    return DashboardOrderData(
      id: map['id']?.toString() ?? '',
      customer: map['customer']?.toString() ?? '',
      date: map['date']?.toString() ?? '',
      amount: map['amount']?.toString() ?? '',
      status: map['status']?.toString() ?? '',
    );
  }
}

class DashboardProductData {
  const DashboardProductData({
    required this.name,
    required this.image,
    required this.sold,
    required this.revenue,
  });

  final String name;
  final String image;
  final int sold;
  final double revenue;

  factory DashboardProductData.fromJson(dynamic json) {
    final map = Map<String, dynamic>.from(json as Map);
    return DashboardProductData(
      name: map['name']?.toString() ?? '',
      image: map['image']?.toString() ?? Assets.pCube,
      sold: (map['sold'] as num?)?.toInt() ?? 0,
      revenue: (map['revenue'] as num?)?.toDouble() ?? 0,
    );
  }
}

class DashboardMiniData {
  const DashboardMiniData({
    required this.label,
    required this.value,
    required this.link,
  });

  final String label;
  final String value;
  final String link;

  factory DashboardMiniData.fromJson(dynamic json) {
    final map = Map<String, dynamic>.from(json as Map);
    return DashboardMiniData(
      label: map['label']?.toString() ?? '',
      value: map['value']?.toString() ?? '',
      link: map['link']?.toString() ?? '',
    );
  }
}
