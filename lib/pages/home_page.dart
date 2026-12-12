import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/absensi_info.dart';
import '../models/activity_model.dart';
import '../models/student.dart';
import '../services/absensi_service.dart';
import '../services/storage_service.dart';
import '../services/student_service.dart';
import '../services/supabase_service.dart';
import '../services/location_service.dart';
import '../widgets/absensi_info_card.dart';
import '../widgets/custom_button.dart';
import '../widgets/student_info_card.dart';
import 'detail_data.dart';
import 'campus_map_page.dart'; 
class CampusGoHomePage extends StatefulWidget {
  const CampusGoHomePage({super.key});
  @override
  State<CampusGoHomePage> createState() => _CampusGoHomePageState();
}
class _CampusGoHomePageState extends State<CampusGoHomePage> {
  late Future<List<Student>> studentsFuture;
  late Future<AbsensiInfo> absensiFuture;
  // State untuk daftar aktivitas lokal & status sinkronisasi
  List<ActivityModel> _activities = [];
  bool _isSyncing = false;
  @override
  void initState() {
    super.initState();
    _loadAllData();
    _loadLocalActivities();
  }
  void _loadAllData() {
    studentsFuture = StudentService.loadStudents();
    absensiFuture = AbsensiService.fetchAbsensiInfo();
  }
  // READ: Memuat data aktivitas dari Local AsyncStorage
  Future<void> _loadLocalActivities() async {
    final data = await StorageService.getActivities();
    if (!mounted) return;
    setState(() {
      _activities = data;
    });
  }
  // CREATE & UPDATE: Dialog input aktivitas
  Future<void> _showActivityDialog({ActivityModel? existingActivity}) async {
    final TextEditingController controller = TextEditingController(
      text: existingActivity?.title ?? '',
    );
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            existingActivity == null ? 'Tambah Aktivitas' : 'Edit Aktivitas',
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Contoh: Kumpulkan Tugas Pemrograman Mobile',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                if (existingActivity == null) {
                  // Operasi CREATE ke Local Storage
                  final newActivity = ActivityModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: text,
                    createdAt: DateTime.now().toUtc().toIso8601String(),
                  );
                  await StorageService.addActivity(newActivity);
                } else {
                  // Operasi UPDATE ke Local Storage
                  final updated = existingActivity.copyWith(title: text);
                  await StorageService.updateActivity(updated);
                }
                if (!context.mounted) return;
                Navigator.pop(context);
                await _loadLocalActivities();
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }
  // UPDATE STATUS SELESAI (CHECKBOX)
  Future<void> _toggleComplete(ActivityModel activity) async {
    final updated = activity.copyWith(isCompleted: !activity.isCompleted);
    await StorageService.updateActivity(updated);
    await _loadLocalActivities();
  }
  // DELETE AKTIVITAS DARI LOKAL
  Future<void> _deleteActivity(String id) async {
    await StorageService.deleteActivity(id);
    await _loadLocalActivities();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Aktivitas dihapus dari penyimpanan lokal')),
    );
  }
  // SYNC: Menyinkronkan Local AsyncStorage <-> Supabase
  Future<void> _syncWithSupabase() async {
    setState(() {
      _isSyncing = true;
    });
    try {
      final syncedList = await SupabaseService.syncActivities();
      if (!mounted) return;
      setState(() {
        _activities = syncedList;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sinkronisasi ke Supabase berhasil!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal sinkronisasi (Mode Offline): $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }
  void reloadStudents() {
    setState(() {
      studentsFuture = StudentService.loadStudents();
    });
  }
  void reloadAbsensi() {
    setState(() {
      absensiFuture = AbsensiService.fetchAbsensiInfo();
    });
  }
  void _navigateToDetail() {
    const String nim = '1234567890';
    const String name = 'John Doe';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DetailData(nama: name, nim: nim),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final int unsyncedCount =
        _activities.where((item) => !item.isSynced).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusGo'),
        actions: [
          // Tombol Sinkronisasi di AppBar
          IconButton(
            tooltip: 'Sync ke Supabase',
            onPressed: _isSyncing ? null : _syncWithSupabase,
            icon: _isSyncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Badge(
                    isLabelVisible: unsyncedCount > 0,
                    label: Text('$unsyncedCount'),
                    child: const Icon(Icons.cloud_sync),
                  ),
          ),
        ],
      ),
      body: FutureBuilder<List<Student>>(
        future: studentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 56, color: Colors.red),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal membaca data mahasiswa.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    CampusButton(label: 'Coba Lagi', onPressed: reloadStudents),
                  ],
                ),
              ),
            );
          }
          final students = snapshot.data ?? <Student>[];
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                const Icon(Icons.school, size: 64),
                const SizedBox(height: 8),
                const Text(
                  'CampusGo',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const Text('Mobile Academic Information System'),
                const SizedBox(height: 16),
                // TOMBOL AKSI UTAMA
                CampusButton(
                  label: 'Tambah Aktivitas Baru',
                  icon: Icons.add_task,
                  type: CampusButtonType.primary,
                  onPressed: () => _showActivityDialog(),
                ),
                const SizedBox(height: 10),
                CampusButton(
                  label: _isSyncing
                      ? 'Menyinkronkan...'
                      : 'Sync Cloud ($unsyncedCount Belum Sync)',
                  icon: Icons.cloud_upload,
                  type: CampusButtonType.secondary,
                  onPressed: _isSyncing ? () {} : _syncWithSupabase,
                ),
                const SizedBox(height: 10),
                CampusButton(
                  label: 'Lihat Jadwal',
                  icon: Icons.calendar_today,
                  type: CampusButtonType.tertiary,
                  onPressed: _navigateToDetail,
                ),
                const SizedBox(height: 20),
                // ==========================================
                // SECTION 1: CRUD AKTIVITAS (ASYNCSTORAGE + SUPABASE)
                // ==========================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Aktivitas (Local & Cloud)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_activities.length} Item',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (_activities.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Belum ada aktivitas. Tekan "Tambah Aktivitas Baru".',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _activities.length,
                    itemBuilder: (context, index) {
                      final activity = _activities[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: Checkbox(
                            value: activity.isCompleted,
                            onChanged: (_) => _toggleComplete(activity),
                          ),
                          title: Text(
                            activity.title,
                            style: TextStyle(
                              decoration: activity.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Row(
                            children: [
                              Icon(
                                activity.isSynced
                                    ? Icons.cloud_done
                                    : Icons.cloud_off,
                                size: 14,
                                color: activity.isSynced
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                activity.isSynced
                                    ? 'Tersinkron ke Supabase'
                                    : 'Lokal (Belum Sync)',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 20),
                                onPressed: () => _showActivityDialog(
                                  existingActivity: activity,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  size: 20,
                                  color: Colors.red,
                                ),
                                onPressed: () => _deleteActivity(activity.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const Divider(height: 32),
                // ==========================================
                // SECTION 2: DAFTAR MAHASISWA (LOKAL JSON)
                // ==========================================
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Daftar Mahasiswa (Lokal JSON)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return StudentInfoCard(
                      nim: student.nim,
                      name: student.name,
                      major: student.major,
                      semester: student.semester,
                      email: student.email,
                      attendance: student.attendance,
                    );
                  },
                ),
                const SizedBox(height: 12),
                // ==========================================
                // SECTION 3: REST API GET (ABSENSI INFO)
                // ==========================================
                FutureBuilder<AbsensiInfo>(
                  future: absensiFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Text(
                              'Gagal memuat API Absensi: ${snapshot.error}',
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            CampusButton(
                              label: 'Coba Lagi Absensi',
                              onPressed: reloadAbsensi,
                            ),
                          ],
                        ),
                      );
                    }
                    if (snapshot.hasData) {
                      return AbsensiInfoCard(info: snapshot.data!);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}