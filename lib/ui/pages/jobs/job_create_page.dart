import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart'; 
import '../../../providers/job_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/job.dart';

class JobCreatePage extends StatefulWidget {
  const JobCreatePage({super.key});

  @override
  State<JobCreatePage> createState() => _JobCreatePageState();
}

class _JobCreatePageState extends State<JobCreatePage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _wageController = TextEditingController();
  String _selectedType = "Saatlik"; 
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _wageController.dispose();
    super.dispose();
  }

  Future<Position?> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> _submitJob() async {
    if (_titleController.text.trim().isEmpty || _descriptionController.text.trim().isEmpty || _wageController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);
    try {
      Position? position = await _getCurrentLocation();
      if (position == null) {
        setState(() => _isLoading = false);
        return;
      }

      final auth = context.read<AuthProvider>();
      final newJob = Job(
        id: '', 
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        category: "Genel", 
        status: "active",
        wage: _wageController.text.trim(),
        latitude: position.latitude, 
        longitude: position.longitude,
        employerId: auth.userId ?? '',
        employerName: auth.userName ?? 'İşveren',
        createdAt: DateTime.now(),
      );

      await context.read<JobProvider>().addJob(newJob, auth.userId ?? '');
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("YENİ İLAN", style: TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.bold))),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.black))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildField("İş Başlığı", _titleController, Icons.title),
                const SizedBox(height: 16),
                _buildField("Ücret", _wageController, Icons.payments, isNumeric: true),
                const SizedBox(height: 16),
                _buildField("Açıklama", _descriptionController, Icons.description, maxLines: 5),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _submitJob,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, minimumSize: const Size(double.infinity, 56)),
                  child: const Text("YAYINLA", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildField(String hint, TextEditingController controller, IconData icon, {bool isNumeric = false, int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.black),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}