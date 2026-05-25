import 'package:flutter/material.dart';
import 'package:quiz_app/widgets/app_drawer.dart';
import 'package:quiz_app/widgets/menu_button.dart';

class QuizScaffold extends StatelessWidget {
  const QuizScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButton,
    this.showBackButton = true,
  });

  final Widget title;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        leading: showBackButton ? const BackButton() : null,
        title: title,
        actions: [...actions, const MenuButton()],
      ),
      floatingActionButton: floatingActionButton,
      body: body,
    );
  }
}
