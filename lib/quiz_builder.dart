import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/data/auth_notifier.dart';
import 'package:quiz_app/data/question.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/question_builder.dart';
import 'package:quiz_app/widgets/quiz_scaffold.dart';

class QuizBuilder extends StatefulWidget {
  const QuizBuilder({super.key});

  @override
  State<QuizBuilder> createState() => _QuizBuilderState();
}

class _QuizBuilderState extends State<QuizBuilder> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _timerController = TextEditingController();
  final _questions = <Question>[];
  bool _saveToCloud = false;

  @override
  void dispose() {
    // always dispose controllers to avoid memory leaks
    _titleController.dispose();
    _descriptionController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  void _addQuestion(Question question) {
    setState(() => _questions.add(question));
  }

  void _removeQuestion(int index) {
    setState(() => _questions.removeAt(index));
  }

  Quiz _buildQuiz() {
    return Quiz(
      _titleController.text,
      _descriptionController.text,
      List.unmodifiable(_questions),
      int.tryParse(_timerController.text),
    );
  }

  bool get _canSave {
    final timerVal = int.tryParse(_timerController.text);
    final timerOk =
        _timerController.text.isEmpty || (timerVal != null && timerVal <= 300);
    return timerOk && _titleController.text.isNotEmpty && _questions.isNotEmpty;
  }

  void _openAddQuestionDialog() {
    showDialog(
      context: context,
      builder: (_) => QuestionBuilder(onSave: _addQuestion),
    );
  }

  void _saveQuiz() {
    if (!_canSave) return;
    context.pop((_buildQuiz(), _saveToCloud));
  }

  @override
  Widget build(BuildContext context) {
    final isSignedIn = context.watch<AuthNotifier>().isSignedIn;
    return QuizScaffold(
      title: const Text('New Quiz'),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Quiz Title',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _timerController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Optional Time Limit (in seconds)',
                      border: const OutlineInputBorder(),
                      errorText: () {
                        final val = int.tryParse(_timerController.text);
                        if (_timerController.text.isEmpty) return null;
                        if (val == null || val > 300) return 'Max 300 seconds';
                        return null;
                      }(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Questions (${_questions.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton.icon(
                        onPressed: _openAddQuestionDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Question'),
                      ),
                    ],
                  ),
                  const Divider(),
                ]),
              ),
            ),
            if (_questions.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('No questions yet. Add one above.'),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ListTile(
                    title: Text(_questions[index].prompt),
                    subtitle: Text(
                      '${_questions[index].wrongAnswers.length + 1} answers',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _removeQuestion(index),
                    ),
                  ),
                  childCount: _questions.length,
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (isSignedIn) ...[
                    SwitchListTile(
                      title: Text(_saveToCloud ? 'Save to Cloud' : 'Save Locally'),
                      secondary: Icon(_saveToCloud ? Icons.cloud : Icons.storage),
                      value: _saveToCloud,
                      onChanged: (v) => setState(() => _saveToCloud = v),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _canSave ? _saveQuiz : null,
                    child: const Text('Save Quiz'),
                  ),
                  const SizedBox(height: 8),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
