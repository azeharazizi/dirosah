import 'dart:async';
import 'dart:math' as math;
import 'package:adhan/adhan.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/dirosah_models.dart';

class DirosahState extends ChangeNotifier {
  static final DirosahState _instance = DirosahState._internal();
  factory DirosahState() => _instance;

  Timer? _countdownTimer;
  StreamSubscription<MagnetometerEvent>? _magnetometerSub;

  // Audio Player Adzan (Lazy initialized agar aman saat unit test)
  AudioPlayer? _audioPlayer;
  bool isAdhanPlaying = false;
  bool isAdhanLoading = false;
  Duration adhanPosition = Duration.zero;
  Duration adhanDuration = const Duration(minutes: 3, seconds: 12);
  double adhanVolume = 0.9;
  String? activeAudioMuadzin;

  DirosahState._internal() {
    _initStaticData();
    _recalculatePrayerAndQibla();
  }

  // Daftar Kota Besar di Indonesia (WIB, WITA, WIT)
  static const List<IndonesianCity> availableCities = [
    IndonesianCity(
      name: 'Surabaya',
      province: 'Jawa Timur',
      latitude: -7.2575,
      longitude: 112.7521,
      utcOffsetHours: 7,
      timezoneCode: 'WIB',
    ),
    IndonesianCity(
      name: 'Jakarta',
      province: 'DKI Jakarta',
      latitude: -6.2088,
      longitude: 106.8456,
      utcOffsetHours: 7,
      timezoneCode: 'WIB',
    ),
    IndonesianCity(
      name: 'Bandung',
      province: 'Jawa Barat',
      latitude: -6.9175,
      longitude: 107.6191,
      utcOffsetHours: 7,
      timezoneCode: 'WIB',
    ),
    IndonesianCity(
      name: 'Yogyakarta',
      province: 'DI Yogyakarta',
      latitude: -7.7956,
      longitude: 110.3695,
      utcOffsetHours: 7,
      timezoneCode: 'WIB',
    ),
    IndonesianCity(
      name: 'Malang',
      province: 'Jawa Timur',
      latitude: -7.9666,
      longitude: 112.6326,
      utcOffsetHours: 7,
      timezoneCode: 'WIB',
    ),
    IndonesianCity(
      name: 'Semarang',
      province: 'Jawa Tengah',
      latitude: -6.9667,
      longitude: 110.4167,
      utcOffsetHours: 7,
      timezoneCode: 'WIB',
    ),
    IndonesianCity(
      name: 'Medan',
      province: 'Sumatera Utara',
      latitude: 3.5952,
      longitude: 98.6722,
      utcOffsetHours: 7,
      timezoneCode: 'WIB',
    ),
    IndonesianCity(
      name: 'Banda Aceh',
      province: 'Aceh',
      latitude: 5.5483,
      longitude: 95.3238,
      utcOffsetHours: 7,
      timezoneCode: 'WIB',
    ),
    IndonesianCity(
      name: 'Makassar',
      province: 'Sulawesi Selatan',
      latitude: -5.1477,
      longitude: 119.4327,
      utcOffsetHours: 8,
      timezoneCode: 'WITA',
    ),
    IndonesianCity(
      name: 'Denpasar',
      province: 'Bali',
      latitude: -8.6705,
      longitude: 115.2126,
      utcOffsetHours: 8,
      timezoneCode: 'WITA',
    ),
    IndonesianCity(
      name: 'Balikpapan',
      province: 'Kalimantan Timur',
      latitude: -1.2379,
      longitude: 116.8529,
      utcOffsetHours: 8,
      timezoneCode: 'WITA',
    ),
    IndonesianCity(
      name: 'Jayapura',
      province: 'Papua',
      latitude: -2.5337,
      longitude: 140.7181,
      utcOffsetHours: 9,
      timezoneCode: 'WIT',
    ),
  ];

  IndonesianCity currentCity = availableCities[0]; // Default: Surabaya
  bool isUsingExactGps = false;
  bool isLocatingGps = false;
  String? gpsStatusMessage;

  String get selectedCity => currentCity.fullName;
  String hijriDate = '';
  String gregorianDateStr = '';

  // Qibla, Sensor Kompas & Jarak ke Makkah
  double qiblaHeading = 294.0; // Derajat arah Ka'bah dari Utara Sejati (Clockwise)
  double distanceToMakkahKm = 8540.0;
  double deviceHeading = 294.0; // Arah hadap HP terhadap Utara (0..360)
  bool isSensorActive = false;
  bool _wasFacingQibla = false;

  /// Selisih derajat antara arah hadap perangkat (`deviceHeading`) dan arah Kiblat (`qiblaHeading`)
  /// Nilai -180..+180 (negatif berarti Kiblat ada di sebelah kiri, positif di sebelah kanan)
  double get qiblaSignedDelta {
    double diff = (qiblaHeading - deviceHeading) % 360;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return diff;
  }

  /// Apakah perangkat sedang menghadap lurus ke arah Kiblat (toleransi ±5°)
  bool get isFacingQibla => qiblaSignedDelta.abs() <= 5.0;

  /// Instruksi arah putar dalam Bahasa Indonesia yang mudah dipahami
  String get qiblaTurnInstruction {
    final delta = qiblaSignedDelta;
    if (delta.abs() <= 5.0) {
      return 'Tepat Menghadap Arah Kiblat';
    } else if (delta > 0) {
      return 'Putar ${delta.abs().toStringAsFixed(0)}° ke Kanan';
    } else {
      return 'Putar ${delta.abs().toStringAsFixed(0)}° ke Kiri';
    }
  }

  // Ayat Hari Ini (Koleksi Ayat Pilihan)
  static const List<DailyAyah> curatedAyahs = [
    DailyAyah(
      surahName: 'Ad-Dhuha',
      surahNumber: 93,
      ayahNumber: 7,
      arabicText: 'وَوَجَدَكَ ضَالًّا فَهَدَىٰ',
      latinText: 'Wa wajadaka dhāllan fa hadā.',
      translationId:
          'Dan Dia mendapatimu sebagai seorang yang bingung, lalu Dia memberikan petunjuk.',
      reflectionSummary:
          'Saat hidup terasa buntu dan arah masa depan tampak kabur, ingatlah bagaimana Allah selalu menuntun langkahmu di masa lalu. Ketenangan hadir saat kita percaya bahwa petunjuk-Nya tidak pernah terlambat.',
    ),
    DailyAyah(
      surahName: 'Al-Insyirah',
      surahNumber: 94,
      ayahNumber: 5,
      arabicText: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
      latinText: 'Fa inna ma\'al-\'usri yusrā. Inna ma\'al-\'usri yusrā.',
      translationId:
          'Maka sesungguhnya bersama kesulitan ada kemudahan. Sesungguhnya bersama kesulitan itu ada kemudahan.',
      reflectionSummary:
          'Allah menggunakan kata "ma\'a" (bersama), bukan "ba\'da" (setelah). Artinya, di dalam setiap ujian yang sedang kamu pikul hari ini, Allah sudah menyertakan jalan keluar dan kekuatan di dalamnya.',
    ),
    DailyAyah(
      surahName: 'Ar-Ra\'d',
      surahNumber: 13,
      ayahNumber: 28,
      arabicText: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      latinText: 'Alā bi dzikrillāhi tathma\'innul-qulūb.',
      translationId:
          'Ingatlah, hanya dengan mengingat Allah hati menjadi tenteram.',
      reflectionSummary:
          'Gelisah sering muncul karena hati terlalu penuh memikirkan hal yang di luar kendali kita. Luangkan sejenak untuk berdzikir dan kembalikan segala urusan kepada Sang Pemilik Hati.',
    ),
    DailyAyah(
      surahName: 'Al-Baqarah',
      surahNumber: 2,
      ayahNumber: 186,
      arabicText: 'فَإِنِّي قَرِيبٌ ۖ أُجِيبُ دَعْوَةَ الدَّاعِ إِذَا دَعَانِ',
      latinText: 'Fa innī qarīb, ujību da\'watad-dā\'i idzā da\'ān.',
      translationId:
          'Maka sesungguhnya Aku dekat. Aku mengabulkan permohonan orang yang berdoa apabila ia memohon kepada-Ku.',
      reflectionSummary:
          'Tidak perlu merangkai kata yang rumit untuk mengadu kepada Allah. Bahkan bisikan doa di sela kesibukan dan sujud panjangmu didengar langsung oleh-Nya.',
    ),
  ];

  int currentAyahIndex = 0;
  DailyAyah get todayAyah => curatedAyahs[currentAyahIndex];
  bool isAyahReflected = false;
  bool isAyahBookmarked = false;

  // Jadwal Sholat & Countdown
  List<PrayerItem> prayers = [];
  String nextPrayerName = 'Ashar';
  String nextPrayerTimeStr = '15:12';
  String nextPrayerCountdown = '01:24:12';
  double sunProgress = 0.62;
  bool isNightTime = false;
  String imsakTimeStr = '04:05';
  String dhuhaTimeStr = '05:48';

  // Mutaba'ah / Habits Harian
  List<HabitItem> habits = [];
  int streakDays = 7;
  int bestStreak = 19;

  // Tabungan Umrah (Dalam Rupiah)
  double umrahTarget = 35000000;
  double umrahSaved = 23500000;
  int umrahDaysLeft = 285;
  String umrahPackageName = 'Umrah Reguler Syawal 1447 H';
  List<UmrahTransaction> umrahTransactions = [];

  // Ramadhan & Puasa Planner
  int ramadanDay = 14;
  int ramadanTotalDays = 30;
  String suhoorTime = '04:05';
  String iftarTime = '17:38';
  bool isFastingActive = true;
  int taraweehCompleted = 8;
  int quranJuzCompleted = 14;

  // Dzikir & Tasbih Digital
  static const List<DhikrPreset> dhikrPresets = [
    DhikrPreset(
      id: 'subhanallah',
      title: 'Tasbih',
      arabic: 'سُبْحَانَ اللَّهِ',
      latin: 'Subhānallāh',
      meaningId: 'Maha Suci Allah',
      target: 33,
    ),
    DhikrPreset(
      id: 'alhamdulillah',
      title: 'Tahmid',
      arabic: 'الْحَمْدُ لِلَّهِ',
      latin: 'Alhamdulillāh',
      meaningId: 'Segala puji bagi Allah',
      target: 33,
    ),
    DhikrPreset(
      id: 'allahuakbar',
      title: 'Takbir',
      arabic: 'اللَّهُ أَكْبَرُ',
      latin: 'Allāhu Akbar',
      meaningId: 'Allah Maha Besar',
      target: 33,
    ),
    DhikrPreset(
      id: 'istighfar',
      title: 'Istighfar',
      arabic: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ',
      latin: 'Astaghfirullāhal-\'azhīm',
      meaningId: 'Aku memohon ampun kepada Allah Yang Maha Agung',
      target: 100,
    ),
    DhikrPreset(
      id: 'sholawat',
      title: 'Sholawat Nabi',
      arabic: 'اللَّهُمَّ صَلِّ عَلَى سَيِّدِنَا مُحَمَّدٍ',
      latin: 'Allāhumma shalli \'alā Sayyidinā Muhammad',
      meaningId: 'Ya Allah, limpahkanlah rahmat kepada Nabi Muhammad ﷺ',
      target: 33,
    ),
  ];

  int currentDhikrIndex = 0;
  int dhikrCount = 18;
  int totalDailyDhikr = 142;

  DhikrPreset get activeDhikr => dhikrPresets[currentDhikrIndex];
  int get dhikrTarget => activeDhikr.target;
  String get currentDhikrPhrase =>
      '${activeDhikr.arabic} (${activeDhikr.latin})';

  // Pengaturan Hisab & Audio Muadzin
  String calculationMethod = 'Kemenag RI (Standar Indonesia)';
  String juristicMethod = 'Syafi\'i, Maliki, Hanbali (Jumhur)';
  String selectedMuadzin = 'Syaikh Mishary Rashid Alafasy';
  bool athanNotificationEnabled = true;
  bool suhoorNotificationEnabled = true;
  bool imsakAlertEnabled = true;
  String userName = 'Azhar Maulana';

  static const List<Map<String, String>> muadzinCatalog = [
    {
      'name': 'Syaikh Mishary Rashid Alafasy',
      'origin': 'Kuwait • Irama Hijaz Syahdu',
      'asset': 'audio/adhan_alafasy.mp3',
    },
    {
      'name': 'Syaikh Ali Ahmed Mulla (Masjidil Haram)',
      'origin': 'Makkah Al-Mukarramah • Khas Ka\'bah',
      'asset': 'audio/adhan_makkah.mp3',
    },
    {
      'name': 'Syaikh Mansoor Az-Zahrani (Madinah)',
      'origin': 'Masjid Nabawi Madinah • Lembut & Tenang',
      'asset': 'audio/adhan_madinah.mp3',
    },
    {
      'name': 'Adzan Merdu Nusantara (Kemenag RI)',
      'origin': 'Langgam khas Masjid Agung Indonesia',
      'asset': 'audio/adhan_nusantara.mp3',
    },
  ];

  String _assetForMuadzin(String muadzinName) {
    for (final item in muadzinCatalog) {
      if (item['name'] == muadzinName) {
        return item['asset']!;
      }
    }
    return 'audio/adhan_alafasy.mp3';
  }

  // ==================== AUDIO ADZAN ENGINE ====================
  void _ensureAudioPlayer() {
    if (_audioPlayer != null) return;
    _audioPlayer = AudioPlayer();
    _audioPlayer!.onPositionChanged.listen((pos) {
      adhanPosition = pos;
      notifyListeners();
    });
    _audioPlayer!.onDurationChanged.listen((dur) {
      if (dur.inSeconds > 0) {
        adhanDuration = dur;
        notifyListeners();
      }
    });
    _audioPlayer!.onPlayerComplete.listen((_) {
      isAdhanPlaying = false;
      adhanPosition = Duration.zero;
      notifyListeners();
    });
  }

  Future<void> togglePlayAdhan({String? muadzinOverride}) async {
    _ensureAudioPlayer();
    final targetMuadzin = muadzinOverride ?? selectedMuadzin;

    try {
      // Jika sedang memutar muadzin yang sama -> Pause / Stop
      if (isAdhanPlaying && activeAudioMuadzin == targetMuadzin) {
        await _audioPlayer!.pause();
        isAdhanPlaying = false;
        notifyListeners();
        return;
      }

      isAdhanLoading = true;
      activeAudioMuadzin = targetMuadzin;
      if (muadzinOverride != null) {
        selectedMuadzin = muadzinOverride;
      }
      notifyListeners();

      final assetPath = _assetForMuadzin(targetMuadzin);
      await _audioPlayer!.stop();
      await _audioPlayer!.setVolume(adhanVolume);
      await _audioPlayer!.play(AssetSource(assetPath));

      isAdhanPlaying = true;
      isAdhanLoading = false;
      notifyListeners();
    } catch (e) {
      isAdhanLoading = false;
      isAdhanPlaying = false;
      notifyListeners();
    }
  }

  Future<void> stopAdhan() async {
    if (_audioPlayer == null) return;
    await _audioPlayer!.stop();
    isAdhanPlaying = false;
    adhanPosition = Duration.zero;
    notifyListeners();
  }

  Future<void> seekAdhan(Duration position) async {
    if (_audioPlayer == null) return;
    await _audioPlayer!.seek(position);
    adhanPosition = position;
    notifyListeners();
  }

  Future<void> setAdhanVolume(double volume) async {
    adhanVolume = volume.clamp(0.0, 1.0);
    if (_audioPlayer != null) {
      await _audioPlayer!.setVolume(adhanVolume);
    }
    notifyListeners();
  }

  // ==================== SENSOR KOMPAS & GPS ENGINE ====================
  void startCompassSensor() {
    if (_magnetometerSub != null) return;
    try {
      _magnetometerSub = magnetometerEventStream(
        samplingPeriod: SensorInterval.uiInterval,
      ).listen(
        (MagnetometerEvent event) {
          if (event.x == 0 && event.y == 0) return;
          // Hitung azimuth kompas dari medan magnet X dan Y
          double rawHeading = math.atan2(event.y, event.x) * (180.0 / math.pi);
          rawHeading = (rawHeading + 360.0) % 360.0;

          // Low-pass filter agar pergerakan kompas mulus & tidak bergetar
          double delta = rawHeading - deviceHeading;
          if (delta > 180) delta -= 360;
          if (delta < -180) delta += 360;
          deviceHeading = (deviceHeading + delta * 0.22 + 360.0) % 360.0;
          isSensorActive = true;

          _checkQiblaHapticFeedback();
          notifyListeners();
        },
        onError: (_) {
          isSensorActive = false;
          notifyListeners();
        },
      );
    } catch (_) {
      isSensorActive = false;
    }
  }

  void stopCompassSensor() {
    _magnetometerSub?.cancel();
    _magnetometerSub = null;
    isSensorActive = false;
  }

  void _checkQiblaHapticFeedback() {
    final nowFacing = isFacingQibla;
    if (nowFacing && !_wasFacingQibla) {
      HapticFeedback.mediumImpact();
    }
    _wasFacingQibla = nowFacing;
  }

  /// Putar arah hadap secara manual (untuk di Laptop / Web atau kalibrasi manual)
  void setManualHeading(double newHeading) {
    deviceHeading = (newHeading % 360 + 360) % 360;
    _checkQiblaHapticFeedback();
    notifyListeners();
  }

  void rotateManualCompassBy(double deltaDegrees) {
    setManualHeading(deviceHeading + deltaDegrees);
  }

  void snapToQiblaDirection() {
    setManualHeading(qiblaHeading);
  }

  /// Deteksi lokasi GPS presisi pengguna (Berfungsi di Browser Web & HP Android/iOS)
  Future<bool> detectGpsLocation() async {
    isLocatingGps = true;
    gpsStatusMessage = 'Mendeteksi titik koordinat GPS...';
    notifyListeners();

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        isLocatingGps = false;
        gpsStatusMessage =
            'Izin lokasi belum diberikan. Menggunakan lokasi kota pilihan.';
        notifyListeners();
        return false;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      // Cari kota terdekat di Indonesia sebagai referensi zona waktu
      IndonesianCity nearest = availableCities.first;
      double minKm = double.infinity;
      for (final city in availableCities) {
        final d = _calculateDistanceKm(
          pos.latitude,
          pos.longitude,
          city.latitude,
          city.longitude,
        );
        if (d < minKm) {
          minKm = d;
          nearest = city;
        }
      }

      // Tentukan zona waktu Indonesia berdasarkan bujur (WIB / WITA / WIT)
      int offsetHours = nearest.utcOffsetHours;
      String tzCode = nearest.timezoneCode;
      if (pos.longitude >= 135.0) {
        offsetHours = 9;
        tzCode = 'WIT';
      } else if (pos.longitude >= 114.5) {
        offsetHours = 8;
        tzCode = 'WITA';
      } else {
        offsetHours = 7;
        tzCode = 'WIB';
      }

      currentCity = IndonesianCity(
        name: minKm <= 60 ? nearest.name : 'Lokasi GPS',
        province:
            '${pos.latitude.toStringAsFixed(3)}, ${pos.longitude.toStringAsFixed(3)}',
        latitude: pos.latitude,
        longitude: pos.longitude,
        utcOffsetHours: offsetHours,
        timezoneCode: tzCode,
      );

      isUsingExactGps = true;
      isLocatingGps = false;
      gpsStatusMessage =
          'Koordinat GPS presisi aktif (${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)})';
      prayers.clear();
      _recalculatePrayerAndQibla();
      notifyListeners();
      return true;
    } catch (e) {
      isLocatingGps = false;
      gpsStatusMessage =
          'GPS tidak terjangkau, menggunakan koordinat ${currentCity.name}.';
      notifyListeners();
      return false;
    }
  }

  void _initStaticData() {
    habits = [
      HabitItem(
        id: 'h1',
        title: 'Sholat Fardhu 5 Waktu Tepat Waktu',
        subtitle: 'Berjamaah di masjid / awal waktu',
        category: 'Sholat',
        rewardNote: 'Amalan paling utama',
        icon: Icons.mosque_rounded,
        isCompleted: true,
      ),
      HabitItem(
        id: 'h2',
        title: 'Dzikir Pagi & Petang (Al-Ma\'tsurat)',
        subtitle: 'Perlindungan & ketenangan hati harian',
        category: 'Dzikir',
        rewardNote: '15 menit',
        icon: Icons.auto_awesome_rounded,
        isCompleted: true,
      ),
      HabitItem(
        id: 'h3',
        title: 'Tilawah Al-Qur\'an (Minimal 1 Ain / 2 Halaman)',
        subtitle: 'Lanjut bacaan Juz 14 • QS. Al-Hijr',
        category: 'Al-Qur\'an',
        rewardNote: '10 kebaikan / huruf',
        icon: Icons.menu_book_rounded,
        isCompleted: true,
      ),
      HabitItem(
        id: 'h4',
        title: 'Sholat Sunnah Dhuha (2 - 4 Rakaat)',
        subtitle: 'Pagi hari pukul 06:30 – 11:00',
        category: 'Sunnah',
        rewardNote: 'Sedekah 360 persendian',
        icon: Icons.wb_sunny_rounded,
        isCompleted: true,
      ),
      HabitItem(
        id: 'h5',
        title: 'Sedekah Subuh',
        subtitle: 'Transfer QRIS masjid / bantu sesama',
        category: 'Sedekah',
        rewardNote: 'Didoakan malaikat',
        icon: Icons.volunteer_activism_rounded,
        isCompleted: true,
      ),
      HabitItem(
        id: 'h6',
        title: 'Qiyamul Lail / Sholat Tahajjud & Witir',
        subtitle: 'Sepertiga malam terakhir sebelum Imsak',
        category: 'Sunnah',
        rewardNote: 'Waktu doa mustajab',
        icon: Icons.nights_stay_rounded,
        isCompleted: false,
      ),
      HabitItem(
        id: 'h7',
        title: 'Baca QS. Al-Mulk Sebelum Tidur',
        subtitle: '30 ayat penyelamat di alam kubur',
        category: 'Al-Qur\'an',
        rewardNote: 'Sunnah sebelum tidur',
        icon: Icons.bedtime_rounded,
        isCompleted: false,
      ),
    ];

    umrahTransactions = [
      UmrahTransaction(
        id: 't1',
        title: 'Setoran Rutin Bulanan (Auto-Debet BSI)',
        amount: 2500000,
        date: DateTime.now().subtract(const Duration(days: 3)),
        category: 'Tabungan Rutin',
      ),
      UmrahTransaction(
        id: 't2',
        title: 'Sisihan Bonus Project & Freelance',
        amount: 4000000,
        date: DateTime.now().subtract(const Duration(days: 14)),
        category: 'Rezeki Tambahan',
      ),
      UmrahTransaction(
        id: 't3',
        title: 'Setoran Rutin Bulanan',
        amount: 2500000,
        date: DateTime.now().subtract(const Duration(days: 34)),
        category: 'Tabungan Rutin',
      ),
      UmrahTransaction(
        id: 't4',
        title: 'Setoran Awal Pembukaan Rekening Haji/Umrah',
        amount: 14500000,
        date: DateTime.now().subtract(const Duration(days: 75)),
        category: 'Dana Awal',
      ),
    ];
  }

  CalculationParameters _buildCalculationParams() {
    CalculationParameters params;
    if (calculationMethod.contains('Kemenag')) {
      params = CalculationParameters(fajrAngle: 20.0, ishaAngle: 18.0)
          .withMethodAdjustments(
        PrayerAdjustments(
          fajr: 2,
          sunrise: -2,
          dhuhr: 2,
          asr: 2,
          maghrib: 2,
          isha: 2,
        ),
      );
    } else if (calculationMethod.contains('MUIS')) {
      params = CalculationMethod.singapore.getParameters();
    } else if (calculationMethod.contains('Ummul Qura')) {
      params = CalculationMethod.umm_al_qura.getParameters();
    } else if (calculationMethod.contains('ISNA')) {
      params = CalculationMethod.north_america.getParameters();
    } else {
      params = CalculationMethod.muslim_world_league.getParameters();
    }

    params.madhab =
        juristicMethod.contains('Hanafi') ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

  void _recalculatePrayerAndQibla() {
    final coords = Coordinates(currentCity.latitude, currentCity.longitude);
    final params = _buildCalculationParams();
    final offset = Duration(hours: currentCity.utcOffsetHours);
    final nowUtc = DateTime.now().toUtc();
    final cityNow = nowUtc.add(offset);

    final dateComps = DateComponents(cityNow.year, cityNow.month, cityNow.day);
    final prayerTimes =
        PrayerTimes(coords, dateComps, params, utcOffset: offset);

    final fajrTime = prayerTimes.fajr;
    final sunriseTime = prayerTimes.sunrise;
    final dhuhrTime = prayerTimes.dhuhr;
    final asrTime = prayerTimes.asr;
    final maghribTime = prayerTimes.maghrib;
    final ishaTime = prayerTimes.isha;

    final imsakTime = fajrTime.subtract(const Duration(minutes: 10));
    final dhuhaTime = sunriseTime.add(const Duration(minutes: 20));

    imsakTimeStr = _fmtHm(imsakTime);
    dhuhaTimeStr = _fmtHm(dhuhaTime);
    suhoorTime = imsakTimeStr;
    iftarTime = _fmtHm(maghribTime);

    final oldCompletion = {
      for (final p in prayers) p.id: p.isCompleted,
    };
    final oldNotif = {
      for (final p in prayers) p.id: p.isNotificationOn,
    };

    prayers = [
      PrayerItem(
        id: 'imsak',
        name: 'Imsak',
        arabicName: 'الإمساك',
        rakaatInfo: '10 menit sebelum Subuh',
        dateTime: imsakTime,
        timeString: _fmtHm(imsakTime),
        icon: Icons.dark_mode_outlined,
        isObligatory: false,
        isCompleted: oldCompletion['imsak'] ?? cityNow.isAfter(imsakTime),
        isNotificationOn: oldNotif['imsak'] ?? imsakAlertEnabled,
      ),
      PrayerItem(
        id: 'subuh',
        name: 'Subuh',
        arabicName: 'الفجر',
        rakaatInfo: '2 Rakaat Fardhu • Qabliyah Subuh',
        dateTime: fajrTime,
        timeString: _fmtHm(fajrTime),
        icon: Icons.wb_twilight_rounded,
        isObligatory: true,
        isCompleted: oldCompletion['subuh'] ?? cityNow.isAfter(sunriseTime),
        isNotificationOn: oldNotif['subuh'] ?? true,
      ),
      PrayerItem(
        id: 'terbit',
        name: 'Terbit',
        arabicName: 'الشروق',
        rakaatInfo: 'Awal waktu Syuruq • Dhuha ${_fmtHm(dhuhaTime)}',
        dateTime: sunriseTime,
        timeString: _fmtHm(sunriseTime),
        icon: Icons.wb_sunny_outlined,
        isObligatory: false,
        isCompleted: oldCompletion['terbit'] ?? cityNow.isAfter(dhuhrTime),
        isNotificationOn: oldNotif['terbit'] ?? false,
      ),
      PrayerItem(
        id: 'dzuhur',
        name: 'Dzuhur',
        arabicName: 'الظهر',
        rakaatInfo: '4 Rakaat Fardhu • Rawatib Qabliyah & Ba\'diyah',
        dateTime: dhuhrTime,
        timeString: _fmtHm(dhuhrTime),
        icon: Icons.wb_sunny_rounded,
        isObligatory: true,
        isCompleted: oldCompletion['dzuhur'] ?? cityNow.isAfter(asrTime),
        isNotificationOn: oldNotif['dzuhur'] ?? true,
      ),
      PrayerItem(
        id: 'ashar',
        name: 'Ashar',
        arabicName: 'العصر',
        rakaatInfo: '4 Rakaat Fardhu • Waktu utama sore hari',
        dateTime: asrTime,
        timeString: _fmtHm(asrTime),
        icon: Icons.wb_cloudy_rounded,
        isObligatory: true,
        isCompleted: oldCompletion['ashar'] ?? cityNow.isAfter(maghribTime),
        isNotificationOn: oldNotif['ashar'] ?? true,
      ),
      PrayerItem(
        id: 'maghrib',
        name: 'Maghrib',
        arabicName: 'المغرب',
        rakaatInfo: '3 Rakaat Fardhu • Waktu buka puasa',
        dateTime: maghribTime,
        timeString: _fmtHm(maghribTime),
        icon: Icons.nights_stay_outlined,
        isObligatory: true,
        isCompleted: oldCompletion['maghrib'] ?? cityNow.isAfter(ishaTime),
        isNotificationOn: oldNotif['maghrib'] ?? true,
      ),
      PrayerItem(
        id: 'isya',
        name: 'Isya',
        arabicName: 'العشاء',
        rakaatInfo: '4 Rakaat Fardhu • Dilanjut Ba\'diyah & Witir',
        dateTime: ishaTime,
        timeString: _fmtHm(ishaTime),
        icon: Icons.nightlight_round,
        isObligatory: true,
        isCompleted: oldCompletion['isya'] ?? false,
        isNotificationOn: oldNotif['isya'] ?? true,
      ),
    ];

    // Qibla & Jarak ke Ka'bah
    qiblaHeading = Qibla(coords).direction;
    if (!isSensorActive) {
      // Mulai dengan posisi kompas sedikit miring 18° agar user bisa merasakan putaran kompasnya
      deviceHeading = (qiblaHeading - 18.0 + 360.0) % 360.0;
    }
    distanceToMakkahKm = _calculateDistanceKm(
      currentCity.latitude,
      currentCity.longitude,
      21.422487,
      39.826206,
    );

    final hijri = HijriCalendar.fromDate(
      DateTime(cityNow.year, cityNow.month, cityNow.day),
    );
    hijriDate =
        '${hijri.hDay} ${_hijriMonthNameId(hijri.hMonth)} ${hijri.hYear} H';
    gregorianDateStr =
        '${_dayNameId(cityNow.weekday)}, ${cityNow.day} ${_monthNameId(cityNow.month)} ${cityNow.year}';

    _updateLiveCountdown();
  }

  void startLiveTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateLiveCountdown();
      notifyListeners();
    });
  }

  void stopLiveTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  void _updateLiveCountdown() {
    if (prayers.isEmpty) return;
    final offset = Duration(hours: currentCity.utcOffsetHours);
    final cityNow = DateTime.now().toUtc().add(offset);

    final obligatoryPrayers = prayers.where((p) => p.isObligatory).toList();
    PrayerItem? upcoming;
    for (final p in obligatoryPrayers) {
      if (p.dateTime.isAfter(cityNow)) {
        upcoming = p;
        break;
      }
    }

    DateTime targetTime;
    if (upcoming != null) {
      nextPrayerName = upcoming.name;
      nextPrayerTimeStr = upcoming.timeString;
      targetTime = upcoming.dateTime;
    } else {
      final subuh = obligatoryPrayers.first;
      nextPrayerName = subuh.name;
      nextPrayerTimeStr = subuh.timeString;
      targetTime = subuh.dateTime.add(const Duration(days: 1));
    }

    final diff = targetTime.difference(cityNow);
    final totalSecs = diff.inSeconds.clamp(0, 86400);
    final h = (totalSecs ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSecs % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSecs % 60).toString().padLeft(2, '0');
    nextPrayerCountdown = '$h:$m:$s';

    // Otomatis kumandangkan adzan tepat saat waktu sholat masuk (00:00:00)
    if (totalSecs == 0 && athanNotificationEnabled && !isAdhanPlaying) {
      togglePlayAdhan();
    }

    final subuhTime = prayers.firstWhere((p) => p.id == 'subuh').dateTime;
    final maghribTime = prayers.firstWhere((p) => p.id == 'maghrib').dateTime;
    if (cityNow.isBefore(subuhTime)) {
      isNightTime = true;
      sunProgress = 0.08;
    } else if (cityNow.isAfter(maghribTime)) {
      isNightTime = true;
      sunProgress = 0.92;
    } else {
      isNightTime = false;
      final totalDaylight = maghribTime.difference(subuhTime).inSeconds;
      final elapsed = cityNow.difference(subuhTime).inSeconds;
      sunProgress = totalDaylight > 0
          ? (elapsed / totalDaylight).clamp(0.05, 0.95)
          : 0.5;
    }
  }

  static String _fmtHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static double _calculateDistanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLon = (lon2 - lon1) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  static String _hijriMonthNameId(int month) {
    const months = [
      'Muharram',
      'Safar',
      'Rabiul Awal',
      'Rabiul Akhir',
      'Jumadil Awal',
      'Jumadil Akhir',
      'Rajab',
      'Sya\'ban',
      'Ramadhan',
      'Syawal',
      'Dzulqa\'dah',
      'Dzulhijjah',
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  static String _dayNameId(int weekday) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return days[(weekday - 1).clamp(0, 6)];
  }

  static String _monthNameId(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  double get habitsCompletionRate {
    if (habits.isEmpty) return 0.0;
    final completed = habits.where((h) => h.isCompleted).length;
    return completed / habits.length;
  }

  int get completedHabitsCount => habits.where((h) => h.isCompleted).length;

  void toggleHabit(String id) {
    final index = habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      habits[index].isCompleted = !habits[index].isCompleted;
      notifyListeners();
    }
  }

  void addHabit(String title, String subtitle, String category) {
    habits.add(
      HabitItem(
        id: 'h_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        subtitle: subtitle,
        category: category,
        rewardNote: 'Amalan rutin',
        icon: Icons.stars_rounded,
        isCompleted: false,
      ),
    );
    notifyListeners();
  }

  void togglePrayerCompleted(String prayerName) {
    final index = prayers.indexWhere((p) => p.name == prayerName);
    if (index != -1) {
      prayers[index].isCompleted = !prayers[index].isCompleted;
      notifyListeners();
    }
  }

  void togglePrayerNotification(String prayerName) {
    final index = prayers.indexWhere((p) => p.name == prayerName);
    if (index != -1) {
      prayers[index].isNotificationOn = !prayers[index].isNotificationOn;
      notifyListeners();
    }
  }

  void selectIndonesianCity(IndonesianCity city) {
    currentCity = city;
    isUsingExactGps = false;
    gpsStatusMessage = null;
    prayers.clear();
    _recalculatePrayerAndQibla();
    notifyListeners();
  }

  void switchCity(String cityQuery) {
    final match = availableCities.firstWhere(
      (c) =>
          c.name.toLowerCase().contains(cityQuery.toLowerCase()) ||
          cityQuery.toLowerCase().contains(c.name.toLowerCase()),
      orElse: () => availableCities.first,
    );
    selectIndonesianCity(match);
  }

  void addUmrahContribution(double amount, String note) {
    if (amount <= 0) return;
    umrahSaved += amount;
    umrahTransactions.insert(
      0,
      UmrahTransaction(
        id: 't_${DateTime.now().millisecondsSinceEpoch}',
        title: note.isEmpty ? 'Setoran Tabungan Mandiri' : note,
        amount: amount,
        date: DateTime.now(),
        category: 'Setoran Mandiri',
      ),
    );
    notifyListeners();
  }

  void updateUmrahTarget(double newTarget, String packageTitle) {
    if (newTarget <= 0) return;
    umrahTarget = newTarget;
    if (packageTitle.isNotEmpty) {
      umrahPackageName = packageTitle;
    }
    notifyListeners();
  }

  double get umrahProgressPercentage {
    if (umrahTarget <= 0) return 0.0;
    return (umrahSaved / umrahTarget).clamp(0.0, 1.0);
  }

  void incrementTasbeeh() {
    totalDailyDhikr++;
    if (dhikrCount < dhikrTarget) {
      dhikrCount++;
    } else {
      dhikrCount = 1;
    }
    notifyListeners();
  }

  void resetTasbeeh() {
    dhikrCount = 0;
    notifyListeners();
  }

  void selectDhikrPreset(int index) {
    if (index >= 0 && index < dhikrPresets.length) {
      currentDhikrIndex = index;
      dhikrCount = 0;
      notifyListeners();
    }
  }

  void toggleAyahReflection() {
    isAyahReflected = !isAyahReflected;
    notifyListeners();
  }

  void toggleAyahBookmark() {
    isAyahBookmarked = !isAyahBookmarked;
    notifyListeners();
  }

  void nextCuratedAyah() {
    currentAyahIndex = (currentAyahIndex + 1) % curatedAyahs.length;
    notifyListeners();
  }

  void toggleFasting() {
    isFastingActive = !isFastingActive;
    notifyListeners();
  }

  void incrementTaraweeh() {
    if (taraweehCompleted < 20) {
      taraweehCompleted += 2;
    } else {
      taraweehCompleted = 0;
    }
    notifyListeners();
  }

  void incrementQuranJuz() {
    if (quranJuzCompleted < 30) {
      quranJuzCompleted++;
    } else {
      quranJuzCompleted = 1;
    }
    notifyListeners();
  }

  void toggleAthanNotification() {
    athanNotificationEnabled = !athanNotificationEnabled;
    notifyListeners();
  }

  void setAthanNotification(bool enabled) {
    athanNotificationEnabled = enabled;
    notifyListeners();
  }

  void setSuhoorNotification(bool enabled) {
    suhoorNotificationEnabled = enabled;
    notifyListeners();
  }

  void setImsakAlert(bool enabled) {
    imsakAlertEnabled = enabled;
    notifyListeners();
  }

  void setCalculationMethod(String method) {
    calculationMethod = method;
    _recalculatePrayerAndQibla();
    notifyListeners();
  }

  void setJuristicMethod(String method) {
    juristicMethod = method;
    _recalculatePrayerAndQibla();
    notifyListeners();
  }

  void setMuadzin(String muadzin) {
    selectedMuadzin = muadzin;
    notifyListeners();
  }
}
