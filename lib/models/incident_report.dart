class IncidentReport {
  final String id;
  final String title;
  final String notes;
  final double latitude;
  final double longitude;
  final String address;
  final DateTime dateTime;
  final String? photoPath;

  const IncidentReport({
    required this.id,
    required this.title,
    required this.notes,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.dateTime,
    this.photoPath,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'dateTime': dateTime.toIso8601String(),
      'photoPath': photoPath,
    };
  }

  factory IncidentReport.fromJson(Map<String, dynamic> json) {
    return IncidentReport(
      id: json['id'] as String,
      title: json['title'] as String,
      notes: json['notes'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      photoPath: json['photoPath'] as String?,
    );
  }
}
