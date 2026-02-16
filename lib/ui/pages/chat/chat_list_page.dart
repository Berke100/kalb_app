import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import 'chat_page.dart'; 
import '../../widgets/kalb_empty_state.dart'; // ✅ Merkezi boş durum widget'ı

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("MESAJLARIM"),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade50, height: 1),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('chats')
            .where('participants', arrayContains: auth.userId)
            .orderBy('lastMessageTime', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            // ✅ YENİ: Merkezi KalbEmptyState widget'ı kullanıldı
            return const KalbEmptyState(
              title: "MESAJ KUTUSU BOŞ",
              subtitle: "İşverenlerle yapacağın tüm görüşmeler burada listelenecek.",
              icon: Icons.chat_bubble_outline_rounded,
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: docs.length,
            separatorBuilder: (context, index) => const Divider(height: 1, indent: 88, color: Color(0xFFFAFAFA)),
            itemBuilder: (context, index) {
              final chatData = docs[index].data() as Map<String, dynamic>;
              
              final List participants = chatData['participants'] ?? [];
              final String receiverId = participants.firstWhere(
                (id) => id != auth.userId, 
                orElse: () => ""
              );
              
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                leading: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F9F9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF0F0F0)),
                  ),
                  child: const Icon(Icons.person_outline_rounded, color: Colors.black, size: 24),
                ),
                title: Text(
                  (chatData['otherUserName'] ?? "KULLANICI").toString().toUpperCase(), 
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: -0.2)
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    Text(
                      "İş: ${chatData['jobTitle'] ?? 'Genel Sohbet'}", 
                      style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.2)
                    ),
                    const SizedBox(height: 4),
                    Text(
                      chatData['lastMessage'] ?? "Mesaj yok", 
                      maxLines: 1, 
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFFE0E0E0)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatPage(
                        receiverId: receiverId,
                        receiverName: chatData['otherUserName'] ?? "Sohbet",
                        jobTitle: chatData['jobTitle'] ?? "Genel Sohbet", 
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}