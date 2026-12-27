class CrimeReportModel {
  final int? id;
  final int citizenId;
  final int? officerId;
  final String category;
  final String description;
  final double latitude;
  final double longitude;
  final String status; // 'Pending', 'Under Investigation', 'Solved', 'Closed'
  final String timestamp;

  CrimeReportModel({
    this.id,
    required this.citizenId,
    this.officerId,
    required this.category,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'citizen_id': citizenId,
      'officer_id': officerId,
      'category': category,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'timestamp': timestamp,
    };
  }

  factory CrimeReportModel.fromMap(Map<String, dynamic> map) {
    return CrimeReportModel(
      id: map['id'],
      citizenId: map['citizen_id'],
      officerId: map['officer_id'],
      category: map['category'],
      description: map['description'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      status: map['status'],
      timestamp: map['timestamp'],
    );
  }
}
