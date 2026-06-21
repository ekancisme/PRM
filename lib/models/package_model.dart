class PackageModel {
  final String id;
  final String title;
  final double price;
  final String description;
  final List<String> features;
  final bool isPopular;
  final String interval; // Monthly, Quarterly, Yearly

  PackageModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.features,
    required this.isPopular,
    required this.interval,
  });

  factory PackageModel.fromMap(Map<String, dynamic> map, String id) {
    return PackageModel(
      id: id,
      title: map['title'] ?? '',
      price: (map['price'] ?? 0.0) as double,
      description: map['description'] ?? '',
      features: List<String>.from(map['features'] ?? []),
      isPopular: map['isPopular'] ?? false,
      interval: map['interval'] ?? 'Monthly',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'price': price,
      'description': description,
      'features': features,
      'isPopular': isPopular,
      'interval': interval,
    };
  }
}
