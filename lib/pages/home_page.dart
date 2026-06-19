import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/theme.dart';
import 'detect_page.dart';
import 'history_page.dart';
import 'education_page.dart'; // Import halaman edukasi baru Anda
import 'profile_page.dart';   // Import halaman profil baru Anda

class HomePage extends StatefulWidget {
  final GoogleSignInAccount? user;
  final GoogleSignIn? googleSignIn;
  const HomePage({super.key, this.user, this.googleSignIn});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  DetectPage(user: widget.user!),
                  HistoryPage(user: widget.user!),
                  const EducationPage(), // Halaman Edukasi Baru
                  ProfilePage(user: widget.user!), // Halaman Profil Baru yang dipindah ke bawah
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      color: AppColors.surface,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.eco_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'PadiCare AI',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          // ICON INFO UNTUK PETUNJUK BANTUAN DETEKSI
          _currentIndex == 3
              ?
              IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Keluar'),
                  content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await widget.googleSignIn?.signOut();
                        if (mounted) {
                          Navigator.of(context).pop(); // Tutup dialog
                          Navigator.of(context).pushReplacementNamed('/login'); // Kembali ke halaman login
                        }
                      },
                      child: const Text('Keluar'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.danger,
              size: 24,
            ),
            splashRadius: 22,
          ):
          IconButton(
            onPressed: _showHelpGuideSheet,
            icon: const Icon(
              Icons.info_outline_rounded,
              color: AppColors.primary,
              size: 24,
            ),
            splashRadius: 22,
          ),
        ],
      ),
    );
  }

  // MODAL BOTTOM SHEET BARU UNTUK PANDUAN CARA DETEKSI YANG BENAR
  void _showHelpGuideSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.85,
        minChildSize: 0.5,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Petunjuk Deteksi Benar',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ikuti panduan berikut agar hasil analisis AI memiliki akurasi yang tinggi.',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                      const Divider(height: 24),
                      
                      // Poin 1: Jarak Kamera
                      _buildGuideItem(
                        icon: Icons.center_focus_strong_rounded,
                        color: Colors.blue,
                        title: 'Fokus & Jarak Dekat',
                        description: 'Ambil foto daun padi dari jarak dekat (sekitar 15-25 cm). Pastikan bagian bercak penyakit terlihat jelas dan tidak buram.',
                      ),
                      
                      // Poin 2: Pencahayaan
                      _buildGuideItem(
                        icon: Icons.wb_sunny_rounded,
                        color: Colors.amber,
                        title: 'Pencahayaan Cukup',
                        description: 'Hindari mengambil foto di tempat yang terlalu gelap atau terkena pantulan cahaya matahari langsung yang terlalu silau.',
                      ),
                      
                      // Poin 3: Satu Objek Utama
                      _buildGuideItem(
                        icon: Icons.filter_center_focus_rounded,
                        color: AppColors.primary,
                        title: 'Satu Gejala Per Foto',
                        description: 'Usahakan objek utama dalam frame adalah daun atau bagian batang padi yang mengalami gejala penyakit, bukan pemandangan sawah secara luas.',
                      ),

                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.security_rounded, color: AppColors.primary, size: 20),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Data lokasi GPS akan otomatis direkam saat pengujian untuk keperluan pemetaan area lahan.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuideItem({
    required IconData icon,
    required Color color,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            children: [
              _buildNavItem(
                0,
                Icons.biotech_rounded,
                Icons.biotech_outlined,
                'Deteksi',
              ),
              _buildNavItem(
                1,
                Icons.history_rounded,
                Icons.history_outlined,
                'Riwayat',
              ),
              _buildNavItem(
                2,
                Icons.auto_stories_rounded,
                Icons.auto_stories_outlined,
                'Edukasi',
              ),
              _buildNavItem(
                3,
                Icons.person_rounded,
                Icons.person_outline_rounded,
                'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
    String label,
  ) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? activeIcon : inactiveIcon,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}