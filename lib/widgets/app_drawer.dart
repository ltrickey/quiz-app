import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/data/auth_notifier.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/data/data_connect_quiz_repository.dart';
import 'package:quiz_app/data/quiz_repository.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Quiz App',
                  style: Theme.of(context).textTheme.headlineSmall),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.quiz),
              title: const Text('My Quizzes'),
              onTap: () {
                Navigator.pop(context);
                context.go('/');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('New Quiz'),
              onTap: () async {
                final localRepo = context.read<QuizRepository>();
                final cloudRepo = context.read<DataConnectQuizRepository>();
                Navigator.pop(context);
                await Future<void>.delayed(Duration.zero);
                if (!context.mounted) return;
                final result = await context.push<(Quiz, bool)>('/quiz-builder');
                if (result != null && context.mounted) {
                  final (quiz, saveToCloud) = result;
                  try {
                    await (saveToCloud ? cloudRepo.save(quiz) : localRepo.save(quiz));
                    if (context.mounted) context.go('/');
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to save quiz: $e')),
                      );
                    }
                  }
                }
              },
            ),
            const Divider(),
            if (auth.isSignedIn) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  auth.displayName?.isNotEmpty == true
                      ? auth.displayName!
                      : auth.user!.email ?? '',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Profile'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/profile');
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sign Out'),
                onTap: () {
                  auth.signOut();
                  Navigator.pop(context);
                },
              ),
            ] else ...[
              ListTile(
                leading: const Icon(Icons.login),
                title: const Text('Sign In'),
                onTap: () {
                  Navigator.pop(context);
                  _showAuthDialog(context, isSignUp: false);
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_add),
                title: const Text('Sign Up'),
                onTap: () {
                  Navigator.pop(context);
                  _showAuthDialog(context, isSignUp: true);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showAuthDialog(BuildContext context, {required bool isSignUp}) {
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final auth = context.read<AuthNotifier>();

    showDialog(
      context: context,
      builder: (ctx) {
        String? errorMsg;
        bool loading = false;
        return StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            title: Text(isSignUp ? 'Sign Up' : 'Sign In'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),
                TextField(
                  controller: passwordCtrl,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(errorMsg!,
                      style:
                          const TextStyle(color: Colors.red, fontSize: 12)),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: loading ? null : () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: loading
                    ? null
                    : () async {
                        setState(() {
                          loading = true;
                          errorMsg = null;
                        });
                        try {
                          if (isSignUp) {
                            await auth.signUp(
                                emailCtrl.text.trim(), passwordCtrl.text);
                          } else {
                            await auth.signIn(
                                emailCtrl.text.trim(), passwordCtrl.text);
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        } on FirebaseAuthException catch (e) {
                          if (ctx.mounted) {
                            setState(() {
                              errorMsg = e.message ?? 'Authentication error';
                              loading = false;
                            });
                          }
                        } catch (e) {
                          if (ctx.mounted) {
                            setState(() {
                              errorMsg = e.toString();
                              loading = false;
                            });
                          }
                        }
                      },
                child: loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isSignUp ? 'Sign Up' : 'Sign In'),
              ),
            ],
          ),
        );
      },
    );
  }
}
