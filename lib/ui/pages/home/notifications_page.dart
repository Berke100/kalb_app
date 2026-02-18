import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/kalb_empty_state.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch yerine read kullanıyoruz çünkü sadece ID'ye ihtiyacımız var, sayfanın sürekli yeniden çizilmesine gerek yok.
    final auth = context.read<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "BİLDİRİMLER", 
          style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2.0)
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(auth.userId)
            .collection('notifications')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const KalbEmptyState(
              title: "BİLDİRİM YOK",
              subtitle: "Yeni bir gelişme olduğunda burada görünecek.",
              icon: Icons.notifications_none_rounded,
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String docId = docs[index].id;
              return _buildNotificationItem(context, data, docId, auth.userId!);
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationItem(BuildContext context, Map<String, dynamic> data, String docId, String userId) {
    final bool isRead = data['isRead'] ?? false;
    final String type = data['type'] ?? 'general';
    
    IconData iconData;
    Color statusColor;

    switch (type) {
      case 'payment':
        iconData = Icons.account_balance_wallet_rounded;
        statusColor = Colors.green.shade600;
        break;
      case 'application':
        iconData = Icons.assignment_ind_rounded;
        statusColor = Colors.blue.shade600;
        break;
      case 'system':
        iconData = Icons.verified_user_rounded;
        statusColor = Colors.orange.shade700;
        break;
      default:
        iconData = Icons.notifications_active_rounded;
        statusColor = Colors.black;
    }

    return InkWell(
      onTap: () async {
        // Bildirimi okundu olarak işaretle
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('notifications')
            .doc(docId)
            .update({'isRead': true});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isRead ? Colors.transparent : statusColor.withOpacity(0.02),
          // Okunmamış bildirimlerde sol tarafta renkli bir çizgi gösteriyoruz
          border: Border(left: BorderSide(color: isRead ? Colors.transparent : statusColor, width: 4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: isRead ? Colors.grey.shade100 : statusColor.withOpacity(0.1),
              radius: 24,
              child: Icon(iconData, color: isRead ? Colors.black26 : statusColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        data['title']?.toUpperCase() ?? "BİLDİRİM",
                        style: TextStyle(
                          fontWeight: isRead ? FontWeight.bold : FontWeight.w900, 
                          fontSize: 11, 
                          letterSpacing: 0.5,
                          color: isRead ? Colors.grey : Colors.black
                        ),
                      ),
                      Text(
                        _formatTimestamp(data['timestamp']),
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data['body'] ?? "",
                    style: TextStyle(
                      color: isRead ? Colors.grey.shade600 : Colors.black87, 
                      fontSize: 13, 
                      height: 1.4,
                      fontWeight: isRead ? FontWeight.normal : FontWeight.w500
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return "";
    DateTime date = (timestamp as Timestamp).toDate();
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) return "${difference.inMinutes} dk";
    if (difference.inHours < 24) return "${difference.inHours} sa";
    return "${date.day}/${date.month}";
  }
}