import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity_model.dart';
class StorageService {
  static const String _keyActivities = 'local_activities_list';
  static const String _keyDeletedIds = 'deleted_activity_ids';
  // ==========================================
  // READ: Mengambil semua aktivitas dari lokal
  // ==========================================
  static Future<List<ActivityModel>> getActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_keyActivities);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    final List<dynamic> decodedList = jsonDecode(jsonString) as List<dynamic>;
    return decodedList
        .map((item) => ActivityModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
  // Helper internal untuk menyimpan seluruh list ke SharedPreferences
  static Future<void> saveAllActivities(List<ActivityModel> activities) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(
      activities.map((item) => item.toJson()).toList(),
    );
    await prefs.setString(_keyActivities, encodedList);
  }
  // ==========================================
  // CREATE: Menambah aktivitas baru ke lokal
  // ==========================================
  static Future<void> addActivity(ActivityModel newActivity) async {
    final activities = await getActivities();
    // Tambahkan di posisi paling atas dengan status isSynced = false
    activities.insert(0, newActivity.copyWith(isSynced: false));
    await saveAllActivities(activities);
  }
  // ==========================================
  // UPDATE: Mengubah judul atau status selesai
  // ==========================================
  static Future<void> updateActivity(ActivityModel updatedActivity) async {
    final activities = await getActivities();
    final index = activities.indexWhere((item) => item.id == updatedActivity.id);
    if (index != -1) {
      // Tandai isSynced = false karena ada perubahan lokal yang belum naik ke cloud
      activities[index] = updatedActivity.copyWith(isSynced: false);
      await saveAllActivities(activities);
    }
  }
  // ==========================================
  // DELETE: Menghapus aktivitas dari lokal
  // ==========================================
  static Future<void> deleteActivity(String id) async {
    final activities = await getActivities();
    final targetIndex = activities.indexWhere((item) => item.id == id);
    if (targetIndex != -1) {
      final targetItem = activities[targetIndex];
      activities.removeAt(targetIndex);
      await saveAllActivities(activities);
      // Jika data ini sebelumnya sudah pernah masuk ke cloud, catat ID-nya
      // agar ikut dihapus di Supabase saat proses Sync berikutnya
      if (targetItem.isSynced) {
        await _addDeletedId(id);
      }
    }
  }
  // ==========================================
  // MANAJEMEN ANTREAN ID TERHAPUS (UNTUK SYNC)
  // ==========================================
  static Future<void> _addDeletedId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> deletedIds = prefs.getStringList(_keyDeletedIds) ?? [];
    if (!deletedIds.contains(id)) {
      deletedIds.add(id);
      await prefs.setStringList(_keyDeletedIds, deletedIds);
    }
  }
  static Future<List<String>> getDeletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyDeletedIds) ?? [];
  }
  static Future<void> clearDeletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyDeletedIds);
  }
}