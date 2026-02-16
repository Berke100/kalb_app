import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; 
import '../../../models/chat_message.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/auth_provider.dart';

class ChatDetailPage extends StatelessWidget {
  final String receiverId;
  final String receiverName; // ✅ HATA ÇÖZÜLDÜ: Eksik olan parametre eklendi
  final String jobTitle;

  const ChatDetailPage({
    super.key, 
    required this.receiverId, 
    required this.receiverName, // ✅ HATA ÇÖZÜLDÜ: Constructor güncellendi
    required this.jobTitle
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final TextEditingController messageController = TextEditingController();

    // Sohbet ID oluşturma (Alfabetik sıralama ile benzersiz ID)
    final List<String> ids = [auth.userId!, receiverId];
    ids.sort();
    final String chatId = ids.join("_");

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              receiverName.toUpperCase(), // ✅ Başlıkta artık kişinin ismi yazıyor
              style: const TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: -0.2)
            ),
            const SizedBox(height: 2),
            Text(
              jobTitle, 
              style: TextStyle(color: Colors.grey.shade500, fontSize: 10, fontWeight: FontWeight.bold)
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18), 
          onPressed: () => Navigator.pop(context)
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: chatProvider.getMessages(chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
                }
                
                final messages = snapshot.data ?? [];
                
                if (messages.isEmpty) {
                  return _buildFirstMessagePrompt();
                }

                return ListView.builder(
                  reverse: true, // Mesajlar aşağıdan yukarı akar
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    bool isMe = msg.senderId == auth.userId;
                    return _buildMessageBubble(msg, isMe);
                  },
                );
              },
            ),
          ),
          _buildInputArea(chatProvider, chatId, auth.userId!, messageController),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 260),
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isMe ? Colors.black : const Color(0xFFF9F9F9),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 16),
              ),
              border: isMe ? null : Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: Text(
              msg.text, 
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black, 
                fontSize: 14, 
                height: 1.4,
                fontWeight: FontWeight.w500
              )
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 4, right: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(msg.createdAt),
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 9, fontWeight: FontWeight.bold),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.done_all_rounded, size: 13, color: Colors.blue.shade400),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(ChatProvider cp, String chatId, String uid, TextEditingController ctrl) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              style: const TextStyle(fontSize: 14),
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: "Mesajınızı yazın...",
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                filled: true,
                fillColor: const Color(0xFFF9F9F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24), 
                  borderSide: BorderSide.none
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              if (ctrl.text.trim().isNotEmpty) {
                cp.sendMessage(chatId, uid, ctrl.text.trim());
                ctrl.clear();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFirstMessagePrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline_rounded, size: 48, color: Colors.grey.shade100),
          const SizedBox(height: 16),
          Text(
            "SOHBETİ BAŞLATIN",
            style: TextStyle(color: Colors.grey.shade400, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
          ),
        ],
      ),
    );
  }
}