import 'package:flutter/material.dart';
import 'package:quiz_app/question_list_item.dart';
import 'package:quiz_app/data/quiz.dart';
import 'package:quiz_app/take_quiz_view.dart';


class QuizView extends StatelessWidget {
  final Quiz quiz;

  const QuizView(this.quiz, {super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(quiz.title),
          actions: [
            IconButton(
              icon: Icon(Icons.edit),
              tooltip: 'Edit Quiz - Not yet implemented',
              onPressed: () {
                //TODO: implement Navigator.push to EDIT this quiz using quiz builder
              },
            )
          ],
          actionsPadding: EdgeInsets.all(2),
        ),
        body: SafeArea(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: quiz.questions.length,
              itemBuilder: (context, index) => QuestionListItem(quiz.questions[index]),
            ),
        ),
        //TODO: Need to update to use router and integrate with FLOOR here.
        floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TakeQuizView(quiz: quiz)),
            ),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Take Quiz'),
        ),
    );
  }

}
