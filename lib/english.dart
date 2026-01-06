import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

class EnglishPage extends StatefulWidget {
  const EnglishPage({super.key});

  @override
  State<EnglishPage> createState() => _EnglishPageState();
}

class _EnglishPageState extends State<EnglishPage> {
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
    // List of JSON files in lib/3mtwst/english/
    const files = [
      'quistions.json',
      'quistions_backup.json',
      'quistions_with_explanations.json',
    ];
    String subject = '';
    int totalQuestions = 0;
    List<dynamic> allQuestions = [];

    for (final file in files) {
      final raw = await rootBundle.loadString('lib/3mtwst/english/$file');
      final decoded = json.decode(raw);
      List<dynamic> questions;
      if (decoded is List) {
        questions = decoded as List<dynamic>;
        if (subject.isEmpty) subject = 'English';
        totalQuestions += questions.length;
      } else {
        final map = decoded as Map<String, dynamic>;
        if (subject.isEmpty) subject = map['subject'] ?? 'English';
        totalQuestions += (map['total_questions'] as int?) ?? 0;
        questions = map['questions'] as List<dynamic>? ?? [];
      }
      allQuestions.addAll(questions);
    }

    allQuestions.shuffle();

    if (allQuestions.length > 50) {
      allQuestions = allQuestions.sublist(0, 50);
    }

    return {
      'subject': subject,
      'total_questions': allQuestions.length,
      'questions': allQuestions,
    };
  }

  void _answerQuestion(
    String selectedAnswer,
    String correctAnswer,
    int score,
    String reason,
  ) {
    bool isCorrect = selectedAnswer == correctAnswer;
    if (isCorrect) {
      totalScore += score;
      correctAnswers++;
    }
    String title = isCorrect ? 'Correct' : 'Wrong';
    String message;
    if (isCorrect) {
      message = reason;
    } else {
      message = 'Correct is: $correctAnswer\nReason: $reason';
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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: const Text('English')),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _dataFuture,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snap.data ?? {};
            final subject = data['subject'] ?? 'English';
            final List<dynamic> questionList = data['questions'] ?? [];
            questions = questionList;
            if (isQuizFinished) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Quiz Finished!',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Total Score: $totalScore points',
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
                        });
                      },
                      child: const Text('Retake Quiz'),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Back to Home'),
                    ),
                  ],
                ),
              );
            }
            if (questionList.isEmpty) {
              return const Center(child: Text('No questions available'));
            }
            final currentQ = questionList[currentQuestionIndex];
            final questionText = currentQ['question'] ?? '';
            final options = currentQ['options'] as List<dynamic>? ?? [];
            final correctAnswer = currentQ['answer'] ?? '';
            final score = currentQ['points'] as int? ?? 0;
            final reason = currentQ['reason'] ?? '';
            return Padding(
              padding: const EdgeInsets.all(16.0),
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
                    'Score: $correctAnswers / ${questionList.length}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Question ${currentQuestionIndex + 1} of ${questionList.length}',
                  ),
                  const SizedBox(height: 12),
                  Text(questionText, style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 12),
                  ...options.map(
                    (option) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: ElevatedButton(
                        onPressed: () => _answerQuestion(
                          option,
                          correctAnswer,
                          score,
                          reason,
                        ),
                        child: Text(option),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Balloon close settings:'),
                  Row(
                    children: [
                      const Text('Correct: '),
                      Expanded(
                        child: Slider(
                          value: correctDuration.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: '$correctDuration s',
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
                      const Text('Wrong: '),
                      Expanded(
                        child: Slider(
                          value: wrongDuration.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: '$wrongDuration s',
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
            );
          },
        ),
      ),
    );
  }
}
