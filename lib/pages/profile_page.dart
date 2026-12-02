import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/theme.dart';
import '../services/services.dart';
import '../services/location_service.dart';
import '../widgets/app_button.dart';

class ProfilePage extends StatefulWidget {
  final GoogleSignInAccount user;
  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ApiService _apiService = ApiService();
  final TextEditingController _alamatController = TextEditingController();

  double? _latitude;
  double? _longitude;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // 1. OTOMATISASI SAAT LOAD AWAL DARI BACKEND API
  Future<void> _loadProfile() async {
    try {
      final profile = await _apiService.getProfile(widget.user.id);
      _latitude = profile.latitude;
      _longitude = profile.longitude;

      // Jika di database koordinat sudah ada, otomatis konversi ke teks lengkap
      if (_latitude != null && _longitude != null) {
        final alamatLengkap = await LocationService.getAddressFromCoordinates(
          _latitude!,
          _longitude!,
        );
        if (alamatLengkap != null && alamatLengkap.isNotEmpty) {
          _alamatController.text = alamatLengkap;
        } else {
          _alamatController.text = profile.alamat ?? '';
        }
      } else {
        _alamatController.text = profile.alamat ?? '';
      }
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    }
    if (mounted) setState(() => _isLoading = false);
  }

  // 2. OTOMATISASI SAAT TOMBOL GPS DITEKAN
  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      // Memanggil fungsi geocoding Anda (Dari Jalan, Desa, Kec, Kab, hingga Provinsi)
      final alamatLengkap = await LocationService.getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (alamatLengkap != null) {
        setState(() {
          _alamatController.text = alamatLengkap; // Otomatis mengisi TextField
        });
      }
    } else {
      _showMessage(
        'Gagal mengambil lokasi. Pastikan GPS aktif & izin diberikan.',
      );
    }
    if (mounted) setState(() => _isLocating = false);
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    try {
      await _apiService.updateProfile(
        googleId: widget.user.id,
        alamat: _alamatController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
      );
      if (mounted) _showMessage('Profil berhasil disimpan');
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profil & Informasi',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kelola data lahan dan informasi akun Anda secara berkala.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),

          // Kartu Identitas User Google
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primarySurface,
                      width: 3,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: widget.user.photoUrl != null
                        ? Image.network(
                            widget.user.photoUrl!,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 64,
                            height: 64,
                            color: AppColors.primarySurface,
                            child: const Icon(
                              Icons.person,
                              size: 32,
                              color: AppColors.primary,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.displayName ?? 'Nama Pengguna',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.user.email,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Bagian Alamat Lahan (Dihubungkan dengan geocoder otomatis)
          const Text(
            'Alamat Koordinat Lahan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          TextField(
            controller: _alamatController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Mencari alamat lokasi lahan...',
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.all(16),
              suffixIcon: _alamatController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      color: AppColors.textSecondary,
                      onPressed: () =>
                          setState(() => _alamatController.clear()),
                    )
                  : null,
            ),
            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
            onChanged: (_) => setState(() {}),
          ),

          const SizedBox(height: 10),

          AppButton(
            label: _isLocating
                ? 'Mengambil lokasi...'
                : 'Isi Otomatis dari GPS',
            icon: Icons.my_location_rounded,
            variant: AppButtonVariant.outline,
            onPressed: _isLocating ? () {} : _getCurrentLocation,
          ),

          const SizedBox(height: 12),

          AppButton(
            label: _isSaving ? 'Menyimpan...' : 'Simpan Profil',
            icon: Icons.save_rounded,
            variant: AppButtonVariant.accent,
            onPressed: _isSaving ? () {} : _saveProfile,
          ),

          const SizedBox(height: 28),

          // Kartu Informasi Hibah Penelitian (Hardcoded formal)
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.95, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            builder: (context, scaleValue, child) {
              return Transform.scale(scale: scaleValue, child: child);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primarySurface, Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.assignment_turned_in_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hibah Penelitian',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              'Hibah Penelitian DIKTI v1.0',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Deskripsi Proyek:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Sistem ini dikembangkan sebagai luaran program Hibah Penelitian DIKTI (Kementerian Pendidikan Tinggi) berbasis teknologi deteksi dini penyakit tanaman padi. Memanfaatkan arsitektur Deep Learning CNN untuk membantu meningkatkan produktivitas serta optimalisasi ketahanan pertanian pangan lokal. Informasi terverifikasi dari jurnal ilmiah dan hasil penelitian lapangan.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
