enum AttachmentType { image, video }

class Attachment {
  final int? id;
  final int customerId;
  final String filePath;
  final AttachmentType fileType;
  final String? caption;
  final String createdAt;

  const Attachment({
    this.id,
    required this.customerId,
    required this.filePath,
    required this.fileType,
    this.caption,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'customer_id': customerId,
      'file_path': filePath,
      'file_type': fileType.name,
      'caption': caption,
      'created_at': createdAt,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Attachment.fromMap(Map<String, dynamic> map) {
    return Attachment(
      id: map['id'] as int?,
      customerId: map['customer_id'] as int,
      filePath: map['file_path'] as String,
      fileType: AttachmentType.values.firstWhere(
        (e) => e.name == map['file_type'],
      ),
      caption: map['caption'] as String?,
      createdAt: map['created_at'] as String,
    );
  }
}
