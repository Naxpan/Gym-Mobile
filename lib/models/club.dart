class Club {
  final String id;
  final String name;
  final String address;
  final String image;
  final String description;

  Club({
    required this.id,
    required this.name,
    required this.address,
    required this.image,
    required this.description,
  });

  factory Club.fromJson(Map<String, dynamic> json) {
    return Club(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String,
      address: json['address'] as String,
      image: json['image'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'image': image,
      'description': description,
    };
  }
}
