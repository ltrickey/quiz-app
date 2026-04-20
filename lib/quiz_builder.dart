
import 'package:flutter/cupertino.dart';
import 'package:quiz_app/question.dart';

class QuizBuilder extends StatefulWidget {
  const QuizBuilder({super.key});



  @override
  State<QuizBuilder> createState() => _QuizBuilderState();
}

class _QuizBuilderState extends State<QuizBuilder> {
  String title = "";
  String description = "";
  final _questions = <int, Question>{};
  int currentElement = 1;

  int get numQuestions => currentElement;

  void addQuestion(Question question) {
    /// restrict to only 4 possible answers
    if (currentElement <= 4) {
      setState(() { // triggers QuizBuilder to refresh/re-render
        _questions.addAll({currentElement : question});
        currentElement += 1;
      });
    } //TODO: What is behavior we want over 4 elements?
  }

  @override
  Widget build(BuildContext context) {
    /// TODO: return list of question list items
    return const Placeholder();
  }
}

// class QuizBuilder extends ChangeNotifier {
//   /// Starting out with this sort of like the ShoppingCart class
//   final _questions = <Question>[];
//
//   int get numQuestions => _questions.length;
//  
//   // listeners might be 
// }