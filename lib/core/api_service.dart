part of '../app/earth_sweets_app.dart';

class ApiService {
  ApiService._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000/api',
  );

  static String get apiOrigin {
    final uri = Uri.parse(baseUrl);
    return '${uri.scheme}://${uri.authority}';
  }

  static Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse('$baseUrl/products'));
    final data = _decode(response);
    final list = _readList(data, 'products');
    return list
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  static Future<Product> fetchProduct(String slug) async {
    final response = await http.get(Uri.parse('$baseUrl/products/$slug'));
    final data = _decode(response);
    final product = data is Map ? data['product'] ?? data : data;
    return Product.fromJson(Map<String, dynamic>.from(product as Map));
  }

  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'phone': phone, 'password': password}),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> adminLogin({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/login'),
      headers: _headers,
      body: jsonEncode({'username': username, 'password': password}),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> signup({
    required String fullName,
    required String phone,
    required String password,
    String? email,
    String? city,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'full_name': fullName,
        'phone': phone,
        'password': password,
        'email': email,
        'city': city,
      }),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<void> subscribeNewsletter(String email) async {
    final response = await http.post(
      Uri.parse('$baseUrl/newsletter'),
      headers: _headers,
      body: jsonEncode({'email': email}),
    );
    _decode(response);
  }

  static Future<Map<String, dynamic>> sendContactMessage({
    required String name,
    required String message,
    String? phone,
    String? email,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/contact'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'phone': phone,
        'email': email,
        'message': message,
      }),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<List<PaymentMethodInfo>> fetchPaymentMethods() async {
    final response = await http.get(Uri.parse('$baseUrl/payment-methods'));
    final data = _decode(response);
    return _readList(data, 'methods')
        .map(
          (item) => PaymentMethodInfo.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  static Future<String> uploadPaymentProof(PlatformFile file) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/payment-proof'),
    );
    if (AuthSession.token != null) {
      request.headers['Authorization'] = 'Bearer ${AuthSession.token}';
    }

    if (file.bytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes('file', file.bytes!, filename: file.name),
      );
    } else if (file.path != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path!,
          filename: file.name,
        ),
      );
    } else {
      throw const ApiException('Payment screenshot missing');
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final data = _decode(response);
    if (data is Map && data['url'] != null) {
      return data['url'].toString();
    }
    throw const ApiException('Payment screenshot upload failed');
  }

  static Future<Map<String, dynamic>> placeOrder({
    required String customerName,
    required String customerPhone,
    required String customerCity,
    required String deliveryAddress,
    required List<Map<String, dynamic>> items,
    String paymentMethod = 'cod',
    String? notes,
    String? paymentProofUrl,
    int? customerId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: _headers,
      body: jsonEncode({
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'customer_city': customerCity,
        'delivery_address': deliveryAddress,
        'items': items,
        'payment_method': paymentMethod,
        if (paymentProofUrl != null && paymentProofUrl.isNotEmpty)
          'payment_proof_url': paymentProofUrl,
        'notes': notes,
        'customer_id': customerId,
      }),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> trackOrder(String orderNumber) async {
    final response = await http.get(Uri.parse('$baseUrl/orders/$orderNumber'));
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> getAdminOrders({String? status}) async {
    final uri = Uri.parse(
      '$baseUrl/admin/orders',
    ).replace(queryParameters: status == null ? null : {'status': status});
    final response = await http.get(uri, headers: _authHeaders());
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> getAdminPayments({String? status}) async {
    final uri = Uri.parse(
      '$baseUrl/admin/payments',
    ).replace(queryParameters: status == null ? null : {'status': status});
    final response = await http.get(uri, headers: _authHeaders());
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> getAdminSettings() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/settings'),
      headers: _authHeaders(),
    );
    final data = _decode(response);
    final map = Map<String, dynamic>.from(data as Map);
    if (map['settings'] is Map) {
      return Map<String, dynamic>.from(map['settings'] as Map);
    }
    return map;
  }

  static Future<Map<String, dynamic>> updateAdminSettings(
    Map<String, dynamic> settings,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/settings'),
      headers: _authHeaders(),
      body: jsonEncode(settings),
    );
    final data = _decode(response);
    return Map<String, dynamic>.from(data as Map);
  }

  static Future<Map<String, dynamic>> updatePaymentStatus(
    int orderId,
    String paymentStatus,
  ) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/admin/payments/$orderId/status'),
      headers: _authHeaders(),
      body: jsonEncode({'payment_status': paymentStatus}),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> uploadAdminPaymentProof(
    int orderId,
    PlatformFile file,
  ) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/admin/payments/$orderId/proof'),
    );
    request.headers.addAll(_authHeaders());
    request.headers.remove('Content-Type');

    if (file.bytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes('file', file.bytes!, filename: file.name),
      );
    } else if (file.path != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path!,
          filename: file.name,
        ),
      );
    } else {
      throw const ApiException('Payment screenshot missing');
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> updateOrderStatus(
    int orderId,
    String status,
  ) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/admin/orders/$orderId/status'),
      headers: _authHeaders(),
      body: jsonEncode({'status': status}),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<AdminDashboardData> fetchAdminDashboard() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/dashboard'),
      headers: _authHeaders(),
    );
    final data = _decode(response);
    return AdminDashboardData.fromJson(Map<String, dynamic>.from(data as Map));
  }

  static Future<List<Product>> fetchAdminProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/products'),
      headers: _authHeaders(),
    );
    final data = _decode(response);
    return _readList(data, 'products')
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  static Future<List<Map<String, dynamic>>> fetchProductImages() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/product-images'),
      headers: _authHeaders(),
    );
    final data = _decode(response);
    return _readList(
      data,
      'images',
    ).map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  static Future<Map<String, dynamic>> addProduct({
    required String nameEn,
    required double price,
    String? nameUr,
    String? slug,
    String? descriptionEn,
    String? descriptionUr,
    String? imageUrl,
    String? badge,
    String? emoji,
    int? categoryId,
    bool isFeatured = false,
    int stockQty = 0,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/products'),
      headers: _authHeaders(),
      body: jsonEncode({
        'name_en': nameEn,
        'name_ur': nameUr,
        'slug': slug,
        'description_en': descriptionEn,
        'description_ur': descriptionUr,
        'price': price,
        'image_url': imageUrl,
        'badge': badge,
        'emoji': emoji,
        'category_id': categoryId,
        'is_featured': isFeatured,
        'stock_qty': stockQty,
      }),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> updateProduct(
    int id, {
    String? nameEn,
    String? nameUr,
    String? slug,
    String? descriptionEn,
    String? descriptionUr,
    double? price,
    String? imageUrl,
    String? badge,
    String? emoji,
    int? categoryId,
    bool? isFeatured,
    int? stockQty,
    bool? isActive,
  }) async {
    final body = <String, dynamic>{};
    if (nameEn != null) body['name_en'] = nameEn;
    if (nameUr != null) body['name_ur'] = nameUr;
    if (slug != null) body['slug'] = slug;
    if (descriptionEn != null) body['description_en'] = descriptionEn;
    if (descriptionUr != null) body['description_ur'] = descriptionUr;
    if (price != null) body['price'] = price;
    if (imageUrl != null) body['image_url'] = imageUrl;
    if (badge != null) body['badge'] = badge;
    if (emoji != null) body['emoji'] = emoji;
    if (categoryId != null) body['category_id'] = categoryId;
    if (isFeatured != null) body['is_featured'] = isFeatured;
    if (stockQty != null) body['stock_qty'] = stockQty;
    if (isActive != null) body['is_active'] = isActive;

    final response = await http.put(
      Uri.parse('$baseUrl/admin/products/$id'),
      headers: _authHeaders(),
      body: jsonEncode(body),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/products/$id'),
      headers: _authHeaders(),
    );
    return Map<String, dynamic>.from(_decode(response) as Map);
  }

  static Future<List<Map<String, dynamic>>> fetchAdminCustomers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/customers'),
      headers: _authHeaders(),
    );
    final data = _decode(response);
    return _readList(
      data,
      'customers',
    ).map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  static Future<List<Map<String, dynamic>>> fetchAdminMessages() async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/messages'),
      headers: _authHeaders(),
    );
    final data = _decode(response);
    return _readList(
      data,
      'messages',
    ).map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  static String getWhatsAppLink(
    String message, {
    String phone = '923167348579',
  }) {
    final encoded = Uri.encodeComponent(message);
    return 'https://wa.me/${_normalisePhone(phone)}?text=$encoded';
  }

  static Future<void> openWhatsApp(
    String message, {
    String phone = '923167348579',
  }) async {
    final uri = Uri.parse(getWhatsAppLink(message, phone: phone));
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static List _readList(dynamic data, String key) {
    if (data is List) return data;
    if (data is Map && data[key] is List) return data[key] as List;
    return const [];
  }

  static String _normalisePhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) return '92${digits.substring(1)}';
    if (digits.startsWith('3')) return '92$digits';
    return digits;
  }

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
  };

  static Map<String, String> _authHeaders() {
    return {
      ..._headers,
      if (AuthSession.token != null)
        'Authorization': 'Bearer ${AuthSession.token}',
    };
  }

  static dynamic _decode(http.Response response) {
    final dynamic data = response.body.isEmpty
        ? null
        : jsonDecode(response.body);
    final failedStatus =
        response.statusCode < 200 || response.statusCode >= 300;
    final failedFlag = data is Map && data['success'] == false;
    if (failedStatus || failedFlag) {
      final message = data is Map
          ? (data['error'] ?? data['message'] ?? 'Request failed').toString()
          : 'Request failed (${response.statusCode})';
      throw ApiException(message);
    }
    return data;
  }
}

class PaymentMethodInfo {
  const PaymentMethodInfo({
    required this.id,
    required this.name,
    required this.shortName,
    required this.instructions,
    this.accountName = '',
    this.accountNumber = '',
  });

  final String id;
  final String name;
  final String shortName;
  final String instructions;
  final String accountName;
  final String accountNumber;

  factory PaymentMethodInfo.fromJson(Map<String, dynamic> json) {
    return PaymentMethodInfo(
      id: json['id']?.toString() ?? 'cod',
      name: json['name']?.toString() ?? 'Cash on Delivery',
      shortName:
          json['short_name']?.toString() ?? json['name']?.toString() ?? 'COD',
      instructions: json['instructions']?.toString() ?? '',
      accountName: json['account_name']?.toString() ?? '',
      accountNumber: json['account_number']?.toString() ?? '',
    );
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
