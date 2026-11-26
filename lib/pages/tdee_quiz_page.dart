//lib/pages/tdee_quiz_page.dart
import 'package:flutter/material.dart';

class TdeeQuizPage extends StatefulWidget {
  final double bmr;
  final String currentActivityLevel;

  const TdeeQuizPage({
    super.key,
    required this.bmr,
    required this.currentActivityLevel,
  });

  @override
  State<TdeeQuizPage> createState() => _TdeeQuizPageState();
}

class _TdeeQuizPageState extends State<TdeeQuizPage> {
  final Map<int, int> _answers = {};

  static const List _questions = [
    {
      'question': '1. Bagaimana aktivitas utama atau pekerjaanmu sehari-hari?',
      'options': [
        {'label': 'Banyak duduk (kerja depan laptop / belajar)', 'score': 1},
        {'label': 'Campuran duduk & berjalan ringan', 'score': 2},
        {'label': 'Banyak berdiri atau berjalan sepanjang hari', 'score': 3},
        {'label': 'Pekerjaan fisik berat setiap hari', 'score': 4},
      ],
    },
    {
      'question': '2. Berapa kali kamu berolahraga / latihan fisik dalam seminggu?',
      'options': [
        {'label': 'Jarang atau 1–2 kali seminggu', 'score': 1},
        {'label': '3–4 kali seminggu secara rutin', 'score': 2},
        {'label': '5–6 kali seminggu', 'score': 3},
        {'label': 'Setiap hari (bahkan 2 sesi dalam sehari)', 'score': 4},
      ],
    },
    {
      'question': '3. Bagaimana intensitas dan durasi setiap sesi latihanmu?',
      'options': [
        {'label': 'Santai, sekitar 20–30 menit', 'score': 1},
        {'label': 'Sedang (berkeringat), 45–60 menit', 'score': 2},
        {'label': 'Berat (angkat beban / kardio intens), 60–90 menit', 'score': 3},
        {'label': 'Sangat berat / latihan atletik > 90 menit', 'score': 4},
      ],
    },
    {
      'question': '4. Seberapa aktif mobilitasmu di luar jam olahraga?',
      'options': [
        {'label': 'Lebih sering naik kendaraan & istirahat di rumah', 'score': 1},
        {'label': 'Sesekali jalan kaki atau melakukan pekerjaan rumah', 'score': 2},
        {'label': 'Sering jalan kaki cepat / naik tangga / aktif bergerak', 'score': 3},
        {'label': 'Hampir selalu bergerak aktif dari pagi hingga malam', 'score': 4},
      ],
    },
  ];

  bool get _isComplete => _answers.length == _questions.length;

  String get _calculatedActivityLevel {
    final totalScore = _answers.values.fold<int>(0, (sum, val) => sum + val);
    // Rentang skor total: 4 - 16
    if (totalScore <= 6) return 'Ringan';
    if (totalScore <= 10) return 'Sedang';
    if (totalScore <= 13) return 'Sangat Aktif';
    return 'Aktif Ekstrim';
  }

  double _multiplierFor(String level) {
    switch (level) {
      case 'Ringan':
        return 1.375;
      case 'Sedang':
        return 1.55;
      case 'Sangat Aktif':
        return 1.725;
      case 'Aktif Ekstrim':
        return 1.9;
      default:
        return 1.55;
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final resultLevel = _isComplete ? _calculatedActivityLevel : widget.currentActivityLevel;
    final estimatedTdee = widget.bmr * _multiplierFor(resultLevel);

    return Scaffold(
      appBar: AppBar(title: const Text('Tes Tingkat Aktivitas (TDEE)')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              'Jawab 4 pertanyaan berikut untuk menentukan tingkat aktivitas harian dan menghitung kebutuhan TDEE aktualmu.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 16),
            ...List.generate(_questions.length, (qIndex) {
              final q = _questions[qIndex];
              final options = q['options'] as List;

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        q['question'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      ...options.map((opt) {
                        final score = opt['score'] as int;
                        final selected = _answers[qIndex] == score;
                        return InkWell(
                          onTap: () => setState(() => _answers[qIndex] = score),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: selected ? primary.withValues(alpha: 0.12) : null,
                              border: Border.all(
                                color: selected ? primary : Colors.grey.shade300,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selected ? Icons.check_circle : Icons.circle_outlined,
                                  size: 18,
                                  color: selected ? primary : Colors.grey,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    opt['label'] as String,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            }),
            if (_isComplete) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: primary),
                ),
                child: Column(
                  children: [
                    const Text('Hasil Analisis Aktivitas:', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      'Aktivitas $resultLevel',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Estimasi TDEE: ${estimatedTdee.toStringAsFixed(0)} kcal / hari',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            FilledButton.icon(
              onPressed: !_isComplete
                  ? null
                  : () => Navigator.pop(context, _calculatedActivityLevel),
              icon: const Icon(Icons.check),
              label: Text(
                _isComplete
                    ? 'Terapkan Hasil ($resultLevel)'
                    : 'Jawab Semua Pertanyaan (${_answers.length}/${_questions.length})',
              ),
            ),
          ],
        ),
      ),
    );
  }
}