class EvidenceModel {
  final int? id;
  final int reportId;
  final String imagePath;

  EvidenceModel({
    this.id,
    required this.reportId,
    required this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'report_id': reportId,
      'image_path': imagePath,
    };
  }

  factory EvidenceModel.fromMap(Map<String, dynamic> map) {
    return EvidenceModel(
      id: map['id'],
      reportId: map['report_id'],
      imagePath: map['image_path'],
    );
  }
}
