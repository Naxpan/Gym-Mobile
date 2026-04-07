import 'user.dart';

class FeedbackRatings {
  final int serviceQuality;
  final int equipmentQuality;
  final int cleanliness;
  final int staffService;
  final int valueForMoney;
  final int atmosphere;

  FeedbackRatings({
    this.serviceQuality = 5,
    this.equipmentQuality = 5,
    this.cleanliness = 5,
    this.staffService = 5,
    this.valueForMoney = 5,
    this.atmosphere = 5,
  });

  factory FeedbackRatings.fromJson(Map<String, dynamic> json) {
    return FeedbackRatings(
      serviceQuality: json['serviceQuality'] as int? ?? 5,
      equipmentQuality: json['equipmentQuality'] as int? ?? 5,
      cleanliness: json['cleanliness'] as int? ?? 5,
      staffService: json['staffService'] as int? ?? 5,
      valueForMoney: json['valueForMoney'] as int? ?? 5,
      atmosphere: json['atmosphere'] as int? ?? 5,
    );
  }

  Map<String, dynamic> toJson() => {
    'serviceQuality': serviceQuality,
    'equipmentQuality': equipmentQuality,
    'cleanliness': cleanliness,
    'staffService': staffService,
    'valueForMoney': valueForMoney,
    'atmosphere': atmosphere,
  };
}

class FeedbackImage {
  final String url;
  final String publicId;

  FeedbackImage({required this.url, required this.publicId});

  factory FeedbackImage.fromJson(Map<String, dynamic> json) {
    return FeedbackImage(
      url: json['url'] as String? ?? '',
      publicId: json['publicId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'url': url,
    'publicId': publicId,
  };
}

class AdminResponse {
  final String? content;
  final String? respondedBy;
  final DateTime? respondedAt;

  AdminResponse({this.content, this.respondedBy, this.respondedAt});

  factory AdminResponse.fromJson(Map<String, dynamic> json) {
    return AdminResponse(
      content: json['content'] as String?,
      respondedBy: json['respondedBy'] as String?,
      respondedAt: json['respondedAt'] != null ? DateTime.parse(json['respondedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'content': content,
    'respondedBy': respondedBy,
    'respondedAt': respondedAt?.toIso8601String(),
  };
}

class FeedbackModel {
  final String id;
  final String userId; // User ID as string
  final User? user; // Populated user object
  final String? club;
  final String? gymClass;
  final String? service;
  final String? trainer;
  final String feedbackType;
  final int overallRating;
  final FeedbackRatings ratings;
  final String title;
  final String content;
  final String type;
  final List<String> tags;
  final List<String> pros;
  final List<String> cons;
  final String? suggestions;
  final String? relatedService;
  final String? relatedClass;
  final String? relatedTrainer;
  final String? relatedClub;
  final String status;
  final bool wouldRecommend;
  final String usageFrequency;
  final String? membershipDuration;
  final bool isPublic;
  final bool isAnonymous;
  final List<FeedbackImage> images;
  final AdminResponse? adminResponse;
  final String? rejectionReason;
  final DateTime? rejectedAt;
  final String? rejectedBy;
  final DateTime? approvedAt;
  final String? approvedBy;
  final int helpful;
  final List<String> helpfulUsers;
  final DateTime createdAt;
  final DateTime updatedAt;

  FeedbackModel({
    required this.id,
    required this.userId,
    this.user,
    this.club,
    this.gymClass,
    this.service,
    this.trainer,
    required this.feedbackType,
    required this.overallRating,
    required this.ratings,
    required this.title,
    required this.content,
    required this.type,
    required this.tags,
    required this.pros,
    required this.cons,
    this.suggestions,
    this.relatedService,
    this.relatedClass,
    this.relatedTrainer,
    this.relatedClub,
    required this.status,
    required this.wouldRecommend,
    required this.usageFrequency,
    this.membershipDuration,
    required this.isPublic,
    required this.isAnonymous,
    required this.images,
    this.adminResponse,
    this.rejectionReason,
    this.rejectedAt,
    this.rejectedBy,
    this.approvedAt,
    this.approvedBy,
    required this.helpful,
    required this.helpfulUsers,
    required this.createdAt,
    required this.updatedAt,
  });

  double get averageRating {
    final values = [
      ratings.serviceQuality,
      ratings.equipmentQuality,
      ratings.cleanliness,
      ratings.staffService,
      ratings.valueForMoney,
      ratings.atmosphere,
    ].where((val) => val > 0).toList();
    if (values.isEmpty) return overallRating.toDouble();
    final sum = values.reduce((a, b) => a + b);
    return double.parse(((sum / values.length)).toStringAsFixed(1));
  }

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    // Helper function to extract ID from object or string
    String? extractId(dynamic value) {
      if (value == null) return null;
      if (value is String) return value;
      if (value is Map<String, dynamic>) return value['_id'] as String?;
      return null;
    }
    
    // Extract user ID and user object
    String userId = '';
    User? userObject;
    
    if (json['user'] != null) {
      if (json['user'] is String) {
        userId = json['user'];
      } else if (json['user'] is Map<String, dynamic>) {
        final userMap = json['user'] as Map<String, dynamic>;
        userId = userMap['_id'] as String? ?? '';
        userObject = User.fromJson(userMap);
      }
    }
    
    return FeedbackModel(
      id: json['_id'] as String? ?? '',
      userId: userId,
      user: userObject,
      club: extractId(json['club']),
      gymClass: extractId(json['class']),
      service: extractId(json['service']),
      trainer: extractId(json['trainer']),
      feedbackType: json['feedbackType'] as String,
      overallRating: json['overallRating'] as int,
      ratings: json['ratings'] != null ? FeedbackRatings.fromJson(json['ratings'] as Map<String, dynamic>) : FeedbackRatings(),
      title: json['title'] as String,
      content: json['content'] as String,
      type: json['type'] as String? ?? 'general',
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      pros: (json['pros'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      cons: (json['cons'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      suggestions: json['suggestions'] as String?,
      relatedService: json['relatedService'] as String?,
      relatedClass: json['relatedClass'] as String?,
      relatedTrainer: json['relatedTrainer'] as String?,
      relatedClub: json['relatedClub'] as String?,
      status: json['status'] as String? ?? 'pending',
      wouldRecommend: json['wouldRecommend'] as bool? ?? true,
      usageFrequency: json['usageFrequency'] as String? ?? 'weekly',
      membershipDuration: json['membershipDuration'] as String?,
      isPublic: json['isPublic'] as bool? ?? true,
      isAnonymous: json['isAnonymous'] as bool? ?? false,
      images: (json['images'] as List<dynamic>?)?.map((e) => FeedbackImage.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      adminResponse: json['adminResponse'] != null ? AdminResponse.fromJson(json['adminResponse'] as Map<String, dynamic>) : null,
      rejectionReason: json['rejectionReason'] as String?,
      rejectedAt: json['rejectedAt'] != null ? DateTime.parse(json['rejectedAt']) : null,
      rejectedBy: json['rejectedBy'] as String?,
      approvedAt: json['approvedAt'] != null ? DateTime.parse(json['approvedAt']) : null,
      approvedBy: json['approvedBy'] as String?,
      helpful: json['helpful'] as int? ?? 0,
      helpfulUsers: (json['helpfulUsers'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': userId,
      'club': club,
      'class': gymClass,
      'service': service,
      'trainer': trainer,
      'feedbackType': feedbackType,
      'overallRating': overallRating,
      'ratings': ratings.toJson(),
      'title': title,
      'content': content,
      'type': type,
      'tags': tags,
      'pros': pros,
      'cons': cons,
      'suggestions': suggestions,
      'relatedService': relatedService,
      'relatedClass': relatedClass,
      'relatedTrainer': relatedTrainer,
      'relatedClub': relatedClub,
      'status': status,
      'wouldRecommend': wouldRecommend,
      'usageFrequency': usageFrequency,
      'membershipDuration': membershipDuration,
      'isPublic': isPublic,
      'isAnonymous': isAnonymous,
      'images': images.map((e) => e.toJson()).toList(),
      'adminResponse': adminResponse?.toJson(),
      'rejectionReason': rejectionReason,
      'rejectedAt': rejectedAt?.toIso8601String(),
      'rejectedBy': rejectedBy,
      'approvedAt': approvedAt?.toIso8601String(),
      'approvedBy': approvedBy,
      'helpful': helpful,
      'helpfulUsers': helpfulUsers,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
