class Complaint {
  final String id;
  final String userId;
  final String name;
  final String category;
  final String location;
  final String description;
  final String status;
  final DateTime createdAt;

  Complaint({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.location,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  factory Complaint.fromJson(Map<String, dynamic> json, String id) {
    return Complaint(
      id: id,
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      location: json['location'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'Pending',
      createdAt: _parseDate(json['createdAt']),
    );
  }

  // Handles both string and map date formats
  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();

    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }

    if (value is Map && value.containsKey('_seconds')) {
      return DateTime.fromMillisecondsSinceEpoch(value['_seconds'] * 1000);
    }

    return DateTime.now(); // Fallback
  }

  String get formattedDate =>
      "${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}";
}
