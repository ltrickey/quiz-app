//MyQuizes - needs to show list of quizes.  Stateful
import 'package:flutter/material.dart';

class MyQuizzes extends StatelessWidget {
  const MyQuizzes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text ('My Quizzes'),
        actions: <Widget>[
            IconButton(
            icon: const Icon(Icons.new_label),
            tooltip: 'Go to the next page',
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
      ),
    );
  }
}
