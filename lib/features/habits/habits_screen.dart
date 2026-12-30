import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/dirosah_colors.dart';
import '../../core/models/dirosah_models.dart';
import '../../core/state/dirosah_state.dart';
import '../../core/widgets/gold_badge.dart';
import '../../core/widgets/islamic_ornament_painter.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  String selectedCategory = 'Semua';

  @override
  Widget build(BuildContext context) {
    final state = DirosahState();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final filteredHabits = selectedCategory == 'Semua'
            ? state.habits
            : state.habits
                .where((h) => h.category == selectedCategory)
                .toList();

        final completionPercent = (state.habitsCompletionRate * 100).round();

        return Scaffold(
          backgroundColor: DirosahColors.ivoryBg,
          appBar: AppBar(
            backgroundColor: DirosahColors.ivoryBg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              'Mutaba\'ah Yaumiyah',
              style: TextStyle(
                color: DirosahColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 19,
                letterSpacing: -0.3,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _showAddHabitDialog(context, state);
                  },
                  icon: const Icon(
                    Icons.add_circle_outline_rounded,
                    size: 18,
                    color: DirosahColors.primaryGreen,
                  ),
                  label: const Text(
                    'Tambah',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: DirosahColors.primaryGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 115),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Kartu Hero Istiqomah & Progress Harian
                _buildStreakHeroCard(state, completionPercent),
                const SizedBox(height: 18),

                // 2. Filter Kategori Amalan
                _buildCategoryFilters(),
                const SizedBox(height: 18),

                // 3. Judul Bagian & Jumlah Selesai
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'TARGET AMALAN HARI INI',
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
                      '${state.completedHabitsCount} dari ${state.habits.length} Selesai',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: DirosahColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 4. Daftar Amalan Harian
                ...filteredHabits.map((habit) => _buildHabitTile(state, habit)),
                const SizedBox(height: 18),

                // 5. Hadits Tentang Istiqomah
                _buildMotivationalCard(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStreakHeroCard(DirosahState state, int completionPercent) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: DirosahColors.greenHeroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: DirosahColors.primaryGreen.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: CustomPaint(
        painter: const RubElHizbWatermarkPainter(
          color: Color(0x1FD6B66C),
          centerAlignment: Alignment(0.85, -0.55),
          radius: 88,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const GoldBadge(
                          text: 'CATATAN ISTIQOMAH',
                          icon: Icons.verified_outlined,
                          isDark: true,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${state.streakDays} Hari Beruntun',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rekor terbaikmu: ${state.bestStreak} hari tanpa putus',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Lingkaran Persentase Selesai
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 74,
                        height: 74,
                        child: CircularProgressIndicator(
                          value: state.habitsCompletionRate,
                          strokeWidth: 6.5,
                          strokeCap: StrokeCap.round,
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            DirosahColors.goldAccent,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$completionPercent%',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: DirosahColors.goldAccent,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            'Hari ini',
                            style: TextStyle(
                              fontSize: 9.5,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Baris 7 Hari (Senin - Ahad)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildDayStreakDot('Sen', true),
                    _buildDayStreakDot('Sel', true),
                    _buildDayStreakDot('Rab', true),
                    _buildDayStreakDot('Kam', true),
                    _buildDayStreakDot('Jum', true),
                    _buildDayStreakDot('Sab', true),
                    _buildDayStreakDot('Ahd', true, isToday: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayStreakDot(
    String dayLabel,
    bool isDone, {
    bool isToday = false,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone ? DirosahColors.goldAccent : Colors.transparent,
              border: Border.all(
                color: isToday
                    ? Colors.white
                    : (isDone ? DirosahColors.goldAccent : Colors.white24),
                width: isToday ? 2 : 1,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.check_rounded,
                size: 15,
                color: isDone ? DirosahColors.darkForest : Colors.transparent,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            dayLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              color: isToday ? Colors.white : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    final categories = [
      'Semua',
      'Sholat',
      'Al-Qur\'an',
      'Dzikir',
      'Sedekah',
      'Sunnah',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((cat) {
          final isSelected = selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => selectedCategory = cat);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? DirosahColors.primaryGreen
                      : DirosahColors.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? DirosahColors.primaryGreen
                        : DirosahColors.border,
                  ),
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color:
                        isSelected ? Colors.white : DirosahColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHabitTile(DirosahState state, HabitItem habit) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        state.toggleHabit(habit.id);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: DirosahColors.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: habit.isCompleted
                ? DirosahColors.primaryGreen.withValues(alpha: 0.35)
                : DirosahColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            // Ikon Amalan
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: habit.isCompleted
                    ? DirosahColors.lightGreen
                    : DirosahColors.cardSecondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                habit.icon,
                size: 20,
                color: habit.isCompleted
                    ? DirosahColors.primaryGreen
                    : DirosahColors.textSecondary,
              ),
            ),
            const SizedBox(width: 13),

            // Judul, Subjudul, dan Tag Fadhilah
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: DirosahColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    habit.subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: DirosahColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: DirosahColors.goldLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          habit.category,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: DirosahColors.goldDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '• ${habit.rewardNote}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: DirosahColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tombol Ceklis
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: habit.isCompleted
                    ? DirosahColors.primaryGreen
                    : Colors.transparent,
                border: Border.all(
                  color: habit.isCompleted
                      ? DirosahColors.primaryGreen
                      : DirosahColors.border,
                  width: 1.8,
                ),
              ),
              child: habit.isCompleted
                  ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMotivationalCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7EE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: DirosahColors.goldAccent.withValues(alpha: 0.38),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.format_quote_rounded,
            color: DirosahColors.goldDark,
            size: 22,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              '"Amalan yang paling dicintai oleh Allah adalah amalan yang kontinu (istiqomah) walaupun sedikit."\n— HR. Bukhari no. 6464 & Muslim no. 783',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: DirosahColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddHabitDialog(BuildContext context, DirosahState state) {
    final titleController = TextEditingController();
    final subtitleController = TextEditingController();
    String category = 'Sunnah';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: DirosahColors.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Text(
                'Tambah Target Amalan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: DirosahColors.textPrimary,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'Nama Amalan',
                      hintText: 'Misal: Sholat Rawatib 12 Rakaat',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subtitleController,
                    decoration: InputDecoration(
                      labelText: 'Catatan / Waktu Pelaksanaan',
                      hintText: 'Misal: Mengiringi sholat fardhu',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: InputDecoration(
                      labelText: 'Kategori Ibadah',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: ['Sholat', 'Al-Qur\'an', 'Dzikir', 'Sedekah', 'Sunnah']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => category = val);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      state.addHabit(
                        titleController.text.trim(),
                        subtitleController.text.trim().isEmpty
                            ? 'Target ibadah harian'
                            : subtitleController.text.trim(),
                        category,
                      );
                      Navigator.pop(dialogContext);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DirosahColors.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Simpan Amalan'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
