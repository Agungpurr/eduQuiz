import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/hasil_model.dart';
import '../../services/auth_provider.dart';
import '../../services/database_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  List<HasilModel> _hasilList = [];
  bool _loading = true;
  String _filterMapel = 'Semua';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    setState(() => _loading = true);
    _hasilList = await DatabaseService().getHasilBySiswa(user.id);
    setState(() => _loading = false);
  }

  List<HasilModel> get _filtered {
    if (_filterMapel == 'Semua') return _hasilList;
    return _hasilList.where((h) => h.mapel == _filterMapel).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final lulusCount = filtered.where((h) => h.lulus).length;
    final avgScore = filtered.isEmpty
        ? 0.0
        : filtered.map((h) => h.persentase).reduce((a, b) => a + b) /
            filtered.length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Riwayat Quiz'),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: Column(
          children: [
            // Filter
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['Semua', ...AppConstants.mapelList].map((m) {
                    final isActive = m == _filterMapel;
                    final color = m == 'Semua'
                        ? Colors.blue
                        : (AppTheme.mapelColors[m] ?? Colors.blue);
                    return GestureDetector(
                      onTap: () => setState(() => _filterMapel = m),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isActive ? color : color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          m,
                          style: TextStyle(
                              color: isActive ? Colors.white : color,
                              fontSize: 13,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Stats
            if (!_loading && filtered.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Stat('Total Quiz', '${filtered.length}', Colors.blue),
                    _Stat('Lulus', '$lulusCount', Colors.green),
                    _Stat('Tidak Lulus', '${filtered.length - lulusCount}',
                        Colors.red),
                    _Stat('Rata-rata', '${avgScore.toStringAsFixed(0)}%',
                        Colors.orange),
                  ],
                ),
              ),

            Expanded(
              child: _loading
                  ? const LoadingWidget(message: 'Memuat riwayat...')
                  : filtered.isEmpty
                      ? const EmptyState(
                          title: 'Belum ada riwayat',
                          subtitle:
                              'Mulai quiz untuk melihat riwayatmu di sini',
                          icon: Icons.history,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) =>
                              _RiwayatCard(hasil: filtered[i]),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Stat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}

class _RiwayatCard extends StatelessWidget {
  final HasilModel hasil;

  const _RiwayatCard({required this.hasil});

  @override
  Widget build(BuildContext context) {
    final mapelColor = AppTheme.mapelColors[hasil.mapel] ?? Colors.blue;
    final dateStr = DateFormat('dd MMM yyyy - HH:mm').format(hasil.selesaiAt);
    final durasi = '${hasil.durasiDetik ~/ 60}m ${hasil.durasiDetik % 60}s';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ExpansionTile(
        leading: GradeWidget(grade: hasil.grade, size: 44),
        title: Text(hasil.mapel,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ScoreProgressBar(percentage: hasil.persentase, height: 8),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  '${hasil.persentase.toStringAsFixed(0)}% | ${hasil.jawabanBenar}/${hasil.totalSoal} benar',
                  style: TextStyle(
                      fontSize: 12,
                      color: hasil.lulus ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(durasi,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
            Text(dateStr,
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
        childrenPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          // Detail jawaban
          ...hasil.detailJawaban.asMap().entries.map((e) {
            final i = e.key;
            final d = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: d.benar
                    ? Colors.green.withOpacity(0.05)
                    : Colors.red.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: d.benar
                        ? Colors.green.withOpacity(0.3)
                        : Colors.red.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(d.benar ? Icons.check_circle : Icons.cancel,
                          color: d.benar ? Colors.green : Colors.red, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text('${i + 1}. ${d.pertanyaan}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 12))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Jawabanmu: ${d.jawabanSiswa}',
                      style: TextStyle(
                          color: d.benar ? Colors.green[700] : Colors.red[700],
                          fontSize: 11)),
                  if (!d.benar)
                    Text('Benar: ${d.jawabanBenar}',
                        style: const TextStyle(
                            color: Colors.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
