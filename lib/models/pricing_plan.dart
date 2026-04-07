class PricingPlan {
  final String id;
  final String name;
  final double price;
  final int duration; // in days
  final String type;
  final List<String> features;
  final String color;
  final String badge;
  final String category;
  final bool popular;

  PricingPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    required this.type,
    required this.features,
    required this.color,
    required this.badge,
    required this.category,
    this.popular = false,
  });

  factory PricingPlan.fromJson(Map<String, dynamic> json) {
    return PricingPlan(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      duration: json['duration'] ?? 0,
      type: json['type'] ?? '',
      features: List<String>.from(json['features'] ?? []),
      color: json['color'] ?? 'blue',
      badge: json['badge'] ?? '',
      category: json['category'] ?? '',
      popular: json['popular'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'duration': duration,
      'type': type,
      'features': features,
      'color': color,
      'badge': badge,
      'category': category,
      'popular': popular,
    };
  }
}
