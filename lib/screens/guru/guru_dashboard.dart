import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../services/database_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'siswa_management_screen.dart';
import 'soal_management_screen.dart';
import 'aturan_screen.dart';
import 'hasil_guru_screen.dart';

class GuruDashboard extends StatefulWidget {
  const GuruDashboard({super.key});

  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard> {
  int _totalSiswa = 0;
  int _totalSoal = 0;
  int _totalHasil = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final db = DatabaseService();
    final siswa = await db.getAllSiswa();
    final soal = await db.getAllSoal();
    final hasil = await db.getAllHasil();
    if (mounted) {
      setState(() {
        _totalSiswa = siswa.length;
        _totalSoal = soal.length;
        _totalHasil = hasil.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF1565C0),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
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
                            Row(
                              children: [
                                const CircleAvatar(
                                  radius: 28,
                                  backgroundColor: Colors.white24,
                                  child: Icon(Icons.person,
                                      color: Colors.white, size: 30),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Selamat Datang,',
                                        style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13)),
                                    Text(
                                      auth.currentUser?.nama ?? 'Guru',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            IconButton(
                              onPressed: () => _confirmLogout(context),
                              icon:
                                  const Icon(Icons.logout, color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('Dashboard Guru',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats row
                  Row(
                    children: [
                      Expanded(
                          child: _StatCard(
                              label: 'Total Siswa',
                              value: '$_totalSiswa',
                              icon: Icons.people,
                              color: const Color(0xFF4CAF50))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _StatCard(
                              label: 'Total Soal',
                              value: '$_totalSoal',
                              icon: Icons.quiz,
                              color: const Color(0xFF2196F3))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _StatCard(
                              label: 'Hasil Quiz',
                              value: '$_totalHasil',
                              icon: Icons.assignment_turned_in,
                              color: const Color(0xFFFF9800))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Menu Guru',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                    children: [
                      _MenuCard(
                        title: 'Data Siswa',
                        subtitle: 'Kelola akun siswa',
                        icon: Icons.people,
                        colors: [
                          const Color(0xFF43A047),
                          const Color(0xFF66BB6A)
                        ],
                        onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const SiswaManagementScreen()))
                            .then((_) => _loadStats()),
                      ),
                      _MenuCard(
                        title: 'Bank Soal',
                        subtitle: 'Kelola soal quiz',
                        icon: Icons.quiz,
                        colors: [
                          const Color(0xFF1E88E5),
                          const Color(0xFF42A5F5)
                        ],
                        onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const SoalManagementScreen()))
                            .then((_) => _loadStats()),
                      ),
                      _MenuCard(
                        title: 'Aturan Quiz',
                        subtitle: 'Pengaturan quiz',
                        icon: Icons.settings,
                        colors: [
                          const Color(0xFF8E24AA),
                          const Color(0xFFAB47BC)
                        ],
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AturanScreen())),
                      ),
                      _MenuCard(
                        title: 'Hasil Siswa',
                        subtitle: 'Lihat & download',
                        icon: Icons.bar_chart,
                        colors: [
                          const Color(0xFFF4511E),
                          const Color(0xFFFF7043)
                        ],
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const HasilGuruScreen())),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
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

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      colors: colors,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
              Text(subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
