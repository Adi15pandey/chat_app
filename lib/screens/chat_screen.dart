import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/chat_controller.dart';
import '../widgets/message_bubble.dart';
import '../widgets/media_picker_bottom_sheet.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChatController controller = Get.put(ChatController());
    final TextEditingController textController = TextEditingController();
    final RxBool hasText = false.obs;
    
  
    textController.addListener(() {
      hasText.value = textController.text.trim().isNotEmpty;
    });

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(context, controller),
      body: Column(
        children: [
          _buildEncryptionNotice(),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black,
              ),
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  );
                }
                if (controller.messages.isEmpty) {
                  return Center(
                    child: Text(
                      'No messages yet Please message to start the convo.\nStart a conv0!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade400),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) {
                    final message = controller.messages[index];
                    final showDateSeparator = index == 0 ||
                        _isDifferentDay(
                          controller.messages[index - 1].timestamp,
                          message.timestamp,
                        );
                    
                    return Column(
                      children: [
                        if (showDateSeparator) _buildDateSeparator(message.timestamp),
                        MessageBubble(message: message),
                      ],
                    );
                  },
                );
              }),
            ),
          ),
          _buildMessageInput(context, controller, textController, hasText),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ChatController controller) {
    return AppBar(
      backgroundColor: Colors.grey.shade900,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.grey.shade700,
            child: const Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'chat screen ',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  'Last seen ',
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.call, color: Colors.white),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.video_call, color: Colors.white),
          onPressed: () {},
        ),
        PopupMenuButton(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          color: Colors.grey.shade800,
          itemBuilder: (context) => [
            PopupMenuItem(
              child: const Text('Clear Chat', style: TextStyle(color: Colors.white)),
              onTap: () {
                Future.delayed(
                  const Duration(milliseconds: 100),
                  () {
                    if (context.mounted) {
                      _showClearChatDialog(context, controller);
                    }
                  },
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEncryptionNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.grey.shade900,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock, size: 14, color: Colors.grey.shade400),
          const SizedBox(width: 8),
          Text(
            'Messages and calls are end-to-end encrypted',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSeparator(DateTime date) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.grey.shade700)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              DateFormat('EEE, d MMM').format(date),
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(child: Divider(color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  bool _isDifferentDay(DateTime date1, DateTime date2) {
    return date1.year != date2.year ||
        date1.month != date2.month ||
        date1.day != date2.day;
  }


  Widget _buildMessageInput(
    BuildContext context,
    ChatController controller,
    TextEditingController textController,
    RxBool hasText,
  ) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.attach_file, color: Colors.white70),
              onPressed: () => _showMediaPicker(context, controller),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade800,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: textController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Type here.',
                    hintStyle: TextStyle(color: Colors.grey.shade500),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (text) {
                    if (text.trim().isNotEmpty) {
                      controller.sendTextMessage(text);
                      textController.clear();
                    }
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.camera_alt, color: Colors.white),
              onPressed: () => _showMediaPicker(context, controller),
            ),
            Obx(() => IconButton(
              icon: Icon(
                hasText.value ? Icons.send : Icons.mic,
                color: Colors.white70,
              ),
              onPressed: hasText.value
                  ? () {
                      if (textController.text.trim().isNotEmpty) {
                        controller.sendTextMessage(textController.text);
                        textController.clear();
                      }
                    }
                  : () {},
            )),
          ],
        ),
      ),
    );
  }

  void _showMediaPicker(BuildContext context, ChatController controller) {
    showModalBottomSheet(
      context: context,
      builder: (context) => MediaPickerBottomSheet(
        onImageSelected: () {
          Navigator.pop(context);
          controller.sendImage();
        },
        onVideoSelected: () {
          Navigator.pop(context);
          controller.sendVideo();
        },
        onFileSelected: () {
          Navigator.pop(context);
          controller.sendFile();
        },
      ),
    );
  }

  void _showClearChatDialog(

    BuildContext context,
    ChatController controller,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat'),
        content: const Text('sure'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.clearChat();
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  
}


