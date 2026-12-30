import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/dirosah_colors.dart';
import '../../core/models/dirosah_models.dart';
import '../../core/state/dirosah_state.dart';
import '../../core/widgets/gold_badge.dart';
import '../../core/widgets/islamic_ornament_painter.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  @override
  void initState() {
    super.initState();
    DirosahState().startCompassSensor();
  }

  @override
  void dispose() {
    DirosahState().stopCompassSensor();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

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
              'Jadwal Sholat & Kiblat',
              style: TextStyle(
                color: DirosahColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 19,
                letterSpacing: -0.3,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  state.isAdhanPlaying
                      ? Icons.stop_circle_rounded
                      : Icons.volume_up_rounded,
                  color: state.isAdhanPlaying
                      ? DirosahColors.alert
                      : DirosahColors.primaryGreen,
                  size: 22,
                ),
                tooltip: state.isAdhanPlaying
                    ? 'Hentikan Suara Adzan'
                    : 'Putar Suara Adzan',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  state.togglePlayAdhan();
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.tune_rounded,
                  color: DirosahColors.textPrimary,
                  size: 21,
                ),
                tooltip: 'Pilih Muadzin Adzan',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  _showMuadzinSheet(context, state);
                },
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 115),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Bar Lokasi Kota, Tombol GPS Akurat & Tanggal Hijriyah
                _buildLocationDateHeader(context, state),
                const SizedBox(height: 14),

                // 2. Mini Player Adzan Interaktif (Tampil untuk putar/kontrol suara adzan asli)
                _buildAdhanPlayerCard(context, state),
                const SizedBox(height: 16),

                // 3. Hero Card Countdown + Busur Matahari (Gaya Sajda)
                _buildUpcomingHeroCard(state),
                const SizedBox(height: 22),

                // 4. Daftar Waktu Sholat & Imsakiyah
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'JADWAL IMSAKIYAH & SHOLAT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: DirosahColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Zona ${state.currentCity.timezoneCode} (GMT+${state.currentCity.utcOffsetHours})',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: DirosahColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...state.prayers
                    .map((prayer) => _buildPrayerCard(context, state, prayer)),
                const SizedBox(height: 24),

                // 5. Kompas Kiblat Fungsional (Sensor Magnetometer + GPS + Kalibrasi)
                _buildQiblaCompassCard(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLocationDateHeader(BuildContext context, DirosahState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: DirosahColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DirosahColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      state.isUsingExactGps
                          ? Icons.my_location_rounded
                          : Icons.location_on_rounded,
                      size: 16,
                      color: DirosahColors.primaryGreen,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${state.currentCity.name}, ${state.currentCity.province}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: DirosahColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: state.isLocatingGps
                    ? null
                    : () async {
                        HapticFeedback.selectionClick();
                        final ok = await state.detectGpsLocation();
                        if (context.mounted && state.gpsStatusMessage != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: ok
                                  ? DirosahColors.primaryGreen
                                  : DirosahColors.textPrimary,
                              content: Text(
                                state.gpsStatusMessage!,
                                style: const TextStyle(color: Colors.white),
                              ),
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                      },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: state.isUsingExactGps
                        ? DirosahColors.primaryGreen
                        : DirosahColors.lightGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.gps_fixed_rounded,
                        size: 12.5,
                        color: state.isUsingExactGps
                            ? Colors.white
                            : DirosahColors.primaryGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        state.isLocatingGps
                            ? 'Mencari...'
                            : (state.isUsingExactGps
                                ? 'GPS Aktif'
                                : 'Deteksi GPS'),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: state.isUsingExactGps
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
        ],
      ),
    );
  }

  Widget _buildAdhanPlayerCard(BuildContext context, DirosahState state) {
    final totalSecs = state.adhanDuration.inSeconds > 0
        ? state.adhanDuration.inSeconds.toDouble()
        : 180.0;
    final currentSecs =
        state.adhanPosition.inSeconds.toDouble().clamp(0.0, totalSecs);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: state.isAdhanPlaying
            ? const Color(0xFFFAF6EB)
            : DirosahColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: state.isAdhanPlaying
              ? DirosahColors.goldAccent
              : DirosahColors.border,
          width: state.isAdhanPlaying ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Tombol Play / Pause Adzan Asli
              InkWell(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  state.togglePlayAdhan();
                },
                customBorder: const CircleBorder(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: DirosahColors.greenHeroGradient,
                    boxShadow: [
                      BoxShadow(
                        color:
                            DirosahColors.primaryGreen.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: state.isAdhanLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: DirosahColors.goldAccent,
                            ),
                          )
                        : Icon(
                            state.isAdhanPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: DirosahColors.goldAccent,
                            size: 24,
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Info Muadzin & Status Audio
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: state.isAdhanPlaying
                            ? DirosahColors.primaryGreen
                            : DirosahColors.goldLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        state.isAdhanPlaying
                            ? 'SEDANG BERKUMANDANG'
                            : 'AUDIO ADZAN ASLI',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: state.isAdhanPlaying
                              ? Colors.white
                              : DirosahColors.goldDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.selectedMuadzin,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: DirosahColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Tombol Ganti Muadzin / Stop
              if (state.isAdhanPlaying)
                InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    state.stopAdhan();
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.stop_rounded,
                      color: DirosahColors.alert,
                    ),
                  ),
                )
              else
                InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _showMuadzinSheet(context, state);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: DirosahColors.lightGreen,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Ganti Suara',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: DirosahColors.primaryGreen,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // Progress Bar Audio saat Adzan diputar
          if (state.isAdhanPlaying || state.adhanPosition.inSeconds > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  _formatDuration(state.adhanPosition),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: DirosahColors.textSecondary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3.5,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 12,
                      ),
                    ),
                    child: Slider(
                      value: currentSecs,
                      min: 0.0,
                      max: totalSecs,
                      activeColor: DirosahColors.primaryGreen,
                      inactiveColor: DirosahColors.border,
                      onChanged: (val) {
                        state.seekAdhan(Duration(seconds: val.round()));
                      },
                    ),
                  ),
                ),
                Text(
                  _formatDuration(state.adhanDuration),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: DirosahColors.textSecondary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUpcomingHeroCard(DirosahState state) {
    final subuhStr = state.prayers
        .firstWhere(
          (p) => p.id == 'subuh',
          orElse: () => state.prayers.first,
        )
        .timeString;
    final maghribStr = state.prayers
        .firstWhere(
          (p) => p.id == 'maghrib',
          orElse: () => state.prayers.last,
        )
        .timeString;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: DirosahColors.greenHeroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: DirosahColors.primaryGreen.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: CustomPaint(
        painter: const RubElHizbWatermarkPainter(
          color: Color(0x1CD6B66C),
          centerAlignment: Alignment(-0.85, -0.65),
          radius: 85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(
                    child: GoldBadge(
                      text: 'MENUJU WAKTU SHOLAT',
                      icon: Icons.access_time_rounded,
                      isDark: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Dhuha ${state.dhuhaTimeStr} ${state.currentCity.timezoneCode}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: DirosahColors.goldAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Nama Sholat & Jam
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sholat ${state.nextPrayerName}',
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
                          'Adzan pukul ${state.nextPrayerTimeStr} ${state.currentCity.timezoneCode}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: DirosahColors.goldAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      '-${state.nextPrayerCountdown}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: DirosahColors.goldAccent,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Visualisasi Busur Matahari (Subuh -> Maghrib)
              SizedBox(
                height: 50,
                width: double.infinity,
                child: CustomPaint(
                  painter: SunPathArcPainter(
                    progress: state.sunProgress,
                    isNight: state.isNightTime,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Subuh $subuhStr',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          state.isNightTime
                              ? 'Malam & Qiyamul Lail'
                              : 'Lintasan Matahari',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        'Maghrib $maghribStr',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.75),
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
  }

  Widget _buildPrayerCard(
    BuildContext context,
    DirosahState state,
    PrayerItem prayer,
  ) {
    final bool isActive = prayer.name == state.nextPrayerName;

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFFAF6EB) : DirosahColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? DirosahColors.goldAccent : DirosahColors.borderLight,
          width: isActive ? 1.6 : 1.0,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: DirosahColors.goldAccent.withValues(alpha: 0.14),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isActive
                  ? DirosahColors.goldAccent
                  : (prayer.isCompleted
                      ? DirosahColors.lightGreen
                      : DirosahColors.cardSecondary),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              prayer.icon,
              size: 19,
              color: isActive
                  ? DirosahColors.darkForest
                  : (prayer.isCompleted
                      ? DirosahColors.primaryGreen
                      : DirosahColors.textSecondary),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    Text(
                      prayer.name,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: isActive
                            ? DirosahColors.primaryGreen
                            : DirosahColors.textPrimary,
                      ),
                    ),
                    Text(
                      prayer.arabicName,
                      style: TextStyle(
                        fontFamily: DirosahColors.fontArabic,
                        fontSize: 14,
                        color:
                            DirosahColors.textSecondary.withValues(alpha: 0.75),
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: DirosahColors.primaryGreen,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Berikutnya',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  prayer.rakaatInfo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: DirosahColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          Text(
            prayer.timeString,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: isActive
                  ? DirosahColors.primaryGreen
                  : DirosahColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 8),

          InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              state.togglePrayerNotification(prayer.name);
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Icon(
                prayer.isNotificationOn
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                size: 18,
                color: prayer.isNotificationOn
                    ? DirosahColors.primaryGreen
                    : DirosahColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 4),

          InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              state.togglePrayerCompleted(prayer.name);
            },
            customBorder: const CircleBorder(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: prayer.isCompleted
                    ? DirosahColors.success
                    : Colors.transparent,
                border: Border.all(
                  color: prayer.isCompleted
                      ? DirosahColors.success
                      : DirosahColors.border,
                  width: 1.6,
                ),
              ),
              child: prayer.isCompleted
                  ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== KOMPAS KIBLAT FUNGSIONAL ====================
  Widget _buildQiblaCompassCard(BuildContext context, DirosahState state) {
    final bool aligned = state.isFacingQibla;
    // Sudut rotasi cincin kompas terhadap Utara (dalam radian)
    final double dialRotationRad = -state.deviceHeading * (math.pi / 180.0);
    // Sudut jarum Ka'bah relatif terhadap arah hadap perangkat (0 rad = lurus ke atas)
    final double qiblaNeedleRad =
        (state.qiblaHeading - state.deviceHeading) * (math.pi / 180.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: aligned ? const Color(0xFFF3FAF6) : DirosahColors.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: aligned ? DirosahColors.primaryGreen : DirosahColors.border,
          width: aligned ? 2.0 : 1.0,
        ),
        boxShadow: aligned
            ? [
                BoxShadow(
                  color: DirosahColors.primaryGreen.withValues(alpha: 0.16),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ]
            : [],
      ),
      child: Column(
        children: [
          // Header Kompas Kiblat
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'KOMPAS ARAH KIBLAT',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: DirosahColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kiblat ${state.qiblaHeading.toStringAsFixed(1)}° • Hadap ${state.deviceHeading.toStringAsFixed(0)}°',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: DirosahColors.textSecondary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GoldBadge(
                text: state.isSensorActive ? 'SENSOR AKTIF' : 'MODE KALIBRASI',
                icon: state.isSensorActive
                    ? Icons.sensors_rounded
                    : Icons.explore_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Banner Instruksi Arah Real-time (Tepat Menghadap Kiblat / Putar Kiri-Kanan)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: aligned
                  ? DirosahColors.primaryGreen
                  : DirosahColors.goldLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  aligned
                      ? Icons.check_circle_rounded
                      : (state.qiblaSignedDelta > 0
                          ? Icons.turn_right_rounded
                          : Icons.turn_left_rounded),
                  size: 17,
                  color: aligned ? Colors.white : DirosahColors.goldDark,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    state.qiblaTurnInstruction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: aligned ? Colors.white : DirosahColors.goldDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Penanda Atas ("Arah Hadap Anda")
          Column(
            children: [
              Icon(
                Icons.arrow_drop_up_rounded,
                size: 26,
                color: aligned
                    ? DirosahColors.primaryGreen
                    : DirosahColors.goldDark,
              ),
              const SizedBox(height: 2),
              // Dial Kompas Interaktif (Bisa diputar dengan jari atau otomatis dari sensor HP)
              GestureDetector(
                onPanUpdate: (details) {
                  state.rotateManualCompassBy(-details.delta.dx * 0.45);
                },
                child: SizedBox(
                  width: 210,
                  height: 210,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // 1. Cincin Derajat & Mata Angin (U, T, S, B) yang berputar mengikuti Utara
                      Transform.rotate(
                        angle: dialRotationRad,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: DirosahColors.cardSecondary,
                            border: Border.all(
                              color: aligned
                                  ? DirosahColors.primaryGreen
                                  : DirosahColors.goldAccent
                                      .withValues(alpha: 0.55),
                              width: aligned ? 2.5 : 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: CustomPaint(
                            painter: _CompassDialTicksPainter(),
                            child: const Stack(
                              children: [
                                Align(
                                  alignment: Alignment.topCenter,
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 12),
                                    child: Text(
                                      'U',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: DirosahColors.alert,
                                      ),
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Padding(
                                    padding: EdgeInsets.only(bottom: 12),
                                    child: Text(
                                      'S',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: DirosahColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 14),
                                    child: Text(
                                      'B',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: DirosahColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Padding(
                                    padding: EdgeInsets.only(right: 14),
                                    child: Text(
                                      'T',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: DirosahColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // 2. Jarum Emas Penunjuk Ka'bah (0 rad = menunjuk ke atas kartu)
                      Transform.rotate(
                        angle: qiblaNeedleRad,
                        child: SizedBox(
                          width: 170,
                          height: 170,
                          child: Column(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: aligned
                                      ? DirosahColors.primaryGreen
                                      : DirosahColors.goldAccent,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.15),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.mosque_rounded,
                                    size: 17,
                                    color: aligned
                                        ? Colors.white
                                        : DirosahColors.darkForest,
                                  ),
                                ),
                              ),
                              Container(
                                width: 3,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: aligned
                                      ? DirosahColors.primaryGreen
                                      : DirosahColors.goldAccent,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // 3. Poros Tengah Kompas
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: DirosahColors.darkForest,
                          border: Border.all(
                            color: DirosahColors.goldAccent,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '${state.deviceHeading.toStringAsFixed(0)}°',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: DirosahColors.goldAccent,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Kontrol Kalibrasi Arah Utara / Simulasi Putar (Agar tetap bisa dipakai di Laptop/Web maupun HP)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: DirosahColors.cardSecondary,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: DirosahColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        'Sesuaikan Arah Utara (U) Ruangan:',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: DirosahColors.textSecondary,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        state.snapToQiblaDirection();
                      },
                      child: const Text(
                        'Paskan ke Kiblat',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: DirosahColors.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 12,
                    ),
                  ),
                  child: Slider(
                    value: state.deviceHeading.clamp(0.0, 360.0),
                    min: 0.0,
                    max: 360.0,
                    activeColor: DirosahColors.primaryGreen,
                    inactiveColor: DirosahColors.border,
                    onChanged: (val) {
                      state.setManualHeading(val);
                    },
                  ),
                ),
                Text(
                  'Tip: Di HP, kompas berputar otomatis mengikuti sensor magnetik. Di Laptop/Web, geser slider hingga huruf "U" menunjuk ke arah Utara ruanganmu, maka ikon Ka\'bah akan menunjuk tepat ke arah Kiblat.',
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.4,
                    color: DirosahColors.textSecondary.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Statistik Jarak & Derajat Kiblat
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQiblaStat(
                'Jarak ke Ka\'bah',
                '${state.distanceToMakkahKm.toStringAsFixed(0)} km',
              ),
              _buildQiblaStat(
                'Sudut Kiblat',
                '${state.qiblaHeading.toStringAsFixed(1)}° BBL',
              ),
              _buildQiblaStat(
                'Patokan Barat',
                '+${(state.qiblaHeading - 270).toStringAsFixed(1)}° Utara',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQiblaStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: DirosahColors.primaryGreen,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: DirosahColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showMuadzinSheet(BuildContext context, DirosahState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: DirosahColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ListenableBuilder(
          listenable: state,
          builder: (context, _) {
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
                    'Pilih & Dengarkan Suara Muadzin',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: DirosahColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ketuk tombol putar di sebelah kanan untuk mendengarkan lantunan adzan asli',
                    style: TextStyle(
                      fontSize: 12,
                      color: DirosahColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...DirosahState.muadzinCatalog.map((item) {
                    final name = item['name']!;
                    final origin = item['origin']!;
                    final isSelected = state.selectedMuadzin == name;
                    final isPlayingThis = state.isAdhanPlaying &&
                        state.activeAudioMuadzin == name;

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: isSelected
                            ? DirosahColors.primaryGreen
                            : DirosahColors.textMuted,
                      ),
                      title: Text(
                        name,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: DirosahColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        origin,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: DirosahColors.textSecondary,
                        ),
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          state.togglePlayAdhan(muadzinOverride: name);
                        },
                        icon: Icon(
                          isPlayingThis
                              ? Icons.stop_circle_rounded
                              : Icons.play_circle_fill_rounded,
                          size: 30,
                          color: isPlayingThis
                              ? DirosahColors.alert
                              : DirosahColors.primaryGreen,
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        state.setMuadzin(name);
                      },
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Menggambar garis-garis derajat kompas (setiap 15°) di sekeliling lingkaran kompas
class _CompassDialTicksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final majorPaint = Paint()
      ..color = DirosahColors.textSecondary.withValues(alpha: 0.45)
      ..strokeWidth = 1.5;

    final minorPaint = Paint()
      ..color = DirosahColors.textSecondary.withValues(alpha: 0.22)
      ..strokeWidth = 1.0;

    for (int deg = 0; deg < 360; deg += 15) {
      if (deg % 90 == 0) continue; // Sudah ada huruf U, T, S, B
      final rad = (deg - 90) * (math.pi / 180.0);
      final isMajor = deg % 30 == 0;
      final innerR = radius - (isMajor ? 14.0 : 9.0);
      final outerR = radius - 4.0;

      final p1 = Offset(
        center.dx + innerR * math.cos(rad),
        center.dy + innerR * math.sin(rad),
      );
      final p2 = Offset(
        center.dx + outerR * math.cos(rad),
        center.dy + outerR * math.sin(rad),
      );
      canvas.drawLine(p1, p2, isMajor ? majorPaint : minorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
