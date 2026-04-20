import 'package:flutter/material.dart';
import 'package:quiz_app/question.dart';

class BuildQuestionDialog extends StatefulWidget {
  final void Function(Question question) onSave;
  const BuildQuestionDialog({required this.onSave, super.key});

  @override
  State<BuildQuestionDialog> createState() => _BuildQuestionDialogState();
}

class _BuildQuestionDialogState extends State<BuildQuestionDialog> {
  final _promptController = TextEditingController();
  final _rightAnswerController = TextEditingController();
  final _wrongAnswerControllers = List.generate(3, (_) => TextEditingController());

  @override
  void dispose() {
    _promptController.dispose();
    _rightAnswerController.dispose();
    for (final c in _wrongAnswerControllers) c.dispose();
    super.dispose();
  }

  bool get _canSave =>
      _promptController.text.isNotEmpty &&
          _rightAnswerController.text.isNotEmpty &&
          _wrongAnswerControllers.every((c) => c.text.isNotEmpty);

  void _save() {
    if (!_canSave) return;
    final wrongAnswers = {
      for (int i = 0; i < _wrongAnswerControllers.length; i++)
        i: _wrongAnswerControllers[i].text
    };
    widget.onSave(Question(
      _promptController.text,
      wrongAnswers,
      _rightAnswerController.text,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Question'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _promptController,
              decoration: const InputDecoration(labelText: 'Question Prompt'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rightAnswerController,
              decoration: const InputDecoration(
                labelText: 'Correct Answer',
                prefixIcon: Icon(Icons.check_circle, color: Colors.green),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const Divider(height: 24),
            ...List.generate(3, (index) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: TextField(
                controller: _wrongAnswerControllers[index],
                decoration: InputDecoration(
                  labelText: 'Wrong Answer ${index + 1}',
                  prefixIcon: const Icon(Icons.cancel, color: Colors.red),
                ),
                onChanged: (_) => setState(() {}),
              ),
            )),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _canSave ? _save : null,
          child: const Text('Add'),
        ),
      ],
    );
  }
}