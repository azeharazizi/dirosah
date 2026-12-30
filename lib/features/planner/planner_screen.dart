import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/dirosah_colors.dart';
import '../../core/state/dirosah_state.dart';
import '../../core/widgets/gold_badge.dart';
import '../../core/widgets/islamic_ornament_painter.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
              'Rencana Ibadah & Umrah',
              style: TextStyle(
                color: DirosahColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 19,
                letterSpacing: -0.3,
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              onTap: (_) => HapticFeedback.selectionClick(),
              indicatorColor: DirosahColors.primaryGreen,
              indicatorWeight: 3,
              labelColor: DirosahColors.primaryGreen,
              unselectedLabelColor: DirosahColors.textSecondary,
              labelStyle: const TextStyle(
                fontFamily: DirosahColors.fontSans,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
              unselectedLabelStyle: const TextStyle(
                fontFamily: DirosahColors.fontSans,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              tabs: const [
                Tab(
                  icon: Icon(Icons.mosque_rounded, size: 19),
                  text: 'Tabungan Umrah',
                ),
                Tab(
                  icon: Icon(Icons.nights_stay_rounded, size: 19),
                  text: 'Imsakiyah & Puasa',
                ),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildUmrahSavingsTab(context, state),
              _buildRamadanPlannerTab(context, state),
            ],
          ),
        );
      },
    );
  }

  // ================= TAB 1: TABUNGAN UMRAH (RUPIAH) =================
  Widget _buildUmrahSavingsTab(BuildContext context, DirosahState state) {
    final percent = (state.umrahProgressPercentage * 100).round();
    final remaining =
        (state.umrahTarget - state.umrahSaved).clamp(0.0, double.infinity);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 115),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Kartu Hero Target Umrah (Rupiah)
          Container(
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
                color: Color(0x1FD6B66C),
                centerAlignment: Alignment(0.85, -0.55),
                radius: 90,
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(
                          child: GoldBadge(
                            text: 'MENUJU BAITULLAH',
                            icon: Icons.mosque_rounded,
                            isDark: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _showPackageSelectorSheet(context, state);
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${state.umrahDaysLeft} Hari Lagi',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: DirosahColors.goldAccent,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.edit_outlined,
                                size: 13,
                                color: DirosahColors.goldAccent,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.umrahPackageName,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Nominal Terkumpul dalam Rupiah
                    Text(
                      DirosahColors.formatRupiah(state.umrahSaved),
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Target paket: ${DirosahColors.formatRupiah(state.umrahTarget)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Progress Bar Emas
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: state.umrahProgressPercentage,
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          DirosahColors.goldAccent,
                        ),
                        minHeight: 11,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Persentase & Sisa Kebutuhan
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$percent% Terkumpul',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: DirosahColors.goldAccent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            remaining <= 0
                                ? 'Alhamdulillah, Dana Cukup!'
                                : 'Kurang ${DirosahColors.formatRupiah(remaining, compact: true)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Tombol Aksi: Tambah Setoran & Pilih Paket
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _showAddContributionSheet(context, state);
                  },
                  icon: const Icon(
                    Icons.add_circle_outline_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: const Text(
                    'Tambah Setoran',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DirosahColors.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _showPackageSelectorSheet(context, state);
                  },
                  icon: const Icon(
                    Icons.tune_rounded,
                    size: 17,
                    color: DirosahColors.primaryGreen,
                  ),
                  label: const Text(
                    'Ubah Paket',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: DirosahColors.primaryGreen,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: DirosahColors.primaryGreen),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 3. Ringkasan Estimasi Keberangkatan
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DirosahColors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DirosahColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RINGKASAN RENCANA KEBERANGKATAN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: DirosahColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInsightBox(
                      'Target Rutin',
                      'Rp 2,5 Jt / bln',
                      Icons.account_balance_wallet_outlined,
                    ),
                    _buildInsightBox(
                      'Musim Umrah',
                      'Syawal 1447 H',
                      Icons.event_available_rounded,
                    ),
                    _buildInsightBox(
                      'Status Paspor',
                      'Siap Berangkat',
                      Icons.verified_user_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 4. Riwayat Setoran Tabungan Umrah
          const Text(
            'RIWAYAT SETORAN TABUNGAN',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: DirosahColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...state.umrahTransactions.map((tx) => _buildTransactionTile(tx)),
        ],
      ),
    );
  }

  Widget _buildInsightBox(String label, String value, IconData icon) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 13.5, color: DirosahColors.primaryGreen),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: DirosahColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: DirosahColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTile(dynamic tx) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: DirosahColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DirosahColors.borderLight),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: DirosahColors.lightGreen,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.savings_outlined,
                    size: 18,
                    color: DirosahColors.primaryGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: DirosahColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tx.category} • ${tx.date.day}/${tx.date.month}/${tx.date.year}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: DirosahColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '+${DirosahColors.formatRupiah(tx.amount, compact: true)}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: DirosahColors.primaryGreen,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  // ================= TAB 2: IMSAKIYAH & RAMADHAN PLANNER =================
  Widget _buildRamadanPlannerTab(BuildContext context, DirosahState state) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 115),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Kartu Hero Waktu Imsak & Buka Puasa
          Container(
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
                color: Color(0x1FD6B66C),
                centerAlignment: Alignment(-0.85, -0.55),
                radius: 88,
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(
                          child: GoldBadge(
                            text: 'JADWAL IMSAKIYAH & PUASA',
                            icon: Icons.nights_stay_rounded,
                            isDark: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${state.currentCity.name} (${state.currentCity.timezoneCode})',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: DirosahColors.goldAccent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Baris Waktu Imsak & Maghrib (Buka Puasa)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildFastTimeColumn(
                          'BATAS IMSAK',
                          '${state.suhoorTime} ${state.currentCity.timezoneCode}',
                          Icons.wb_twilight_rounded,
                        ),
                        Container(
                          width: 1,
                          height: 46,
                          color: Colors.white24,
                        ),
                        _buildFastTimeColumn(
                          'BUKA PUASA (MAGHRIB)',
                          '${state.iftarTime} ${state.currentCity.timezoneCode}',
                          Icons.nights_stay_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Tombol Status Puasa Hari Ini
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          state.toggleFasting();
                        },
                        icon: Icon(
                          state.isFastingActive
                              ? Icons.check_circle_rounded
                              : Icons.play_circle_outline_rounded,
                          size: 18,
                        ),
                        label: Text(
                          state.isFastingActive
                              ? 'Sedang Menjalankan Ibadah Puasa'
                              : 'Tandai Niat Puasa Besok (Sunnah / Qadha)',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: state.isFastingActive
                              ? DirosahColors.goldAccent
                              : Colors.white,
                          foregroundColor: DirosahColors.darkForest,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 2. Doa Berbuka Puasa Sesuai Sunnah
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF7EE),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: DirosahColors.goldAccent.withValues(alpha: 0.4),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DOA BERBUKA PUASA (HR. ABU DAWUD)',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: DirosahColors.goldDark,
                  ),
                ),
                SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الأَجْرُ إِنْ شَاءَ اللَّهُ',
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
                  'Dzahabazh-zhama\'u wabtallatil-\'urūqu wa tsabatal-ajru insyā Allāh.',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: DirosahColors.textGold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '"Telah hilang rasa haus, telah basah kerongkongan, dan telah tetap pahala insya Allah." (HR. Abu Dawud no. 2357)',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: DirosahColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 3. Target Ibadah & Khatam Al-Qur'an
          const Text(
            'CAPAIAN TILAWAH & SHOLAT MALAM',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: DirosahColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          // Tracker Qiyamul Lail / Tarawih
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DirosahColors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DirosahColors.borderLight),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sholat Tarawih / Qiyamul Lail',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: DirosahColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${state.taraweehCompleted} dari 20 Rakaat tercatat malam ini',
                        style: const TextStyle(
                          fontSize: 12,
                          color: DirosahColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    state.incrementTaraweeh();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DirosahColors.primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    '+2 Rakaat',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Tracker Khatam Al-Qur'an 30 Juz
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DirosahColors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DirosahColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Target Khatam Al-Qur\'an 30 Juz',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: DirosahColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Posisi bacaan saat ini: Juz ${state.quranJuzCompleted} dari 30 Juz',
                            style: const TextStyle(
                              fontSize: 12,
                              color: DirosahColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        state.incrementQuranJuz();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: DirosahColors.primaryGreen,
                        side: const BorderSide(
                          color: DirosahColors.primaryGreen,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        '+1 Juz',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: state.quranJuzCompleted / 30.0,
                    backgroundColor: DirosahColors.borderLight,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      DirosahColors.goldAccent,
                    ),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFastTimeColumn(String label, String time, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13.5, color: DirosahColors.goldAccent),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            time,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddContributionSheet(BuildContext context, DirosahState state) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    final presets = [
      {'label': '+500 Rb', 'value': 500000},
      {'label': '+1 Juta', 'value': 1000000},
      {'label': '+2,5 Juta', 'value': 2500000},
      {'label': '+5 Juta', 'value': 5000000},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: DirosahColors.cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom + 24,
            top: 16,
            left: 20,
            right: 20,
          ),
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
                'Tambah Setoran Tabungan Umrah',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: DirosahColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Semoga Allah mudahkan langkah menuju Tanah Suci.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: DirosahColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // Pilihan Cepat Nominal Rupiah
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: presets.map((p) {
                  return ActionChip(
                    label: Text(p['label'] as String),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      amountController.text = (p['value'] as int).toString();
                    },
                    backgroundColor: DirosahColors.lightGreen,
                    side: BorderSide.none,
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: DirosahColors.primaryGreen,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nominal Setoran (Rp)',
                  prefixText: 'Rp ',
                  hintText: 'Contoh: 1000000',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: InputDecoration(
                  labelText: 'Catatan Setoran (Opsional)',
                  hintText: 'Misal: Sisihan gaji bulan ini / THR',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final cleanText = amountController.text
                        .replaceAll('.', '')
                        .replaceAll(',', '')
                        .trim();
                    final val = double.tryParse(cleanText);
                    if (val != null && val > 0) {
                      HapticFeedback.mediumImpact();
                      state.addUmrahContribution(
                        val,
                        noteController.text.trim(),
                      );
                      Navigator.pop(bottomSheetContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: DirosahColors.primaryGreen,
                          content: Text(
                            'Alhamdulillah, setoran ${DirosahColors.formatRupiah(val)} berhasil dicatat.',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DirosahColors.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Simpan Setoran',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPackageSelectorSheet(BuildContext context, DirosahState state) {
    final packages = [
      {
        'title': 'Umrah Reguler Hemat (9 Hari)',
        'target': 29500000.0,
        'desc': 'Hotel Bintang 3/4 • Maskapai Direct',
      },
      {
        'title': 'Umrah Reguler Syawal 1447 H',
        'target': 35000000.0,
        'desc': 'Hotel Bintang 4/5 dekat pelataran Masjidil Haram',
      },
      {
        'title': 'Umrah Ramadhan Lailatul Qadr',
        'target': 42500000.0,
        'desc': '10 Malam Terakhir Ramadhan di Makkah',
      },
      {
        'title': 'Umrah Plus Thaif & Kereta Cepat Haramain',
        'target': 38500000.0,
        'desc': 'Fasilitas lengkap keluarga Indonesia',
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
                'Pilih Target Paket Umrah',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: DirosahColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...packages.map((pkg) {
                final isSelected = state.umrahPackageName == pkg['title'];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    pkg['title'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: DirosahColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    '${DirosahColors.formatRupiah(pkg['target'] as double)} • ${pkg['desc']}',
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
                    state.updateUmrahTarget(
                      pkg['target'] as double,
                      pkg['title'] as String,
                    );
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
