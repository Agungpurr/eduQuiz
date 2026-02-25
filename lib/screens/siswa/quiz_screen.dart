import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/soal_model.dart';
import '../../models/hasil_model.dart';
import '../../services/database_service.dart';
import '../../utils/app_theme.dart';
import 'hasil_screen.dart';

class QuizScreen extends StatefulWidget {
  final String kelas;
  final String mapel;
  final String siswaId;
  final String siswaNama;

  const QuizScreen({
    super.key,
    required this.kelas,
    required this.mapel,
    required this.siswaId,
    required this.siswaNama,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with SingleTickerProviderStateMixin {
  final _db = DatabaseService();
  List<SoalModel> _soalList = [];
  AturanModel? _aturan;
  bool _loading = true;
  String? _error;
  int _currentIndex = 0;
  int? _selectedAnswer;
  bool _answered = false;
  final Map<int, int> _answers = {}; // soalIndex -> pilihan index
  int _timeLeft = 0;
  Timer? _timer;
  int _totalTime = 0;
  bool _quizFinished = false;

  late AnimationController _animCtrl;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _progressAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut));
    _loadQuiz();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadQuiz() async {
    try {
      _aturan = await _db.getAturan(widget.kelas, widget.mapel);
      if (_aturan == null) {
        setState(() { _error = 'Aturan quiz belum diatur oleh guru'; _loading = false; });
        return;
      }

      final soal = await _db.getSoalForQuiz(widget.kelas, widget.mapel, _aturan!.jumlahSoal, _aturan!.acak);
      if (soal.isEmpty) {
        setState(() { _error = 'Belum ada soal untuk ${widget.mapel} Kelas ${widget.kelas}'; _loading = false; });
        return;
      }

      setState(() {
        _soalList = soal;
        _timeLeft = (_aturan!.durasiMenit * 60);
        _totalTime = _timeLeft;
        _loading = false;
      });

      _startTimer();
      _animCtrl.forward();
    } catch (e) {
      setState(() { _error = 'Terjadi kesalahan: $e'; _loading = false; });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft <= 0) {
        t.cancel();
        _finishQuiz();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      _answers[_currentIndex] = index;
    });
  }

  void _next() {
    if (_currentIndex < _soalList.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = _answers[_currentIndex];
        _answered = _answers.containsKey(_currentIndex);
      });
      _animCtrl.reset();
      _animCtrl.forward();
    } else {
      _finishQuiz();
    }
  }

  void _previous() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _selectedAnswer = _answers[_currentIndex];
        _answered = _answers.containsKey(_currentIndex);
      });
      _animCtrl.reset();
      _animCtrl.forward();
    }
  }

  Future<void> _finishQuiz() async {
    if (_quizFinished) return;
    _quizFinished = true;
    _timer?.cancel();

    int benar = 0;
    int totalPoin = 0;
    int maxPoin = 0;
    List<DetailJawaban> detail = [];

    for (int i = 0; i < _soalList.length; i++) {
      final soal = _soalList[i];
      maxPoin += soal.poin;
      final jawabanSiswa = _answers[i];
      final isBenar = jawabanSiswa == soal.jawabanBenar;
      if (isBenar) {
        benar++;
        totalPoin += soal.poin;
      }
      detail.add(DetailJawaban(
        soalId: soal.id,
        pertanyaan: soal.pertanyaan,
        jawabanSiswa: jawabanSiswa != null ? soal.pilihan[jawabanSiswa] : 'Tidak dijawab',
        jawabanBenar: soal.pilihan[soal.jawabanBenar],
        benar: isBenar,
        poin: isBenar ? soal.poin : 0,
      ));
    }

    final durasi = _totalTime - _timeLeft;
    final hasil = HasilModel(
      id: const Uuid().v4(),
      siswaId: widget.siswaId,
      siswaNama: widget.siswaNama,
      siswaKelas: widget.kelas,
      mapel: widget.mapel,
      totalSoal: _soalList.length,
      jawabanBenar: benar,
      totalPoin: totalPoin,
      maksimalPoin: maxPoin,
      durasiDetik: durasi,
      detailJawaban: detail,
      selesaiAt: DateTime.now(),
    );

    await _db.saveHasil(hasil);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HasilScreen(hasil: hasil, aturan: _aturan!)),
      );
    }
  }

  String get _timeString {
    final m = _timeLeft ~/ 60;
    final s = _timeLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Color get _timerColor {
    if (_timeLeft > _totalTime * 0.5) return Colors.green;
    if (_timeLeft > _totalTime * 0.25) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Memuat soal...')])));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Kembali')),
              ],
            ),
          ),
        ),
      );
    }

    final soal = _soalList[_currentIndex];
    final mapelColor = AppTheme.mapelColors[widget.mapel] ?? Colors.blue;
    final progress = (_currentIndex + 1) / _soalList.length;

    return WillPopScope(
      onWillPop: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Keluar Quiz?'),
            content: const Text('Jika keluar, progres quiz akan hilang. Yakin?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Lanjutkan Quiz')),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
                child: const Text('Keluar'),
              ),
            ],
          ),
        );
        return confirm == true;
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.white,
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Keluar Quiz?'),
                                content: const Text('Progres quiz akan hilang. Yakin?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Lanjutkan')),
                                  ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error), child: const Text('Keluar')),
                                ],
                              ),
                            );
                            if (confirm == true && mounted) Navigator.pop(context);
                          },
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${widget.mapel} - Kelas ${widget.kelas}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _timerColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: _timerColor.withOpacity(0.5)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.timer, color: _timerColor, size: 16),
                                        const SizedBox(width: 4),
                                        Text(_timeString, style: TextStyle(color: _timerColor, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text('${_currentIndex + 1}/${_soalList.length}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  const Spacer(),
                                  Text('${_answers.length} dijawab', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: progress,
                                backgroundColor: Colors.grey[200],
                                valueColor: AlwaysStoppedAnimation<Color>(mapelColor),
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Soal number pills
              Container(
                height: 50,
                color: Colors.white,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: _soalList.length,
                  itemBuilder: (ctx, i) {
                    final isActive = i == _currentIndex;
                    final isAnswered = _answers.containsKey(i);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentIndex = i;
                          _selectedAnswer = _answers[i];
                          _answered = isAnswered;
                        });
                      },
                      child: Container(
                        width: 32, height: 32,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: isActive ? mapelColor : (isAnswered ? mapelColor.withOpacity(0.2) : Colors.grey[100]),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isActive ? mapelColor : (isAnswered ? mapelColor : Colors.grey[300]!)),
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isActive ? Colors.white : (isAnswered ? mapelColor : Colors.grey),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Soal content
              Expanded(
                child: FadeTransition(
                  opacity: _progressAnim,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Question card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: mapelColor.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(AppTheme.mapelIcons[widget.mapel] ?? Icons.quiz, color: mapelColor, size: 20),
                                  const SizedBox(width: 8),
                                  Text('Soal ${_currentIndex + 1}', style: TextStyle(color: mapelColor, fontWeight: FontWeight.bold)),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: AppConstants.tingkatColors[soal.tingkat]!.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                                    child: Text(AppConstants.tingkatLabel[soal.tingkat] ?? '', style: TextStyle(color: AppConstants.tingkatColors[soal.tingkat], fontSize: 11)),
                                  ),
                                  const SizedBox(width: 4),
                                  Text('+${soal.poin} poin', style: const TextStyle(color: Colors.orange, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                soal.pertanyaan,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Options
                        ...soal.pilihan.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final text = entry.value;
                          final isSelected = _selectedAnswer == idx;
                          final isCorrect = idx == soal.jawabanBenar;

                          Color borderColor = Colors.grey[300]!;
                          Color bgColor = Colors.white;
                          Color textColor = Colors.black87;
                          Widget? trailingIcon;

                          if (_answered) {
                            if (isSelected && isCorrect) {
                              borderColor = Colors.green;
                              bgColor = Colors.green.withOpacity(0.08);
                              textColor = Colors.green[800]!;
                              trailingIcon = const Icon(Icons.check_circle, color: Colors.green);
                            } else if (isSelected && !isCorrect) {
                              borderColor = Colors.red;
                              bgColor = Colors.red.withOpacity(0.08);
                              textColor = Colors.red[800]!;
                              trailingIcon = const Icon(Icons.cancel, color: Colors.red);
                            } else if (!isSelected && isCorrect) {
                              borderColor = Colors.green;
                              bgColor = Colors.green.withOpacity(0.05);
                              textColor = Colors.green[800]!;
                              trailingIcon = const Icon(Icons.check_circle_outline, color: Colors.green);
                            }
                          } else if (isSelected) {
                            borderColor = mapelColor;
                            bgColor = mapelColor.withOpacity(0.08);
                            textColor = mapelColor;
                          }

                          return GestureDetector(
                            onTap: () => _selectAnswer(idx),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2))],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 30, height: 30,
                                    decoration: BoxDecoration(
                                      color: isSelected || (_answered && isCorrect) ? borderColor : Colors.grey[100],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        String.fromCharCode(65 + idx),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isSelected || (_answered && isCorrect) ? Colors.white : Colors.grey,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(text, style: TextStyle(color: textColor, fontSize: 14, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal))),
                                  if (trailingIcon != null) trailingIcon,
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),

              // Navigation buttons
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Row(
                  children: [
                    if (_currentIndex > 0)
                      Expanded(
                        flex: 1,
                        child: OutlinedButton.icon(
                          onPressed: _previous,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Sebelumnya'),
                        ),
                      ),
                    if (_currentIndex > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_currentIndex == _soalList.length - 1) {
                            if (_answers.length < _soalList.length) {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Masih ada soal kosong'),
                                  content: Text('${_soalList.length - _answers.length} soal belum dijawab. Lanjutkan submit?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                                    ElevatedButton(onPressed: () { Navigator.pop(ctx); _finishQuiz(); }, child: const Text('Submit')),
                                  ],
                                ),
                              );
                            } else {
                              _finishQuiz();
                            }
                          } else {
                            _next();
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: mapelColor),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentIndex == _soalList.length - 1 ? 'Selesai & Kirim' : 'Selanjutnya',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 6),
                            Icon(_currentIndex == _soalList.length - 1 ? Icons.check : Icons.arrow_forward),
                          ],
                        ),
                      ),
                    ),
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
