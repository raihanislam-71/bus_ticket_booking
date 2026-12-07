/// Model representing a payment method configured by admin or default fallback.
class PaymentMethodModel {
  const PaymentMethodModel({
    required this.id,
    required this.name,
    this.type = '',
    this.order = 0,
  });

  final String id;
  final String name;
  final String type;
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
        (data['name'] ?? data['title'] ?? data['label'] ?? id).toString().trim();
    return PaymentMethodModel(
      id: id,
      name: rawName.isEmpty ? id : rawName,
      type: (data['type'] ?? data['key'] ?? '').toString().trim(),
      order: (data['order'] as num?)?.toInt() ?? 0,
    );
  }
}
