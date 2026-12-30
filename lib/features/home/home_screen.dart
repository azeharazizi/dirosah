import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/dirosah_colors.dart';
import '../../core/state/dirosah_state.dart';
import '../../core/widgets/gold_badge.dart';
import '../../core/widgets/islamic_ornament_painter.dart';

class HomeScreen extends StatelessWidget {
  final Function(int) onNavigateToTab;

  const HomeScreen({super.key, required this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final state = DirosahState();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: DirosahColors.ivoryBg,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 115),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header Sapaan & Pemilih Kota Indonesia
                  _buildHeader(context, state),
                  const SizedBox(height: 18),

                  // 2. Kartu Utama Waktu Sholat & Strip 5 Waktu (Gaya Sajda / Muslim Pro)
                  _buildLivePrayerBanner(context, state),
                  const SizedBox(height: 18),

                  // 3. Kartu Ayat Hari Ini & Tadabbur
                  _buildAyahCard(context, state),
                  const SizedBox(height: 24),

                  // 4. Pintasan Ibadah (Bento Grid)
                  _buildSectionHeader(
                    'PINTASAN IBADAH',
                    'Pendamping aktivitas harianmu',
                  ),
                  const SizedBox(height: 12),
                  _buildQuickAccessGrid(context, state),
                  const SizedBox(height: 24),

                  // 5. Tasbih & Dzikir Digital Interaktif
                  _buildSectionHeader(
                    'DZIKIR & TASBIH DIGITAL',
                    'Total hari ini: ${state.totalDailyDhikr} bacaan',
                  ),
                  const SizedBox(height: 12),
                  _buildDhikrCard(context, state),
                  const SizedBox(height: 24),

                  // 6. Doa Harian Pilihan
                  _buildSectionHeader(
                    'DOA PILIHAN HARI INI',
                    'Diamalkan setiap selesai sholat fardhu',
                  ),
                  const SizedBox(height: 12),
                  _buildDuaCard(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DirosahState state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Avatar dengan aksen lingkar emas tipis
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: DirosahColors.greenHeroGradient,
            border: Border.all(color: DirosahColors.goldAccent, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: DirosahColors.primaryGreen.withValues(alpha: 0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'AM',
              style: TextStyle(
                color: DirosahColors.goldAccent,
                fontWeight: FontWeight.w800,
                fontSize: 15,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Sapaan & Tanggal Hijriyah
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Assalamu\'alaikum, ${state.userName.split(' ').first}',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: DirosahColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                state.hijriDate,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: DirosahColors.textGold,
                ),
              ),
            ],
          ),
        ),

        // Chip Pilih Kota Indonesia (WIB / WITA / WIT)
        Material(
          color: DirosahColors.cardBg,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              _showCityPickerSheet(context, state);
            },
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: DirosahColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 14,
                    color: DirosahColors.primaryGreen,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    state.currentCity.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: DirosahColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: DirosahColors.lightGreen,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      state.currentCity.timezoneCode,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: DirosahColors.primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 15,
                    color: DirosahColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLivePrayerBanner(BuildContext context, DirosahState state) {
    final fardhuList = state.prayers.where((p) => p.isObligatory).toList();

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onNavigateToTab(1);
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: DirosahColors.greenHeroGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: DirosahColors.primaryGreen.withValues(alpha: 0.24),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: CustomPaint(
          painter: const RubElHizbWatermarkPainter(
            color: Color(0x1FD6B66C),
            centerAlignment: Alignment(0.88, -0.55),
            radius: 90,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Baris atas: Label & Metode Hisab
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: DirosahColors.goldAccent,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              'WAKTU SHOLAT BERIKUTNYA',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Imsak ${state.imsakTimeStr} ${state.currentCity.timezoneCode}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: DirosahColors.goldAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Nama Sholat & Hitung Mundur Real-time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${state.nextPrayerName} • ${state.nextPrayerTimeStr} ${state.currentCity.timezoneCode}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${state.currentCity.fullName} • Kemenag RI',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Pill Countdown Tabular Figures
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.24),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: DirosahColors.goldAccent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: DirosahColors.goldAccent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '-${state.nextPrayerCountdown}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Strip 5 Waktu Ringkas (Subuh, Dzuhur, Ashar, Maghrib, Isya)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: fardhuList.map((p) {
                      final isNext = p.name == state.nextPrayerName;
                      return Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: isNext
                                ? DirosahColors.goldAccent
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Column(
                            children: [
                              Text(
                                p.name,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: isNext
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isNext
                                      ? DirosahColors.darkForest
                                      : Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                p.timeString,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isNext
                                      ? DirosahColors.darkForest
                                      : Colors.white,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAyahCard(BuildContext context, DirosahState state) {
    final ayah = state.todayAyah;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DirosahColors.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DirosahColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Ayat Pilihan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: GoldBadge(
                  text: "AYAT PILIHAN HARI INI",
                  icon: Icons.auto_stories_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      state.nextCuratedAyah();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            size: 14,
                            color: DirosahColors.textSecondary,
                          ),
                          SizedBox(width: 3),
                          Text(
                            'Ganti Ayat',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: DirosahColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      state.toggleAyahBookmark();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        state.isAyahBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: state.isAyahBookmarked
                            ? DirosahColors.goldDark
                            : DirosahColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Teks Kaligrafi Arab dengan Font Amiri
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              ayah.arabicText,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontFamily: DirosahColors.fontArabic,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                height: 1.75,
                color: DirosahColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Transliterasi Latin
          Text(
            ayah.latinText,
            style: const TextStyle(
              fontSize: 12.5,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
              color: DirosahColors.textGold,
            ),
          ),
          const SizedBox(height: 6),

          // Terjemahan Kemenag RI
          Text(
            '"${ayah.translationId}"',
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: DirosahColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // Baris Bawah: Nama Surah & Tombol Tadabbur
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'QS. ${ayah.surahName}: ${ayah.ayahNumber}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: DirosahColors.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  state.toggleAyahReflection();
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 6.5),
                  decoration: BoxDecoration(
                    color: state.isAyahReflected
                        ? DirosahColors.primaryGreen
                        : DirosahColors.lightGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.spa_outlined,
                        size: 13.5,
                        color: state.isAyahReflected
                            ? Colors.white
                            : DirosahColors.primaryGreen,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        state.isAyahReflected
                            ? 'Tutup Tadabbur'
                            : 'Renungan Ayat',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: state.isAyahReflected
                              ? Colors.white
                              : DirosahColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Kotak Tadabbur (AnimatedSize)
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: state.isAyahReflected
                ? Container(
                    margin: const EdgeInsets.only(top: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: DirosahColors.cardSecondary,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: DirosahColors.goldAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TADABBUR HARIAN',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: DirosahColors.goldDark,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          ayah.reflectionSummary,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: DirosahColors.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: DirosahColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11.5,
            color: DirosahColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAccessGrid(BuildContext context, DirosahState state) {
    final umrahPercent = (state.umrahProgressPercentage * 100).round();
    final items = [
      {
        'title': 'Jadwal & Kiblat',
        'subtitle':
            'Kiblat ${state.qiblaHeading.toStringAsFixed(0)}° • ${state.currentCity.name}',
        'icon': Icons.explore_rounded,
        'tab': 1,
        'badge': 'Akurat',
      },
      {
        'title': 'Mutaba\'ah Harian',
        'subtitle':
            '${state.completedHabitsCount} dari ${state.habits.length} amalan selesai',
        'icon': Icons.task_alt_rounded,
        'tab': 2,
        'badge': '${state.streakDays} Hari',
      },
      {
        'title': 'Tabungan Umrah',
        'subtitle':
            '${DirosahColors.formatRupiah(state.umrahSaved, compact: true)} terkumpul',
        'icon': Icons.mosque_rounded,
        'tab': 3,
        'badge': '$umrahPercent%',
      },
      {
        'title': 'Imsakiyah & Puasa',
        'subtitle': 'Imsak ${state.imsakTimeStr} • Buka ${state.iftarTime}',
        'icon': Icons.nights_stay_rounded,
        'tab': 3,
        'badge': 'Ramadhan',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.32,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return Material(
          color: DirosahColors.cardBg,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onNavigateToTab(item['tab'] as int);
            },
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: DirosahColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: DirosahColors.lightGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          size: 18,
                          color: DirosahColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: DirosahColors.goldLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item['badge'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: DirosahColors.goldDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: DirosahColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item['subtitle'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: DirosahColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDhikrCard(BuildContext context, DirosahState state) {
    final active = state.activeDhikr;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DirosahColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DirosahColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pilihan Bacaan Dzikir
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(DirosahState.dhikrPresets.length, (idx) {
                final preset = DirosahState.dhikrPresets[idx];
                final isSelected = state.currentDhikrIndex == idx;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      state.selectDhikrPreset(idx);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? DirosahColors.primaryGreen
                            : DirosahColors.cardSecondary,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? DirosahColors.primaryGreen
                              : DirosahColors.border,
                        ),
                      ),
                      child: Text(
                        preset.title,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : DirosahColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),

          // Lafadz Arab & Arti
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active.arabic,
                      style: const TextStyle(
                        fontFamily: DirosahColors.fontArabic,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: DirosahColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${active.latin} • "${active.meaningId}"',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: DirosahColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  state.resetTasbeeh();
                },
                tooltip: 'Ulangi hitungan',
                icon: const Icon(
                  Icons.restart_alt_rounded,
                  size: 20,
                  color: DirosahColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progress Bar & Angka Hitungan
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: state.dhikrCount / state.dhikrTarget,
                    backgroundColor: DirosahColors.borderLight,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      DirosahColors.goldAccent,
                    ),
                    minHeight: 9,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '${state.dhikrCount} / ${state.dhikrTarget}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: DirosahColors.primaryGreen,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Tombol Tap Tasbih
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                state.incrementTasbeeh();
              },
              icon: const Icon(Icons.touch_app_rounded, size: 18),
              label: Text('Ketuk untuk Berdzikir (${active.latin})'),
              style: ElevatedButton.styleFrom(
                backgroundColor: DirosahColors.primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 13),
                textStyle: const TextStyle(
                  fontFamily: DirosahColors.fontSans,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDuaCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7EE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: DirosahColors.goldAccent.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 15,
                color: DirosahColors.goldDark,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'DOA SAPU JAGAT (KEBAIKAN DUNIA & AKHIRAT)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: DirosahColors.goldDark,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: DirosahColors.fontArabic,
                fontSize: 23,
                fontWeight: FontWeight.w700,
                color: DirosahColors.textPrimary,
                height: 1.75,
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Rabbanā ātinā fid-dunyā hasanah, wa fil-ākhirati hasanah, wa qinā \'adzāban-nār.',
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: DirosahColors.textGold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            '"Ya Tuhan kami, berilah kami kebaikan di dunia dan kebaikan di akhirat, dan lindungilah kami dari azab neraka." (QS. Al-Baqarah: 201)',
            style: TextStyle(
              fontSize: 12.5,
              color: DirosahColors.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  void _showCityPickerSheet(BuildContext context, DirosahState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: DirosahColors.cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.45,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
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
                    'Pilih Lokasi Kota di Indonesia',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: DirosahColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Jadwal sholat & arah kiblat dihitung otomatis sesuai koordinat kota (Standar Kemenag RI)',
                    style: TextStyle(
                      fontSize: 12,
                      color: DirosahColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Tombol Deteksi GPS Otomatis
                  InkWell(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      Navigator.pop(context);
                      state.detectGpsLocation();
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: DirosahColors.lightGreen,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: DirosahColors.primaryGreen.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.my_location_rounded,
                            size: 20,
                            color: DirosahColors.primaryGreen,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gunakan Lokasi GPS Saat Ini',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: DirosahColors.primaryGreen,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Deteksi koordinat presisi untuk jadwal sholat & kompas kiblat',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: DirosahColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 13,
                            color: DirosahColors.primaryGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: DirosahState.availableCities.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: DirosahColors.borderLight),
                      itemBuilder: (context, idx) {
                        final city = DirosahState.availableCities[idx];
                        final isSelected =
                            city.name == state.currentCity.name;
                        return ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          leading: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? DirosahColors.primaryGreen
                                  : DirosahColors.lightGreen,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                city.timezoneCode,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.white
                                      : DirosahColors.primaryGreen,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            city.name,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: DirosahColors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            '${city.province} • GMT+${city.utcOffsetHours}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: DirosahColors.textSecondary,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: DirosahColors.primaryGreen,
                                )
                              : null,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            state.selectIndonesianCity(city);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
