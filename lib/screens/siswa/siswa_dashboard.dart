import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../services/database_service.dart';
import '../../models/hasil_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'quiz_screen.dart';
import 'riwayat_screen.dart';

class SiswaDashboard extends StatefulWidget {
  const SiswaDashboard({super.key});

  @override
  State<SiswaDashboard> createState() => _SiswaDashboardState();
}

class _SiswaDashboardState extends State<SiswaDashboard> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _HomeTab(),
          RiwayatScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  List<HasilModel> _recentHasil = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    if (auth.currentUser == null) return;
    final hasil = await DatabaseService().getHasilBySiswa(auth.currentUser!.id);
    setState(() {
      _recentHasil = hasil.take(3).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    // Calculate stats
    final totalQuiz = _recentHasil.length;
    final avgScore = totalQuiz > 0 ? _recentHasil.map((h) => h.persentase).reduce((a, b) => a + b) / totalQuiz : 0.0;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6A1B9A), Color(0xFFAB47BC), Color(0xFFCE93D8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Hai! 👋', style: TextStyle(color: Colors.white70, fontSize: 14)),
                                  Text(user?.nama ?? '', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                                  Text('Kelas ${user?.kelas ?? ''}', style: const TextStyle(color: Colors.white70)),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => _confirmLogout(context),
                                child: const CircleAvatar(
                                  backgroundColor: Colors.white24,
                                  child: Icon(Icons.logout, color: Colors.white, size: 20),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _QuickStat('Total Quiz', '$totalQuiz', Icons.quiz),
                              const SizedBox(width: 12),
                              _QuickStat('Rata-rata', '${avgScore.toStringAsFixed(0)}%', Icons.star),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              actions: const [],
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Mulai Belajar! 🚀', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Pilih mata pelajaran yang ingin kamu latih', style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.2,
                      children: AppConstants.mapelList.map((mapel) {
                        final color = AppTheme.mapelColors[mapel] ?? Colors.blue;
                        final icon = AppTheme.mapelIcons[mapel] ?? Icons.quiz;
                        return GradientCard(
                          colors: [color, color.withOpacity(0.7)],
                          onTap: () => _startQuiz(mapel),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(icon, color: Colors.white, size: 36),
                              const SizedBox(height: 8),
                              Text(mapel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14), textAlign: TextAlign.center),
                              const SizedBox(height: 4),
                              const Text('Mulai Quiz →', style: TextStyle(color: Colors.white70, fontSize: 11)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),

                    if (_recentHasil.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Quiz Terakhir', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          TextButton(onPressed: () {}, child: const Text('Lihat Semua')),
                        ],
                      ),
                      ..._recentHasil.map((h) => _RecentHasilCard(hasil: h)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startQuiz(String mapel) {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(kelas: user.kelas ?? '4', mapel: mapel, siswaId: user.id, siswaNama: user.nama),
      ),
    ).then((_) => _loadData());
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _QuickStat(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentHasilCard extends StatelessWidget {
  final HasilModel hasil;

  const _RecentHasilCard({required this.hasil});

  @override
  Widget build(BuildContext context) {
    final mapelColor = AppTheme.mapelColors[hasil.mapel] ?? Colors.blue;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: GradeWidget(grade: hasil.grade, size: 40),
        title: Text(hasil.mapel, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ScoreProgressBar(percentage: hasil.persentase, height: 8),
            const SizedBox(height: 2),
            Text('${hasil.jawabanBenar}/${hasil.totalSoal} benar - ${hasil.persentase.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 11)),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: hasil.lulus ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            hasil.lulus ? 'LULUS' : 'ULANGI',
            style: TextStyle(color: hasil.lulus ? Colors.green : Colors.red, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
