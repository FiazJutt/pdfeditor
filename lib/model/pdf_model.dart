class PdfModel {
  final int? id;
  final String fileName;
  final String filePath;
  final DateTime createdAt;
  final int fileSize;

  PdfModel({
    this.id,
    required this.fileName,
    required this.filePath,
    required this.createdAt,
    required this.fileSize,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fileName': fileName,
      'filePath': filePath,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'fileSize': fileSize,
    };
  }

  factory PdfModel.fromMap(Map<String, dynamic> map) {
    return PdfModel(
      id: map['id'],
      fileName: map['fileName'],
      filePath: map['filePath'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      fileSize: map['fileSize'],
    );
  }
}