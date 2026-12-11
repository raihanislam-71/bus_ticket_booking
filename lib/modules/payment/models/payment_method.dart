/// Model representing a payment method configured by admin or default fallback.
class PaymentMethodModel {
  const PaymentMethodModel({
    required this.id,
    required this.name,
    this.type = '',
    this.provider = '',
    this.order = 0,
  });

  final String id;
  final String name;
  final String type;
  final String provider;
  final int order;

  String get normalizedKey =>
      (type.isNotEmpty ? type : id).trim().toLowerCase();

  static const List<PaymentMethodModel> defaults = [
    PaymentMethodModel(id: 'bkash', name: 'bKash', type: 'bkash', order: 1),
    PaymentMethodModel(id: 'nagad', name: 'Nagad', type: 'nagad', order: 2),
    PaymentMethodModel(id: 'rocket', name: 'Rocket', type: 'rocket', order: 3),
    PaymentMethodModel(id: 'card', name: 'Card', type: 'card', order: 4),
  ];

  factory PaymentMethodModel.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    final rawName =
        (data['name'] ??
                data['title'] ??
                data['label'] ??
                data['displayName'] ??
                data['methodName'] ??
                '')
            .toString()
            .trim();
    final type =
        (data['type'] ?? data['key'] ?? data['code'] ?? data['provider'] ?? '')
            .toString()
            .trim();
    final provider = (data['provider'] ?? data['accountType'] ?? '')
        .toString()
        .trim();
    final fallbackName = prettyName(type.isNotEmpty ? type : id);
    return PaymentMethodModel(
      id: id,
      name: rawName.isEmpty ? fallbackName : rawName,
      type: type,
      provider: provider,
      order: (data['order'] as num?)?.toInt() ?? 0,
    );
  }

  static bool isActiveData(Map<String, dynamic> data) {
    for (final key in const ['isActive', 'enabled', 'isEnabled', 'active', 'isOn', 'on']) {
      if (data.containsKey(key) && data[key] != null) {
        final v = data[key];
        if (v is bool) return v;
        if (v is num) return v != 0;
        if (v is String) {
          final s = v.trim().toLowerCase();
          return s == 'true' || s == '1' || s == 'on' || s == 'active' || s == 'enabled';
        }
      }
    }
    final status = data['status'] ?? data['state'];
    if (status is String) {
      final s = status.trim().toLowerCase();
      if (s == 'off' || s == 'disabled' || s == 'inactive' || s == 'false') {
        return false;
      }
      if (s == 'on' || s == 'active' || s == 'enabled' || s == 'true') {
        return true;
      }
    }
    return true;
  }

  static String prettyName(String key) {
    switch (key.trim().toLowerCase()) {
      case 'bkash':
        return 'bKash';
      case 'nagad':
        return 'Nagad';
      case 'rocket':
        return 'Rocket';
      case 'card':
        return 'Card';
      case 'upay':
        return 'Upay';
      case 'sslcommerz':
        return 'SSLCommerz';
      case 'cash':
        return 'Cash';
      default:
        final trimmed = key.trim();
        if (trimmed.isEmpty) return key;
        return trimmed[0].toUpperCase() + trimmed.substring(1);
    }
  }
}
