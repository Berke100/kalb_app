import 'package:flutter/material.dart';

class ChatPage extends StatelessWidget {
  final String receiverId; // ✅ Eksik olan parametre eklendi
  final String receiverName;
  final String jobTitle;

  const ChatPage({
    super.key,
    required this.receiverId, // ✅ Constructor'a eklendi
    required this.receiverName,
    required this.jobTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              receiverName.toUpperCase(),
              style: const TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: -0.2),
            ),
            const Text(
              "Çevrimiçi",
              style: TextStyle(color: Colors.green, fontSize: 9, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: Colors.black, size: 20),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: Column(
        children: [
          // 1. İŞ BİLGİ BARI (Context Bar)
          _buildJobContextBar(),

          // 2. MESAJ LİSTESİ
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              itemCount: 4, // Firebase entegrasyonu Kağan tarafından yapılacak
              itemBuilder: (context, index) => _buildMessageBubble(index % 2 == 0),
            ),
          ),

          // 3. HIZLI YANITLAR
          _buildQuickActions(),

          // 4. MESAJ GİRİŞ ALANI
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildJobContextBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          const Icon(Icons.work_outline_rounded, size: 14, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "İLGİLİ İLAN: ${jobTitle.toUpperCase()}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.black54, letterSpacing: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isMe ? Colors.black : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
        ),
        child: Text(
          isMe ? "Merhaba, yarın saat 09:00'da uygun musun?" : "Evet, o saatte orada olabilirim.",
          style: TextStyle(
            color: isMe ? Colors.white : Colors.black,
            fontSize: 13,
            height: 1.5,
            fontWeight: isMe ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildActionChip("📍 Konum Paylaş"),
          _buildActionChip("⏰ Saat Kaçta?"),
          _buildActionChip("✅ İşi Onayla"),
        ],
      ),
    );
  }

  Widget _buildActionChip(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
        backgroundColor: Colors.white,
        side: BorderSide(color: Colors.grey.shade200, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onPressed: () {},
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF0F0F0)),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: "Mesajınızı yazın...",
                  hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {},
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
}