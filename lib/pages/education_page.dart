import 'package:flutter/material.dart';
import '../core/theme.dart';

class EducationPage extends StatefulWidget {
  const EducationPage({super.key});

  @override
  State<EducationPage> createState() => _EducationPageState();
}

class _EducationPageState extends State<EducationPage> {
  // Menyimpan status index mana yang sedang dibuka (null jika semua tertutup)
  int? _expandedIndex;

  final List<Map<String, dynamic>> _stages = [
    {
      'title': 'Fase Benih (Seedling Stage)',
      'subtitle': 'Masa Penyiapan & Perkecambahan',
      'duration': '0 - 14 Hari',
      'icon': Icons.spa_rounded,
      'color': Colors.amber,
      'tips': [
        'Pilih benih unggul bermutu yang tahan terhadap hama utama.',
        'Lakukan perendaman benih dengan air bersih selama 24-48 jam.',
        'Perhatikan kelembapan media semai agar kecambah tumbuh seragam.',
      ],
    },
    {
      'title': 'Masa Muda (Vegetative Stage)',
      'subtitle': 'Pembentukan Anakan & Pertumbuhan Daun',
      'duration': '15 - 45 Hari',
      'icon': Icons.grass_rounded,
      'color': Colors.green,
      'tips': [
        'Lakukan pemupukan pertama (Urea/NPK) pada usia 7-10 hari setelah tanam.',
        'Jaga kondisi air macak-macak (tidak terlalu kering/tergenang dalam).',
        'Waspadai serangan awal hama ulat grayak dan penyakit blas daun.',
      ],
    },
    {
      'title': 'Masa Tengah (Generative Stage)',
      'subtitle': 'Fase Bunting hingga Keluar Malai',
      'duration': '46 - 85 Hari',
      'icon': Icons.eco_rounded,
      'color': Colors.lightGreen,
      'tips': [
        'Berikan pupuk susulan kaya Kalium (K) untuk mengoptimalkan pengisian bulir.',
        'Tinggi genangan air ditingkatkan sekitar 3-5 cm selama fase pembungaan.',
        'Monitoring ketat hama wereng cokelat dan walang sangit di pagi hari.',
      ],
    },
    {
      'title': 'Masa Mau Panen (Ripening Stage)',
      'subtitle': 'Pematangan Bulir Padi',
      'duration': '86 - 115 Hari',
      'icon': Icons.grain_rounded,
      'color': Colors.orange,
      'tips': [
        'Keringkan lahan sekitar 7-10 hari sebelum panen agar matang serempak.',
        'Padi siap panen jika 90-95% bulir sudah menguning secara merata.',
        'Hindari keterlambatan panen untuk mencegah rontoknya bulir di sawah.',
      ],
    },
    {
      'title': 'Pasca Panen',
      'subtitle': 'Pemanenan, Perontokan, & Pengeringan',
      'duration': 'Setelah Panen',
      'icon': Icons.inventory_2_rounded,
      'color': Colors.brown,
      'tips': [
        'Gunakan terpal saat perontokan agar tidak banyak gabah yang terbuang.',
        'Lakukan penjemuran gabah segera hingga kadar air mencapai 14% (standar simpan).',
        'Simpan gabah di tempat yang kering, bersih, dan terbebas dari hama gudang.',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: _stages.length,
        itemBuilder: (context, index) {
          final stage = _stages[index];
          final isExpanded = _expandedIndex == index;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isExpanded ? 0.08 : 0.03,
                  ),
                  blurRadius: isExpanded ? 14 : 8,
                  offset: Offset(0, isExpanded ? 4 : 2),
                ),
              ],
            ),
            child: Material(
              color: Colors
                  .transparent,
              borderRadius: BorderRadius.circular(
                16,
              ),
              clipBehavior: Clip.antiAlias,
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  key: ValueKey(index),
                  initiallyExpanded: isExpanded,
                  onExpansionChanged: (expanded) {
                    setState(() {
                      _expandedIndex = expanded ? index : null;
                    });
                  },
                  leading: AnimatedRotation(
                    turns: isExpanded ? 0.05 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: stage['color'].withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        stage['icon'],
                        color: stage['color'],
                        size: 24,
                      ),
                    ),
                  ),
                  title: Text(
                    stage['title'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    stage['subtitle'],
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      stage['duration'],
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(height: 1, color: Colors.grey[300]),
                          const SizedBox(height: 12),
                          const Row(
                            children: [
                              Icon(
                                Icons.tips_and_updates_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Tips Manajemen Kebun:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...List.generate(
                            stage['tips'].length,
                            (i) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${i + 1}. ',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      stage['tips'][i],
                                      style: const TextStyle(
                                        fontSize: 12,
                                        height: 1.5,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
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
          );
        },
      ),
    );
  }
}
