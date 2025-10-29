import 'package:flutter/material.dart';
import '../models/amalan.dart';
import '../models/database_helper.dart';

class AmalanProvider with ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Amalan> _amalanList = [];
  
  List<Amalan> get amalanList => _amalanList;

  /// Weekly summary cache: key = weekday short name (Mon, Tue...), value = { 'completed': int, 'total': int }
  Map<String, Map<String, int>> _weeklySummary = {};
  Map<String, Map<String, int>> get weeklySummary => _weeklySummary;
  
  Future<void> loadAmalanHariIni() async {
    _amalanList = await _databaseHelper.getAmalanHariIni();
    notifyListeners();
    // refresh weekly summary after loading today's items
    await loadWeeklySummary();
  }

  Future<void> addAmalan(Amalan amalan) async {
    await _databaseHelper.insertAmalan(amalan);
    await loadAmalanHariIni();
  }

  Future<void> toggleAmalan(Amalan amalan) async {
    final updatedAmalan = Amalan(
      id: amalan.id,
      nama: amalan.nama,
      isCompleted: !amalan.isCompleted,
      catatan: amalan.catatan,
      kategori: amalan.kategori,
      tanggal: amalan.tanggal,
    );
    
    await _databaseHelper.updateAmalan(updatedAmalan);
    await loadAmalanHariIni();
  }

  Future<void> updateAmalan(Amalan amalan) async {
    await _databaseHelper.updateAmalan(amalan);
    await loadAmalanHariIni();
  }

  Future<void> deleteAmalan(int id) async {
    await _databaseHelper.deleteAmalan(id);
    await loadAmalanHariIni();
  }

  double getProgress() {
    if (_amalanList.isEmpty) return 0.0;
    int completed = _amalanList.where((amalan) => amalan.isCompleted).length;
    return completed / _amalanList.length;
  }

  /// Seed the database with a set of default daily amalan if there are none yet for today.
  Future<void> seedDefaultAmalan() async {
    final existing = await _databaseHelper.getAmalanHariIni();
    if (existing.isNotEmpty) {
      // already have today's data
      _amalanList = existing;
      notifyListeners();
      return;
    }

    final now = DateTime.now();
    final defaults = <Amalan>[
      Amalan(nama: 'Subuh', kategori: 'Shalat Wajib', tanggal: now),
      Amalan(nama: 'Dzuhur', kategori: 'Shalat Wajib', tanggal: now),
      Amalan(nama: 'Ashar', kategori: 'Shalat Wajib', tanggal: now),
      Amalan(nama: 'Maghrib', kategori: 'Shalat Wajib', tanggal: now),
      Amalan(nama: 'Isya', kategori: 'Shalat Wajib', tanggal: now),
      Amalan(nama: 'Dzikir Pagi', kategori: 'Dzikir', tanggal: now),
      Amalan(nama: 'Dzikir Petang', kategori: 'Dzikir', tanggal: now),
      Amalan(nama: 'Sedekah', kategori: 'Sedekah', tanggal: now),
      Amalan(nama: 'Membaca Al-Qur\'an', kategori: 'Al-Quran', tanggal: now),
    ];

    for (final a in defaults) {
      await _databaseHelper.insertAmalan(a);
    }

    await loadAmalanHariIni();
    await loadWeeklySummary();
  }

  /// Generate a summary for the last 7 days (including today).
  Future<void> loadWeeklySummary() async {
    final Map<String, Map<String, int>> map = {};
    final now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final items = await _databaseHelper.getAmalanForDate(day);
      final total = items.length;
      final completed = items.where((a) => a.isCompleted).length;
      final dayKey = _weekdayShort(day.weekday); // Eg: Mon
      map[dayKey] = {'completed': completed, 'total': total};
    }

    _weeklySummary = map;
    notifyListeners();
  }

  String _weekdayShort(int weekday) {
    // DateTime.weekday: 1 = Monday, 7 = Sunday
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[weekday - 1];
  }
}
