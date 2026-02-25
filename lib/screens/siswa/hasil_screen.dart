// hasil_screen.dart
import 'package:flutter/material.dart';
import '../../models/hasil_model.dart';
import '../../models/soal_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';

class HasilScreen extends StatelessWidget {
  final HasilModel hasil;
  final AturanModel aturan;

  const HasilScreen({super.key, required this.hasil, required this.aturan});

  @override
  Widget build(BuildContext context) {
    final mapelColor = AppTheme.mapelColors[hasil.mapel] ?? Colors.blue;
    final durasi = '${hasil.durasiDetik ~/ 60}m ${hasil.durasiDetik % 60}s';

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Hero result
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: hasil.lulus
                        ? [const Color(0xFF1B5E20), const Color(0xFF4CAF50)]
                        : [const Color(0xFFB71C1C), const Color(0xFFEF5350)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    // Big emoji
                    Text(hasil.lulus ? '🎉' : '😔', style: const TextStyle(fontSize: 64)),
                    const SizedBox(height: 12),
                    Text(
                      hasil.lulus ? 'Selamat! Kamu Lulus!' : 'Tetap Semangat!',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasil.lulus ? 'Kamu berhasil mengerjakan quiz dengan baik' : 'Coba lagi untuk mendapatkan nilai lebih baik',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    // Score circle
                    Container(
                      width: 120, height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.2),
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${hasil.persentase.toStringAsFixed(0)}%',
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          Text(hasil.grade, style: const TextStyle(color: Colors.yellow, fontSize: 22, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Stats
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _ResultStat('Benar', '${hasil.jawabanBenar}', Icons.check_circle, Colors.green)),
                        Expanded(child: _ResultStat('Salah', '${hasil.totalSoal - hasil.jawabanBenar}', Icons.cancel, Colors.red)),
                        Expanded(child: _ResultStat('Durasi', durasi, Icons.timer, Colors.orange)),
                        Expanded(child: _ResultStat('Poin', '${hasil.totalPoin}', Icons.stars, Colors.amber)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Detail jawaban
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Pembahasan Jawaban', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    ...hasil.detailJawaban.asMap().entries.map((e) {
                      final i = e.key;
                      final d = e.value;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: d.benar ? Colors.green.withOpacity(0.05) : Colors.red.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: d.benar ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(d.benar ? Icons.check_circle : Icons.cancel, color: d.benar ? Colors.green : Colors.red, size: 18),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${i + 1}. ${d.pertanyaan}',
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                ),
                                if (d.benar)
                                  Text('+${d.poin} poin', style: const TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: (d.benar ? Colors.green : Colors.red).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text('Jawabanmu: ${d.jawabanSiswa}', style: TextStyle(color: d.benar ? Colors.green[700] : Colors.red[700], fontSize: 12)),
                            ),
                            if (!d.benar) ...[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                                child: Text('Jawaban benar: ${d.jawabanBenar}', style: TextStyle(color: Colors.green[700], fontSize: 12, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                            icon: const Icon(Icons.home),
                            label: const Text('Beranda'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                            icon: const Icon(Icons.replay),
                            label: const Text('Quiz Lagi'),
                            style: ElevatedButton.styleFrom(backgroundColor: mapelColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ResultStat(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 14)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
        ],
      ),
    );
  }
}
