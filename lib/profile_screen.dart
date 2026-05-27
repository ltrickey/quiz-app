import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/data/auth_notifier.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/quiz_stats.dart';
import 'package:quiz_app/widgets/star_rating.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameCtrl;
  bool _saving = false;
  late Future<List<QuizStats>> _statsFuture;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthNotifier>();
    _nameCtrl = TextEditingController(text: auth.displayName ?? '');
    _statsFuture = context.read<DataConnectQuizRepository>().getMyPublishedQuizzes();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final auth = context.read<AuthNotifier>();
    final cloudRepo = context.read<DataConnectQuizRepository>();
    setState(() => _saving = true);
    try {
      await auth.updateDisplayName(name);
      // Update createdByUsername on all cloud quizzes owned by this user so
      // existing quiz tiles reflect the new name immediately.
      await cloudRepo.updateMyQuizUsernames(name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Username updated')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Username',
              helperText: 'Shown on quizzes you create',
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
          const SizedBox(height: 32),
          Text('My Published Quizzes',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          FutureBuilder<List<QuizStats>>(
            future: _statsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }
              final stats = snapshot.data!;
              if (stats.isEmpty) {
                return const Text("You haven't published any quizzes yet.");
              }
              return Column(
                children: [
                  for (final s in stats) ...[
                    const Divider(),
                    _QuizStatsTile(s),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuizStatsTile extends StatelessWidget {
  final QuizStats stats;
  const _QuizStatsTile(this.stats);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(stats.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Published ${_formatDate(stats.createdAt)}  ·  ${stats.attemptCount} attempt${stats.attemptCount == 1 ? '' : 's'}',
            style: theme.textTheme.bodySmall,
          ),
          if (stats.avgScore != null) ...[
            const SizedBox(height: 4),
            Text(
              'Avg score: ${(stats.avgScore! * 100).round()}%',
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (stats.avgRating != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Text('Avg rating: ', style: theme.textTheme.bodySmall),
                StarRating(display: stats.avgRating, size: 18),
                Text(
                  ' (${stats.avgRating!.toStringAsFixed(1)})',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
