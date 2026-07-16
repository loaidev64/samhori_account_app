import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:samhori_account_app/customers/models/attachment.dart';
import 'package:samhori_account_app/customers/repositories/attachment_repository.dart';

class AttachmentController extends GetxController {
  final AttachmentRepository _repository = AttachmentRepository();
  final attachments = <Attachment>[].obs;
  final isLoading = false.obs;

  int? _customerId;

  void init(int customerId) {
    _customerId = customerId;
    loadAttachments();
  }

  Future<void> loadAttachments() async {
    if (_customerId == null) return;
    isLoading.value = true;
    try {
      attachments.value = await _repository.getByCustomerId(_customerId!);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    for (final x in picked) {
      await _saveAttachment(x.path, AttachmentType.image);
    }
    await loadAttachments();
  }

  Future<void> pickFromCamera() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      await _saveAttachment(picked.path, AttachmentType.image);
      await loadAttachments();
    }
  }

  Future<void> pickVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(source: ImageSource.gallery);
    if (picked != null) {
      await _saveAttachment(picked.path, AttachmentType.video);
      await loadAttachments();
    }
  }

  Future<void> _saveAttachment(String sourcePath, AttachmentType type) async {
    final dir = await getApplicationDocumentsDirectory();
    final ext = p.extension(sourcePath);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final destPath = p.join(dir.path, 'attachments', '${type.name}_$timestamp$ext');
    await File(destPath).parent.create(recursive: true);
    await File(sourcePath).copy(destPath);

    await _repository.insert(Attachment(
      customerId: _customerId!,
      filePath: destPath,
      fileType: type,
      createdAt: DateTime.now().toIso8601String(),
    ));
  }

  Future<void> deleteAttachment(int id) async {
    await _repository.delete(id);
    await loadAttachments();
  }
}
