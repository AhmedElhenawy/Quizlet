import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'question_pack_store.dart';
import 'trivia_question.dart';

class SharedQuestionPackStore {
  const SharedQuestionPackStore(this._firestore);

  final FirebaseFirestore _firestore;

  static bool isShareCode(String value) =>
      RegExp(r'^[a-zA-Z0-9]{20}$').hasMatch(value);

  Future<String> publish(QuestionPack pack, {required String ownerUid}) async {
    final questions = [
      for (final question in pack.questions)
        {
          'text': question.text,
          'answers': question.answers,
          'correctIndex': question.answers.indexOf(question.correctAnswer),
        },
    ];
    if (utf8
            .encode(jsonEncode({'title': pack.title, 'questions': questions}))
            .length >
        512 * 1024) {
      throw const FormatException('This pack is too large to share.');
    }
    final doc = _firestore.collection('shared_question_packs').doc();
    // Use a transaction so the code is only shown after the server saves it.
    await _firestore.runTransaction<void>(
      (transaction) async {
        transaction.set(doc, {
          'ownerUid': ownerUid,
          'title': pack.title,
          'questions': questions,
          'createdAt': FieldValue.serverTimestamp(),
        });
      },
      timeout: const Duration(seconds: 15),
      maxAttempts: 2,
    );
    return doc.id;
  }

  Future<({String title, List<TriviaQuestion> questions})> fetch(
    String code,
  ) async {
    if (!isShareCode(code)) {
      throw const FormatException('Enter the 20-character pack code.');
    }
    final doc = await _firestore
        .collection('shared_question_packs')
        .doc(code)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    final data = doc.data();
    if (data == null) {
      throw const FormatException('No question pack was found for this code.');
    }
    final title = data['title'];
    final questions = data['questions'];
    if (title is! String || questions is! List) {
      throw const FormatException('This shared pack cannot be read.');
    }
    return (title: title, questions: questions.map(_readQuestion).toList());
  }

  TriviaQuestion _readQuestion(Object? item) {
    if (item is Map) {
      final text = item['text'];
      final options = item['answers'];
      final index = item['correctIndex'];
      if (text is String &&
          options is List &&
          index is int &&
          options.length == 4 &&
          options.every((answer) => answer is String) &&
          index >= 0 &&
          index < options.length) {
        final answers = options.cast<String>();
        return TriviaQuestion(
          text: text,
          answers: answers,
          correctAnswer: answers[index],
        );
      }
    }
    throw const FormatException('This shared pack has an invalid question.');
  }
}
