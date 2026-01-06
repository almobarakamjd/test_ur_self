import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

class Science3IntermediatePage extends StatefulWidget {
  const Science3IntermediatePage({super.key});

  @override
  State<Science3IntermediatePage> createState() =>
      _Science3IntermediatePageState();
}

class _Science3IntermediatePageState extends State<Science3IntermediatePage> {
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
    // List of JSON files in lib/3mtwst/scince/book/
    const files = ['1.json', '2.json', '3.json'];
    String subject = '';
    List<dynamic> allQuestions = [];

    for (final file in files) {
      final raw = await rootBundle.loadString('lib/3mtwst/scince/book/$file');
      final map = json.decode(raw) as Map<String, dynamic>;
      if (subject.isEmpty)
        subject = map['unit_title'] ?? 'علوم الصف الثالث متوسط';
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
      if (mounted) {
        Navigator.of(context).pop();
        if (currentQuestionIndex < questions.length - 1) {
          setState(() {
            currentQuestionIndex++;
          });
        } else {
          setState(() {
            isQuizFinished = true;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('علوم الصف الثالث متوسط')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No data'));
          }

          final data = snapshot.data!;
          questions = data['questions'];

          if (isQuizFinished) {
            return _buildResultScreen(data['subject']);
          }

          final question = questions[currentQuestionIndex];
          final options = question['options'] as List<dynamic>;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Question ${currentQuestionIndex + 1} of ${questions.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  question['question'],
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 20),
                ...options.map(
                  (option) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: ElevatedButton(
                      onPressed: () => _answerQuestion(
                        option,
                        question['correct_answer'],
                        question['points'],
                        question['reason'],
                      ),
                      child: Text(option),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultScreen(String subject) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Quiz Finished!',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Text('Subject: $subject', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 10),
          Text(
            'Total Score: $totalScore',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 10),
          Text(
            'Correct Answers: $correctAnswers / ${questions.length}',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() {
                currentQuestionIndex = 0;
                totalScore = 0;
                isQuizFinished = false;
                correctAnswers = 0;
                questions.shuffle();
              });
            },
            child: const Text('Restart Quiz'),
          ),
        ],
      ),
    );
  }
}
