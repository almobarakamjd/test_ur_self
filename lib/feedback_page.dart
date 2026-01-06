import 'package:flutter/material.dart';

class FeedbackPage extends StatefulWidget {
  final String title;
  final String message;
  final bool isCorrect;
  final String removeText;

  const FeedbackPage({
    super.key,
    required this.title,
    required this.message,
    required this.isCorrect,
    this.removeText = 'Remove',
  });

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  bool shouldAutoClose = true;
  bool hasManuallyClosed = false;

  @override
  void initState() {
    super.initState();
    final autoCloseDuration = widget.isCorrect
        ? const Duration(seconds: 3)
        : const Duration(seconds: 5);
    Future.delayed(autoCloseDuration, () {
      if (shouldAutoClose && mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade900,
      body: GestureDetector(
        onTap: () {
          setState(() {
            shouldAutoClose = false;
          });
        },
        child: Center(
          child: AlertDialog(
            backgroundColor: Colors.blue.shade900,
            title: Text(
              widget.title,
              style: const TextStyle(color: Colors.white),
            ),
            content: Text(
              widget.message,
              style: const TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.brown.shade200,
                ),
                onPressed: () {
                  hasManuallyClosed = true;
                  Navigator.of(context).pop();
                },
                child: Text(widget.removeText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
