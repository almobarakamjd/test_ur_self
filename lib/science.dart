import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

class SciencePage extends StatefulWidget {
  const SciencePage({super.key});

  @override
  State<SciencePage> createState() => _SciencePageState();
}

class _SciencePageState extends State<SciencePage> {
  late Future<Map<String, dynamic>> _dataFuture;
  int currentQuestionIndex = 0;
  int totalScore = 0;
  bool isQuizFinished = false;
  List<dynamic> questions = [];
  int correctAnswers = 0;
  int correctDuration = 3;
  int wrongDuration = 5;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<Map<String, dynamic>> _loadData() async {
    // List of JSON files in lib/6ibtdaee/scincee/
    const files = [
      'cells.json',
      'ingsam.json',
      'jihaz.json',
      'quiz.json',
      'rightwrong.json',
    ];
    String subject = '';
    List<dynamic> allQuestions = [];

    for (final file in files) {
      final raw = await rootBundle.loadString('lib/6ibtdaee/scincee/$file');
      final map = json.decode(raw) as Map<String, dynamic>;
      if (subject.isEmpty) subject = map['subject'] ?? 'علوم الصف السادس';
      final questions = map['questions'] as List<dynamic>? ?? [];
      allQuestions.addAll(questions);
    }

    allQuestions.shuffle();

    // Select 30 random questions
    if (allQuestions.length > 30) {
      allQuestions = allQuestions.sublist(0, 30);
    }

    return {
      'subject': subject,
      'total_questions': allQuestions.length,
      'questions': allQuestions,
    };
  }

  void _answerQuestion(
    dynamic selectedAnswer,
    dynamic correctAnswer,
    int score,
    String reason,
    String type,
  ) {
    bool isCorrect;
    if (type == 'multiple_selection') {
      isCorrect = _areListsEqual(selectedAnswer, correctAnswer);
    } else if (type == 'comparison') {
      isCorrect =
          selectedAnswer[0] == correctAnswer[0] &&
          selectedAnswer[1] == correctAnswer[1];
    } else {
      isCorrect = selectedAnswer == correctAnswer;
    }
    if (isCorrect) {
      totalScore += score;
      correctAnswers++;
    }
    String title = isCorrect ? 'صحيح' : 'خطأ';
    String message;
    if (isCorrect) {
      message = reason;
    } else {
      if (type == 'multiple_selection') {
        message = 'الصحيح هو: ${correctAnswer.join(', ')}\nالسبب: $reason';
      } else if (type == 'comparison') {
        message =
            'الصحيح هو: ${correctAnswer[0]} و ${correctAnswer[1]}\nالسبب: $reason';
      } else {
        message = 'الصحيح هو: $correctAnswer\nالسبب: $reason';
      }
    }
    Duration autoCloseDuration = isCorrect
        ? Duration(seconds: correctDuration)
        : Duration(seconds: wrongDuration);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.1),
      builder: (context) => AlertDialog(
        backgroundColor: Colors.blue.shade900,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
    Future.delayed(autoCloseDuration, () {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
    Future.delayed(const Duration(seconds: 1), () {
      this.setState(() {
        if (currentQuestionIndex < questions.length - 1) {
          currentQuestionIndex++;
        } else {
          isQuizFinished = true;
        }
      });
    });
  }

  bool _areListsEqual(List<dynamic> a, List<dynamic> b) {
    if (a.length != b.length) return false;
    final setA = Set.from(a);
    final setB = Set.from(b);
    return setA.containsAll(setB) && setB.containsAll(setA);
  }

  void _showCommonMistakes() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('أخطاء شائعة في العلوم'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('• الاعتقاد بأن الشمس تدور حول الأرض.'),
              Text('• الاعتقاد بأن الماء يشكل 30% فقط من الخلية.'),
              Text('• الاعتقاد بأن الوراثة تشمل المهارات المكتسبة.'),
              Text('• الاعتقاد بأن الخلية البكتيرية تحتوي على نواة حقيقية.'),
              Text('• الاعتقاد بأن الانقسام المتساوي ينتج خلايا مختلفة.'),
              Text('• الاعتقاد بأن الجذور لا تمتص الماء والغذاء.'),
              Text('• الاعتقاد بأن الفطر لا يستخدم في صناعة الأدوية.'),
              Text('• الاعتقاد بأن جميع الكائنات الحية تتكون من خلايا متعددة.'),
              Text('• الاعتقاد بأن التنفس الخلوي لا ينتج طاقة.'),
              Text('• الاعتقاد بأن السيقان الخشبية ليست جزءاً من النبات.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('العلوم'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: _showCommonMistakes,
            tooltip: 'أخطاء شائعة',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _dataFuture,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snap.data ?? {};
          final subject = data['subject'] ?? 'مادة';
          final List<dynamic> questionList = data['questions'] ?? [];
          questions = questionList;
          if (isQuizFinished) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'انتهى الاختبار!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'النتيجة الإجمالية: $totalScore نقطة',
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        currentQuestionIndex = 0;
                        totalScore = 0;
                        correctAnswers = 0;
                        isQuizFinished = false;
                        _dataFuture = _loadData(); // Reload and shuffle
                      });
                    },
                    child: const Text('إعادة الاختبار'),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('العودة للرئيسية'),
                  ),
                ],
              ),
            );
          }
          if (questionList.isEmpty) {
            return const Center(child: Text('لا توجد أسئلة'));
          }
          final currentQ = questionList[currentQuestionIndex];
          final questionText = currentQ['question'] ?? '';
          final type = _getQuestionType(currentQ);
          return Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'النتيجة: $correctAnswers / ${questionList.length}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'السؤال ${currentQuestionIndex + 1} من ${questionList.length}',
                      ),
                      const SizedBox(height: 12),
                      Text(questionText, style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20.0),
                        child: _buildQuestionWidget(currentQ, type),
                      ),
                      const SizedBox(
                        height: 200,
                      ), // Wider space before settings
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('إعدادات إغلاق البالون:'),
                      Row(
                        children: [
                          const Text('صحيح: '),
                          Expanded(
                            child: Slider(
                              value: correctDuration.toDouble(),
                              min: 1,
                              max: 10,
                              divisions: 9,
                              label: '$correctDuration ث',
                              onChanged: (value) {
                                setState(() {
                                  correctDuration = value.toInt();
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Text('خطأ: '),
                          Expanded(
                            child: Slider(
                              value: wrongDuration.toDouble(),
                              min: 1,
                              max: 10,
                              divisions: 9,
                              label: '$wrongDuration ث',
                              onChanged: (value) {
                                setState(() {
                                  wrongDuration = value.toInt();
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getQuestionType(dynamic question) {
    if (question.containsKey('correct_answer_1')) {
      return 'comparison';
    } else if (question['correct_answer'] is List) {
      return 'multiple_selection';
    } else if (question['options'] != null &&
        question['options'].length == 2 &&
        question['options'].contains('صواب') &&
        question['options'].contains('خطأ')) {
      return 'true_false';
    } else if (question['correct_answer'] is String &&
        question['options'] != null) {
      return 'fill_blank';
    } else {
      return 'multiple_choice';
    }
  }

  Widget _buildQuestionWidget(dynamic question, String type) {
    switch (type) {
      case 'fill_blank':
        return _buildFillBlank(question);
      case 'multiple_selection':
        return _buildMultipleSelection(question);
      case 'comparison':
        return _buildComparison(question);
      case 'true_false':
        return _buildTrueFalse(question);
      case 'multiple_choice':
      default:
        return _buildMultipleChoice(question);
    }
  }

  Widget _buildFillBlank(dynamic question) {
    final options = question['options'] as List<dynamic>? ?? [];
    final correctAnswer = question['correct_answer'] ?? '';
    final score = question['points'] as int? ?? 1;
    final reason = question['reason'] ?? '';
    return Column(
      children: options
          .map(
            (option) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: ElevatedButton(
                onPressed: () => _answerQuestion(
                  option,
                  correctAnswer,
                  score,
                  reason,
                  'fill_blank',
                ),
                child: Text(option),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildMultipleSelection(dynamic question) {
    final options = question['options'] as List<dynamic>? ?? [];
    final correctAnswer = question['correct_answer'] as List<dynamic>? ?? [];
    final score = question['points'] as int? ?? 1;
    final reason = question['reason'] ?? '';
    List<String> selected = [];
    return StatefulBuilder(
      builder: (context, setState) => Column(
        children: [
          ...options.map(
            (option) => CheckboxListTile(
              title: Text(option),
              value: selected.contains(option),
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    selected.add(option);
                  } else {
                    selected.remove(option);
                  }
                });
              },
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              _answerQuestion(
                selected,
                correctAnswer,
                score,
                reason,
                'multiple_selection',
              );
            },
            child: const Text('تحقق'),
          ),
        ],
      ),
    );
  }

  Widget _buildComparison(dynamic question) {
    final options1 = question['options_1'] as List<dynamic>? ?? [];
    final options2 = question['options_2'] as List<dynamic>? ?? [];
    final correctAnswer = [
      question['correct_answer_1'] ?? '',
      question['correct_answer_2'] ?? '',
    ];
    final score = question['points'] as int? ?? 1;
    final reason = question['reason'] ?? '';
    final comparisonPoint = question['comparison_point'] ?? 'وجه المقارنة';
    String? selected1;
    String? selected2;
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          children: [
            Text(
              'وجه المقارنة: $comparisonPoint',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: question['label_1'] ?? 'الفراغ الأول',
              ),
              value: selected1,
              items: options1
                  .map(
                    (option) => DropdownMenuItem<String>(
                      value: option,
                      child: Text(option),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => selected1 = value),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: question['label_2'] ?? 'الفراغ الثاني',
              ),
              value: selected2,
              items: options2
                  .map(
                    (option) => DropdownMenuItem<String>(
                      value: option,
                      child: Text(option),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => selected2 = value),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                if (selected1 != null && selected2 != null) {
                  _answerQuestion(
                    [selected1, selected2],
                    correctAnswer,
                    score,
                    reason,
                    'comparison',
                  );
                }
              },
              child: const Text('تحقق'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTrueFalse(dynamic question) {
    final options = question['options'] as List<dynamic>? ?? ['صواب', 'خطأ'];
    final correctAnswer = question['correct_answer'] ?? '';
    final score = question['points'] as int? ?? 1;
    final reason = question['reason'] ?? '';
    return Column(
      children: options
          .map(
            (option) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: ElevatedButton(
                onPressed: () => _answerQuestion(
                  option,
                  correctAnswer,
                  score,
                  reason,
                  'true_false',
                ),
                child: Text(option),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildMultipleChoice(dynamic question) {
    final options = question['options'] as List<dynamic>? ?? [];
    final correctAnswer = question['correct_answer'] ?? '';
    final score = question['points'] as int? ?? 1;
    final reason = question['reason'] ?? '';
    return Column(
      children: options
          .map(
            (option) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: ElevatedButton(
                onPressed: () => _answerQuestion(
                  option,
                  correctAnswer,
                  score,
                  reason,
                  'multiple_choice',
                ),
                child: Text(option),
              ),
            ),
          )
          .toList(),
    );
  }
}
