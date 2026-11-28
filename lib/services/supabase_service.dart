import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/activity_model.dart';
import 'storage_service.dart';
class SupabaseService {
  static final SupabaseClient _client = Supabase.instance.client;
  static const String _tableName = 'activities';
  // ==========================================
  // SINKRONISASI PENUH (LOCAL <-> SUPABASE)
  // ==========================================
  static Future<List<ActivityModel>> syncActivities() async {
    // 1. PUSH DELETES: Hapus data di Supabase yang sudah dihapus secara lokal
    final deletedIds = await StorageService.getDeletedIds();
    if (deletedIds.isNotEmpty) {
      await _client.from(_tableName).delete().inFilter('id', deletedIds);
      await StorageService.clearDeletedIds();
    }
    // 2. PUSH UPSERT: Kirim data lokal yang belum tersinkronisasi (isSynced == false)
    final localActivities = await StorageService.getActivities();
    final unsyncedActivities =
        localActivities.where((item) => !item.isSynced).toList();
    if (unsyncedActivities.isNotEmpty) {
      final payload =
          unsyncedActivities.map((item) => item.toSupabaseMap()).toList();
      await _client.from(_tableName).upsert(payload);
    }
    // 3. PULL DATA TERBARU: Ambil seluruh data dari Supabase sebagai acuan utama
    final List<dynamic> response = await _client
        .from(_tableName)
        .select()
        .order('created_at', ascending: false);
    final cloudActivities = response
        .map((row) => ActivityModel.fromSupabaseMap(row as Map<String, dynamic>))
        .toList();
    // 4. PERBARUI CACHE LOKAL dengan status isSynced = true
    await StorageService.saveAllActivities(cloudActivities);
    return cloudActivities;
  }
}