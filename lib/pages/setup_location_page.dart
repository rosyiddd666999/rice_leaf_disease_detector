import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/theme.dart';
import '../services/services.dart';
import '../services/location_service.dart';
import '../widgets/app_button.dart';

class SetupLocationPage extends StatefulWidget {
  final GoogleSignInAccount user;
  final VoidCallback onDone;
  const SetupLocationPage({
    super.key,
    required this.user,
    required this.onDone,
  });

  @override
  State<SetupLocationPage> createState() => _SetupLocationPageState();
}

class _SetupLocationPageState extends State<SetupLocationPage> {
  final ApiService _apiService = ApiService();

  double? _latitude;
  double? _longitude;
  String? _alamat;
  bool _isLocating = false;
  bool _isSaving = false;

  Future<void> _getLocation() async {
    setState(() => _isLocating = true);

    final position = await LocationService.getCurrentLocation();

    if (position == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengambil lokasi. Pastikan GPS aktif.'),
          ),
        );
      }
      setState(() => _isLocating = false);
      return;
    }

    // Reverse geocoding → nama alamat
    final alamat = await LocationService.getAddressFromCoordinates(
      position.latitude,
      position.longitude,
    );

    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
      _alamat =
          alamat ??
          '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      _isLocating = false;
    });
  }

  Future<void> _saveAndContinue() async {
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ambil lokasi dulu sebelum melanjutkan')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _apiService.updateProfile(
        googleId: widget.user.id,
        alamat: _alamat,
        latitude: _latitude,
        longitude: _longitude,
      );
      if (!mounted) return;
      setState(() => _isSaving = false);
      widget.onDone();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(flex: 1),

              // Icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Atur Lokasi Lahan',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Lokasi digunakan untuk memetakan sebaran penyakit padi di daerahmu. Kamu bisa ubah kapan saja di halaman Profil.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),

              const Spacer(flex: 2),

              // Location result box
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _latitude != null
                      ? AppColors.primary.withValues(alpha: 0.06)
                      : AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _latitude != null
                        ? AppColors.primary.withValues(alpha: 0.3)
                        : Colors.transparent,
                  ),
                ),
                child: _isLocating
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Mengambil lokasi GPS...',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      )
                    : _latitude != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Lokasi berhasil diambil',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (_alamat != null)
                            Text(
                              _alamat!,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                                height: 1.5,
                              ),
                            ),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_off_rounded,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Lokasi belum diambil',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
              ),

              const SizedBox(height: 16),

              // Get location button
              AppButton(
                label: _latitude != null
                    ? 'Ambil Ulang Lokasi'
                    : 'Ambil Lokasi Sekarang',
                icon: Icons.my_location_rounded,
                variant: AppButtonVariant.outline,
                onPressed: _isLocating ? () {} : _getLocation,
              ),

              const Spacer(flex: 2),

              // Save button
              AppButton(
                label: _isSaving ? 'Menyimpan...' : 'Lanjut ke Aplikasi',
                icon: Icons.arrow_forward_rounded,
                variant: AppButtonVariant.accent,
                onPressed: _isSaving ? () {} : _saveAndContinue,
              ),

              // Skip button
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: widget.onDone,
                  child: const Text(
                    'Lewati untuk sekarang',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
