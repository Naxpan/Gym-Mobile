import 'package:flutter/foundation.dart';

class Service {
  final String id; // Tương ứng với _id trong MongoDB
  final String name;
  final String image;
  final String description;

  Service({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['_id']?.toString() ?? '', // MongoDB _id
      name: json['name']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'image': image,
      'description': description,
    };
  }

  Service copyWith({
    String? id,
    String? name,
    String? image,
    String? description,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      description: description ?? this.description,
    );
  }
}
