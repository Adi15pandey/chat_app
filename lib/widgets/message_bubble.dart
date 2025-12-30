import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart' as video_player;
import '../models/message_model.dart';
import '../services/file_service.dart';
import '../controllers/video_player_controller.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final VideoController videoController = Get.put(VideoController());
    
    if (message.type == MessageType.video) {
      videoController.initializeVideo(message.content);
    }

    return Align(
      alignment: message.isSent
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: message.isSent
              ? Colors.green.shade700
              : Colors.grey.shade800,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(message.isSent ? 12 : 0),
            bottomRight: Radius.circular(message.isSent ? 0 : 12),
          ),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMessageContent(context, videoController),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('hh:mm a').format(message.timestamp),
                  style: TextStyle(
                    fontSize: 11,
                    color: message.isSent
                        ? Colors.white70
                        : Colors.grey.shade400,
                  ),
                ),
                if (message.isSent) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all,
                    size: 14,
                    color: Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageContent(BuildContext context, VideoController videoController) {
    switch (message.type) {
      case MessageType.text:
        return Text(
          message.content,
          style: TextStyle(
            color: message.isSent ? Colors.white : Colors.black87,
            fontSize: 16,
          ),
        );

      case MessageType.image:
        return _buildImageMessage(context);

      case MessageType.video:
        return _buildVideoMessage(context, videoController);

      case MessageType.file:
        return _buildFileMessage();
    }
  }

  Widget _buildImageMessage(BuildContext context) {
    final file = File(message.content);
    if (!file.existsSync()) {
      return const Icon(Icons.broken_image, size: 50);
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (ctx) => Scaffold(
              appBar: AppBar(title: const Text('Image')),
              body: Center(
                child: Image.file(file),
              ),
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          file,
          fit: BoxFit.cover,
          width: 200,
          height: 200,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.broken_image, size: 50);
          },
        ),
      ),
    );
  }

  Widget _buildVideoMessage(BuildContext context, VideoController videoController) {
    final file = File(message.content);
    if (!file.existsSync()) {
      return const Icon(Icons.video_library, size: 50);
    }

    return Obx(() {
      final isInitialized = videoController.isInitialized(message.content);
      final controller = videoController.getController(message.content);

      if (!isInitialized || controller == null) {
        return Container(
          width: 200,
          height: 150,
          color: Colors.black,
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => Scaffold(
                appBar: AppBar(title: const Text('Video')),
                body: Center(
                  child: controller.value.isInitialized
                      ? AspectRatio(
                          aspectRatio: controller.value.aspectRatio,
                          child: video_player.VideoPlayer(controller),
                        )
                      : const CircularProgressIndicator(),
                ),
                floatingActionButton: FloatingActionButton(
                  onPressed: () {
                    videoController.togglePlayPause(message.content);
                  },
                  child: Obx(() {
                    final ctrl = videoController.getController(message.content);
                    return Icon(
                      ctrl?.value.isPlaying == true
                          ? Icons.pause
                          : Icons.play_arrow,
                    );
                  }),
                ),
              ),
            ),
          );
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: video_player.VideoPlayer(controller),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 50,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFileMessage() {
    final FileService fileService = FileService();
    final fileName = fileService.getFileName(message.content);
    final extension = fileService.getFileExtension(message.content);

    IconData fileIcon;
    Color iconColor;
    switch (extension) {
      case '.pdf':
        fileIcon = Icons.picture_as_pdf;
        iconColor = Colors.red;
        break;
      case '.doc':
      case '.docx':
        fileIcon = Icons.description;
        iconColor = Colors.blue;
        break;
      case '.xls':
      case '.xlsx':
        fileIcon = Icons.table_chart;
        iconColor = Colors.green;
        break;
      default:
        fileIcon = Icons.insert_drive_file;
        iconColor = Colors.white;
    }

    String displayName = fileName;
    if (fileName.contains(' B-')) {
      final parts = fileName.split(' B-');
      if (parts.length > 1) {

        displayName = parts[0];
      }
    }

    





    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(fileIcon, size: 40, color: iconColor),
        const SizedBox(width: 12),

        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
Text(
                displayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w100,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),





              if (fileName.contains(' B-')) ...[
                const SizedBox(height: 2),
                Text(
                  fileName.split(' B-').last.split('.').first,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}


