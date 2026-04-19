//MyQuizes - needs to show list of quizes.  Stateful
import 'package:flutter/material.dart';
import 'package:quiz_app/quiz_list_item.dart';
import 'sample_quizzes.dart';

class MyQuizzes extends StatelessWidget {
  const MyQuizzes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text ('My Quizzes'),
        actions: <Widget>[
            IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Create a new Quiz',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (BuildContext context) {
                    return Scaffold(
                      appBar: AppBar(title: const Text('New Quiz')),
                      body: const Center(
                        child: Text(
                          'Create a New Quiz!',
                          style: TextStyle(fontSize: 24),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
        actionsPadding: EdgeInsets.all(2),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            ...sampleQuizzes.map( (quiz) => QuizListItem(quiz) )
          ]
          // sample quizzes is the list of Quiz items.
          // Need be converted to quiz_list_item
        )
      ),
      // After AppBar display a list of quiz List items
    );
  }
}
