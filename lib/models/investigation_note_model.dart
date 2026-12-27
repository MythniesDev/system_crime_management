class InvestigationNoteModel {
  final int? id;
  final int reportId;
  final int officerId;
  final String noteText;
  final String timestamp;

  InvestigationNoteModel({
    this.id,
    required this.reportId,
    required this.officerId,
    required this.noteText,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'report_id': reportId,
      'officer_id': officerId,
      'note_text': noteText,
      'timestamp': timestamp,
    };
  }

  factory InvestigationNoteModel.fromMap(Map<String, dynamic> map) {
    return InvestigationNoteModel(
      id: map['id'],
      reportId: map['report_id'],
      officerId: map['officer_id'],
      noteText: map['note_text'],
      timestamp: map['timestamp'],
    );
  }
}
