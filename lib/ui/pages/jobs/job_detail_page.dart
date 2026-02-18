import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../models/job.dart';
import '../../../providers/application_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/kalb_dialog.dart';
import '../chat/chat_detail_page.dart';

class JobDetailPage extends StatefulWidget {
  final Job job;
  const JobDetailPage({super.key, required this.job});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  bool _isApplied = false;
  bool _isChecking = true;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final userId = context.read<AuthProvider>().userId;
    if (userId != null) {
      final appProvider = context.read<ApplicationProvider>();
      // ✅ Provider'daki kontrol metodu çağrılıyor
      final status = await appProvider.hasUserApplied(widget.job.id, userId);
      if (mounted) {
        setState(() {
          _isApplied = status;
          _isChecking = false;
        });
      }
    }
  }

  void _shareJob() {
    final String shareText = 
      "KALB üzerinden yeni bir iş ilanı: ${widget.job.title}\nÜcret: ₺${widget.job.wage}\n\nDetaylar için KALB uygulamasını incele!";
    
    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("İlan bağlantısı kopyalandı!"),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border_rounded, 
              color: _isFavorite ? Colors.red : Colors.black,
              size: 22,
            ),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.black, size: 22),
            onPressed: _shareJob,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.job.title.toUpperCase(),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "₺${widget.job.wage}",
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTags(),
                  const SizedBox(height: 32),
                  const Text("KONUM", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: Colors.grey)),
                  const SizedBox(height: 12),
                  _buildStaticMap(),
                  const SizedBox(height: 32),
                  const Text("İŞ AÇIKLAMASI", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: Colors.grey)),
                  const SizedBox(height: 16),
                  Text(
                    widget.job.description,
                    style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 40),
                  _buildEmployerCard(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          _buildApplyButton(context),
        ],
      ),
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: 8,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(6)),
          child: Text(
            widget.job.type.toUpperCase(), 
            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
          child: Text(
            widget.job.category.toUpperCase(), 
            style: const TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.w900)
          ),
        ),
      ],
    );
  }

  Widget _buildStaticMap() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: LatLng(widget.job.latitude, widget.job.longitude), 
            zoom: 14
          ),
          markers: {
            Marker(
              markerId: const MarkerId("job_loc"), 
              position: LatLng(widget.job.latitude, widget.job.longitude)
            )
          },
          liteModeEnabled: true, // ✅ Performans için Lite Mode
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
        ),
      ),
    );
  }

  Widget _buildEmployerCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.black,
            radius: 24,
            child: Text(
              widget.job.employerName[0].toUpperCase(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.job.employerName.toUpperCase(), 
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: -0.2),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(Icons.verified_user_rounded, color: Colors.blue, size: 12),
                    SizedBox(width: 4),
                    Text("ONAYLI İŞVEREN", style: TextStyle(color: Colors.blue, fontSize: 9, fontWeight: FontWeight.w900)),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => ChatDetailPage(
                  receiverId: widget.job.employerId, 
                  receiverName: widget.job.employerName, 
                  jobTitle: widget.job.title
                )
              ));
            }, 
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 22, color: Colors.black)
          ),
        ],
      ),
    );
  }

  Widget _buildApplyButton(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isUserVerified = auth.userModel?.isVerified ?? false; 

    Color btnColor = Colors.black;
    String btnText = "ŞİMDİ BAŞVUR";

    if (_isChecking) {
      btnText = "KONTROL EDİLİYOR...";
      btnColor = Colors.grey;
    } else if (_isApplied) {
      btnText = "BAŞVURU YAPILDI";
      btnColor = Colors.grey.shade400;
    } else if (!isUserVerified) {
      btnText = "HESABINI DOĞRULA";
      btnColor = Colors.orange.shade900;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: ElevatedButton(
        onPressed: (_isApplied || _isChecking) 
            ? null 
            : () async {
                if (!isUserVerified) {
                  KalbDialog.show(
                    context: context,
                    title: "DOĞRULAMA GEREKLİ",
                    message: "İş başvurusu yapabilmek için önce profilinden hesabını doğrulamalısın.",
                  );
                  return;
                }

                try {
                  await context.read<ApplicationProvider>().applyToJob(
                    widget.job, 
                    auth.userId!, 
                    auth.userName ?? "Öğrenci"
                  );
                  if (mounted) {
                    setState(() => _isApplied = true);
                    KalbDialog.show(
                      context: context,
                      title: "TEBRİKLER",
                      message: "Başvurunuz işverene iletildi.",
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e")));
                  }
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: btnColor,
          minimumSize: const Size(double.infinity, 58),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Text(
          btnText, 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1)
        ),
      ),
    );
  }
}