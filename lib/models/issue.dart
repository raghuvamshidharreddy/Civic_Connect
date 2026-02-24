class Issue {
  final String id;
  final String description;
  final String category; // e.g., 'Sanitation', 'Roads', 'Water'
  final String status;   // 'Submitted', 'Under Review', 'In Progress', 'Resolved'
  final double latitude;
  final double longitude;
  final DateTime reportedAt;
  final String imageUrl;
  final String? reporterId;

  Issue({
    required this.id,
    required this.description,
    required this.category,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.reportedAt,
    required this.imageUrl,
    this.reporterId,
  });

  factory Issue.fromJson(Map<String, dynamic> json) {
    return Issue(
      id: json['id']?.toString() ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'General',
      status: json['status'] ?? 'Submitted',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      reportedAt: json['reported_at'] != null 
          ? DateTime.parse(json['reported_at']) 
          : DateTime.now(),
      imageUrl: json['image_url'] ?? '',
      reporterId: json['reporter_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'description': description,
      'category': category,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'reported_at': reportedAt.toIso8601String(),
      'image_url': imageUrl,
      'reporter_id': reporterId,
    };
  }
}
