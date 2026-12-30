import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/dirosah_colors.dart';
import '../../core/state/dirosah_state.dart';
import '../../core/widgets/gold_badge.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = DirosahState();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: DirosahColors.ivoryBg,
          appBar: AppBar(
            backgroundColor: DirosahColors.ivoryBg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              'Profil & Pengaturan Hisab',
              style: TextStyle(
                color: DirosahColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 19,
                letterSpacing: -0.3,
              ),
            ),
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 115),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Kartu Profil Pengguna
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: DirosahColors.cardBg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: DirosahColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: DirosahColors.greenHeroGradient,
                              border: Border.all(
                                color: DirosahColors.goldAccent,
                                width: 2.2,
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'AM',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: DirosahColors.goldAccent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.userName,
                                  style: const TextStyle(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w800,
                                    color: DirosahColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${state.currentCity.fullName} (${state.currentCity.timezoneCode})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: DirosahColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                const GoldBadge(
                                  text: 'SAHABAT DIROSAH',
                                  icon: Icons.verified_rounded,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: DirosahColors.borderLight),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildProfileStat(
                            '${state.streakDays} Hari',
                            'Istiqomah',
                          ),
                          _buildProfileStat(
                            '${state.totalDailyDhikr}',
                            'Dzikir Hari Ini',
                          ),
                          _buildProfileStat(
                            'Juz ${state.quranJuzCompleted}',
                            'Tilawah Qur\'an',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Pengaturan Hisab & Waktu Sholat
                const Text(
                  'METODE HISAB & WAKTU SHOLAT',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: DirosahColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Material(
                  color: DirosahColors.cardBg,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: DirosahColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.calculate_outlined,
                          color: DirosahColors.primaryGreen,
                        ),
                        title: const Text(
                          'Standar Perhitungan Hisab',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          state.calculationMethod,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _showCalculationMethodDialog(context, state);
                        },
                      ),
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: const Icon(
                          Icons.balance_rounded,
                          color: DirosahColors.primaryGreen,
                        ),
                        title: const Text(
                          'Madzhab Waktu Ashar',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          state.juristicMethod,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _showJuristicMethodDialog(context, state);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Pengaturan Notifikasi Adzan & Imsak
                const Text(
                  'NOTIFIKASI ADZAN & PENGINGAT',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: DirosahColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Material(
                  color: DirosahColors.cardBg,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: DirosahColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text(
                          'Kumandang Adzan Otomatis',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          'Suara: ${state.selectedMuadzin}',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        value: state.athanNotificationEnabled,
                        activeThumbColor: DirosahColors.primaryGreen,
                        onChanged: (val) {
                          HapticFeedback.selectionClick();
                          state.setAthanNotification(val);
                        },
                      ),
                      const Divider(height: 1, indent: 16),
                      SwitchListTile(
                        title: const Text(
                          'Peringatan Waktu Imsak',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: const Text(
                          'Pengingat 10 menit sebelum adzan Subuh',
                          style: TextStyle(fontSize: 11.5),
                        ),
                        value: state.imsakAlertEnabled,
                        activeThumbColor: DirosahColors.primaryGreen,
                        onChanged: (val) {
                          HapticFeedback.selectionClick();
                          state.setImsakAlert(val);
                        },
                      ),
                      const Divider(height: 1, indent: 16),
                      SwitchListTile(
                        title: const Text(
                          'Alarm Bangun Tahajjud & Sahur',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: const Text(
                          'Berbunyi pukul 03:15 dini hari',
                          style: TextStyle(fontSize: 11.5),
                        ),
                        value: state.suhoorNotificationEnabled,
                        activeThumbColor: DirosahColors.primaryGreen,
                        onChanged: (val) {
                          HapticFeedback.selectionClick();
                          state.setSuhoorNotification(val);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 4. Informasi Aplikasi
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: DirosahColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.mosque_rounded,
                            size: 18,
                            color: DirosahColors.primaryGreen,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Dirosah • Pendamping Ibadah Muslim Indonesia',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: DirosahColors.primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Versi 1.2.0 • Dilengkapi perhitungan astronomi Kemenag RI (Subuh 20°, Isya 18°, Ihtiyat +2 menit) dan tipografi mushaf Amiri.',
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          color: DirosahColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileStat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: DirosahColors.primaryGreen,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: DirosahColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showCalculationMethodDialog(BuildContext context, DirosahState state) {
    final methods = [
      {
        'name': 'Kemenag RI (Standar Indonesia)',
        'sub': 'Subuh 20° • Isya 18° • Ihtiyat +2 menit',
      },
      {
        'name': 'MUIS (Majelis Ugama Islam Singapura)',
        'sub': 'Subuh 20° • Isya 18° • Standar MABIMS Asia Tenggara',
      },
      {
        'name': 'Ummul Qura (Makkah Al-Mukarramah)',
        'sub': 'Subuh 18.5° • Isya 90 menit setelah Maghrib',
      },
      {
        'name': 'Muslim World League (MWL)',
        'sub': 'Subuh 18° • Isya 17° • Standar Internasional',
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: DirosahColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: DirosahColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pilih Metode Perhitungan Hisab',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: DirosahColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ...methods.map((m) {
                final isSelected = state.calculationMethod == m['name'];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    m['name']!,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    m['sub']!,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: DirosahColors.primaryGreen,
                        )
                      : null,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    state.setCalculationMethod(m['name']!);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showJuristicMethodDialog(BuildContext context, DirosahState state) {
    final juristics = [
      {
        'name': 'Syafi\'i, Maliki, Hanbali (Jumhur)',
        'sub': 'Standar mayoritas Muslim di Indonesia (Bayangan 1x benda)',
      },
      {
        'name': 'Hanafi',
        'sub': 'Waktu Ashar masuk ketika bayangan 2x panjang benda',
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: DirosahColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: DirosahColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pilih Madzhab Penentuan Waktu Ashar',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: DirosahColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ...juristics.map((j) {
                final isSelected = state.juristicMethod == j['name'];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    j['name']!,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    j['sub']!,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: DirosahColors.primaryGreen,
                        )
                      : null,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    state.setJuristicMethod(j['name']!);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
