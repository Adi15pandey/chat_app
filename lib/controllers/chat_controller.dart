import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/message_model.dart';
import '../database/database_helper.dart';
import '../services/file_service.dart';

class ChatController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final FileService _fileService = FileService();

  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();

    loadMessages();
  }

  Future<void> loadMessages() async {
    isLoading.value = true;
    try {
      final allMessages = await _dbHelper.getAllMessages();
      messages.assignAll(allMessages);
    } catch (e) {
      Get.snackbar('Error', ': $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendTextMessage(String text) async {
    if (text.trim().isEmpty) return;

    final message = MessageModel(
      content: text.trim(),
      type: MessageType.text,
      timestamp: DateTime.now(),
      isSent: true,
    );

    await _saveMessage(message);
  }

  Future<void> sendImage() async {
    bool hasPermission = false;
    if (await Permission.photos.isGranted) {
      hasPermission = true;
    } else {
      hasPermission = await _requestPermission(Permission.photos);
    }
    if (!hasPermission) return;

    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (image != null) {
      final savedPath = await _fileService.saveImage(File(image.path));
      if (savedPath != null) {
        final message = MessageModel(
          content: savedPath,
          type: MessageType.image,
          timestamp: DateTime.now(),
          isSent: true,
        );
        await _saveMessage(message);
      }
    }
  }

  Future<void> sendVideo() async {
    bool hasPermission = false;
    if (await Permission.videos.isGranted) {
      hasPermission = true;
    } else {
      hasPermission = await _requestPermission(Permission.videos);
    }
    if (!hasPermission) return;

    final ImagePicker picker = ImagePicker();
    final XFile? video = await picker.pickVideo(
      source: ImageSource.gallery,
    );

    if (video != null) {
      final savedPath = await _fileService.saveVideo(File(video.path));
      if (savedPath != null) {
        final message = MessageModel(
          content: savedPath,
          type: MessageType.video,
          timestamp: DateTime.now(),
          isSent: true,
        );
        await _saveMessage(message);
      }
    }
  }

  Future<void> sendFile() async {
    final permission = await _requestPermission(Permission.storage);
    if (!permission) return;

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx'],
    );

    if (result != null && result.files.single.path != null) {
      final filePath = result.files.single.path!;
      final fileName = result.files.single.name;
      final savedPath = await _fileService.saveFile(File(filePath), fileName);
      
      if (savedPath != null) {
        final message = MessageModel(
          content: savedPath,
          type: MessageType.file,
          timestamp: DateTime.now(),
          isSent: true,
        );
        await _saveMessage(message);
      }
    }
  }

  Future<void> clearChat() async {
    try {
      await _dbHelper.deleteAllMessages();
      messages.clear();
      Get.snackbar('Success', ' Successfully Chat cleared ');
    } catch (e) {
      Get.snackbar('Error', 'Failed to clar chat: $e');
    }
  }

  Future<void> _saveMessage(MessageModel message) async {
    try {
      await _dbHelper.insertMessage(message);
      await loadMessages();
    } catch (e) {
      Get.snackbar('Error', 'Failed : $e');
    }
  }

  Future<bool> _requestPermission(Permission permission) async {
    PermissionStatus status;
    if (permission == Permission.storage) {
      if (await Permission.photos.isGranted || await Permission.videos.isGranted) {
        return true;
      }
      status = await Permission.storage.request();
    } else {
      status = await permission.request();
    }
    
    if (status.isDenied || status.isPermanentlyDenied) {
      Get.snackbar(
        'Permission Needd',
        'Please grant the permision to contiue',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
    return status.isGranted;
  }
}

