class Product {
  final String id, name, description, category, deliveryType;
  final double price;
  final String? imageUrl;
  Product({required this.id, required this.name, required this.description,
    required this.category, required this.deliveryType, required this.price, this.imageUrl});
  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: '${j['id']}', name: j['name'] ?? '', description: j['description'] ?? '',
    category: j['category'] ?? 'Digital', deliveryType: j['delivery_type'] ?? 'file',
    price: double.tryParse('${j['price_ghs']}') ?? 0,
    imageUrl: j['image_url'] as String?,
  );
}
