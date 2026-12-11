import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:language_trainer/main.dart';
import 'package:language_trainer/models/flashcard_item.dart';
import 'package:language_trainer/models/language_item.dart';
import 'package:language_trainer/models/question.dart';
import 'package:language_trainer/models/verb.dart';
import 'package:language_trainer/services/question_loader_service.dart';
import 'package:language_trainer/services/verb_service.dart';
import 'package:language_trainer/ui/exercise/exercise_list_screen.dart';
import 'package:language_trainer/ui/quiz/category_selection_screen.dart';
import 'package:language_trainer/ui/quiz/grammar_quiz_screen.dart';
import 'package:language_trainer/ui/quiz/quiz_screen.dart';
import 'package:language_trainer/ui/quiz/quiz_view_model.dart';
import 'helpers/carplay_test_helpers.dart';

class _EmptyVerbService extends Fake implements VerbService {
  @override
  Future<List<Verb>> loadVerbs() async => [];
}

class _PinnedSeenStorageService extends FakeStorageService {
  final Set<String> pinnedSeenIds;
  _PinnedSeenStorageService(this.pinnedSeenIds);

  @override
  Set<String> getSeenQuestionIds() => pinnedSeenIds;

  @override
  Future<void> clearSeenQuestions() async {}
}

void main() {
  group('New Words & Exercises Validation — Invariant Checks', () {
    void validateExerciseFile(String relativePath) {
      final file = File(relativePath);
      expect(
        file.existsSync(),
        isTrue,
        reason: 'File $relativePath must exist',
      );

      final content = file.readAsStringSync();
      final List<dynamic> jsonList = jsonDecode(content);
      expect(jsonList, isNotEmpty, reason: '$relativePath must not be empty');

      final seenIds = <String>{};
      for (final item in jsonList) {
        final id = item['id'] as String?;
        expect(id, isNotNull);
        expect(id, isNotEmpty);
        expect(
          seenIds.add(id!),
          isTrue,
          reason: 'Duplicate ID "$id" found in $relativePath',
        );

        final questionText = item['questionText'] as String?;
        expect(questionText, isNotNull);
        expect(questionText, isNotEmpty);

        final options = List<String>.from(item['options'] ?? []);
        expect(
          options.length,
          greaterThanOrEqualTo(2),
          reason: 'Question $id in $relativePath must have at least 2 options',
        );

        final correctAnswer = item['correctAnswer'];
        expect(
          options.contains(correctAnswer),
          isTrue,
          reason:
              'Question $id in $relativePath: correctAnswer "$correctAnswer" must be present in options',
        );

        if (item['sourceItem'] is Map) {
          final source = item['sourceItem'] as Map;
          expect(source['portuguese'], isNotEmpty);
          expect(source['english'], isNotEmpty);
        }
      }
    }

    test('unit_conjunctions.json adheres to exercise invariants', () {
      validateExerciseFile('assets/data/exercises/unit_conjunctions.json');
    });

    test(
      'unit_sentence_transformations.json adheres to exercise invariants',
      () {
        validateExerciseFile(
          'assets/data/exercises/unit_sentence_transformations.json',
        );
      },
    );

    test(
      'unit_comparatives_and_duration.json adheres to exercise invariants',
      () {
        validateExerciseFile(
          'assets/data/exercises/unit_comparatives_and_duration.json',
        );
      },
    );

    test('unit_rooms_in_the_house.json adheres to exercise invariants', () {
      validateExerciseFile(
        'assets/data/exercises/unit_rooms_in_the_house.json',
      );
    });

    test('unit_household_items.json adheres to exercise invariants', () {
      validateExerciseFile('assets/data/exercises/unit_household_items.json');
    });

    test('unit_body_parts_and_health.json adheres to exercise invariants', () {
      validateExerciseFile(
        'assets/data/exercises/unit_body_parts_and_health.json',
      );
    });

    test('unit_everyday_items.json adheres to exercise invariants', () {
      validateExerciseFile('assets/data/exercises/unit_everyday_items.json');
    });

    test('unit_question_formation.json adheres to exercise invariants', () {
      validateExerciseFile(
        'assets/data/exercises/unit_question_formation.json',
      );
    });

    test('unit_prepositions_para_por.json adheres to exercise invariants', () {
      validateExerciseFile(
        'assets/data/exercises/unit_prepositions_para_por.json',
      );
    });

    test(
      'unit_imperative_formal_informal.json adheres to exercise invariants',
      () {
        validateExerciseFile(
          'assets/data/exercises/unit_imperative_formal_informal.json',
        );
      },
    );

    test('unit_synonyms_antonyms.json adheres to exercise invariants', () {
      validateExerciseFile('assets/data/exercises/unit_synonyms_antonyms.json');
    });

    test(
      'unit_past_tense_and_holidays.json adheres to exercise invariants',
      () {
        validateExerciseFile(
          'assets/data/exercises/unit_past_tense_and_holidays.json',
        );
      },
    );

    test(
      'unit_wishes_indefinites_connectors.json adheres to exercise invariants',
      () {
        validateExerciseFile(
          'assets/data/exercises/unit_wishes_indefinites_connectors.json',
        );
      },
    );

    test(
      'unit_traditions_and_neighborhoods.json adheres to exercise invariants',
      () {
        validateExerciseFile(
          'assets/data/exercises/unit_traditions_and_neighborhoods.json',
        );
      },
    );

    test(
      'unit_verbs_prepositions_expressions.json adheres to exercise invariants and spoiler-free hints',
      () {
        const unitPath =
            'assets/data/exercises/unit_verbs_prepositions_expressions.json';
        validateExerciseFile(unitPath);
        final List<dynamic> items = jsonDecode(
          File(unitPath).readAsStringSync(),
        );
        expect(items, hasLength(22));
        final seenPortuguese = <String>{};
        for (final q in items) {
          final id = q['id'] as String;
          final source = q['sourceItem'] as Map<String, dynamic>;
          final pt = (source['portuguese'] as String).trim();
          final en = (source['english'] as String).trim();
          expect(
            seenPortuguese.add(pt),
            isTrue,
            reason: '$id reuses target sentence "$pt"',
          );
          expect(
            en.contains('('),
            isFalse,
            reason:
                '$id sourceItem.english "$en" must not contain grammar parentheticals',
          );
          expect(
            en.contains('->'),
            isFalse,
            reason: '$id sourceItem.english "$en" must not contain rule arrows',
          );
          for (final opt in List<String>.from(q['options'])) {
            expect(
              opt.length,
              lessThanOrEqualTo(50),
              reason: '$id option "$opt" must stay compact',
            );
          }
        }
      },
    );

    test(
      'unit_indefinites_classroom_time.json adheres to exercise invariants and spoiler-free hints',
      () {
        const unitPath =
            'assets/data/exercises/unit_indefinites_classroom_time.json';
        validateExerciseFile(unitPath);
        final List<dynamic> items = jsonDecode(
          File(unitPath).readAsStringSync(),
        );
        expect(items, hasLength(32));
        final seenPortuguese = <String>{};
        for (final q in items) {
          final id = q['id'] as String;
          final source = q['sourceItem'] as Map<String, dynamic>;
          final pt = (source['portuguese'] as String).trim();
          final en = (source['english'] as String).trim();
          expect(
            seenPortuguese.add(pt),
            isTrue,
            reason: '$id reuses target sentence "$pt"',
          );
          expect(
            en.contains('('),
            isFalse,
            reason:
                '$id sourceItem.english "$en" must not contain grammar parentheticals',
          );
          expect(
            en.contains('->'),
            isFalse,
            reason: '$id sourceItem.english "$en" must not contain rule arrows',
          );
          for (final opt in List<String>.from(q['options'])) {
            expect(
              opt.length,
              lessThanOrEqualTo(50),
              reason: '$id option "$opt" must stay compact',
            );
          }
        }
      },
    );

    test(
      'unit_imperative_requests.json adheres to exercise invariants, has spoiler-free unique sentences, and feeds Lucky quiz',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        const unitPath = 'assets/data/exercises/unit_imperative_requests.json';
        validateExerciseFile(unitPath);

        final List<dynamic> items = jsonDecode(
          File(unitPath).readAsStringSync(),
        );
        expect(items, hasLength(18));

        final answersById = {
          for (final q in items)
            q['id'] as String: q['correctAnswer'] as String,
        };
        expect(answersById['impreq_q1'], equals('Vê'));
        expect(answersById['impreq_q2'], equals('Diz-me'));
        expect(answersById['impreq_q3'], equals('Traga-me'));
        expect(answersById['impreq_q4'], equals('Senta-te'));
        expect(answersById['impreq_q5'], equals('Ponha'));
        expect(answersById['impreq_q6'], equals('Vai'));
        expect(answersById['impreq_q7'], equals('Pede'));
        expect(answersById['impreq_q8'], equals('Liga ao Tiago e diz-lhe'));

        // 1 question per distinct target sentence, spoiler-free plain English hints, compact options
        final seenPortuguese = <String>{};
        for (final q in items) {
          final id = q['id'] as String;
          final source = q['sourceItem'] as Map<String, dynamic>;
          final pt = (source['portuguese'] as String).trim();
          final en = (source['english'] as String).trim();
          final answer = (q['correctAnswer'] as String).trim();
          expect(
            seenPortuguese.add(pt),
            isTrue,
            reason:
                '$id reuses target sentence "$pt" — keep one item per sentence',
          );
          expect(
            en.contains('('),
            isFalse,
            reason:
                '$id sourceItem.english "$en" must be a plain translation without grammar rule parentheticals',
          );
          expect(
            en.contains('->'),
            isFalse,
            reason: '$id sourceItem.english "$en" must not contain rule arrows',
          );
          expect(
            en.toLowerCase().contains(answer.toLowerCase()),
            isFalse,
            reason:
                '$id sourceItem.english "$en" must not leak Portuguese answer "$answer"',
          );
          for (final opt in List<String>.from(q['options'])) {
            expect(
              opt.length,
              lessThanOrEqualTo(50),
              reason:
                  '$id option "$opt" should stay compact for 55px buttons on 320x568',
            );
          }
        }

        // Behavioral check: QuizViewModel.startLuckyQuiz loads all 18 ids from unit_imperative_requests.json
        final expectedIds = items.map((q) => q['id'] as String).toSet();
        final otherSeenIds = <String>{};
        for (final path in [
          'assets/data/questions.json',
          'assets/data/combined_questions.json',
          'assets/data/interrogatives.json',
          'assets/data/prepositions.json',
        ]) {
          final decoded =
              jsonDecode(File(path).readAsStringSync()) as List<dynamic>;
          for (final entry in decoded) {
            if (entry is Map && entry['id'] != null) {
              otherSeenIds.add(entry['id'].toString());
              // Interrogative & preposition engines prefix IDs
              otherSeenIds.add('interrog_${entry['id']}');
              otherSeenIds.add('prep_${entry['id']}');
            }
          }
        }
        for (final entity in Directory('assets/data/exercises').listSync()) {
          if (entity is File &&
              entity.path.endsWith('.json') &&
              !entity.path.endsWith('unit_imperative_requests.json')) {
            final decoded =
                jsonDecode(entity.readAsStringSync()) as List<dynamic>;
            for (final entry in decoded) {
              if (entry is Map && entry['id'] != null) {
                otherSeenIds.add(entry['id'].toString());
              }
            }
          }
        }
        // Interrogative/preposition engines also generate index-based IDs when JSON lacks 'id'
        for (int i = 0; i < 500; i++) {
          otherSeenIds.add('interrog_$i');
          otherSeenIds.add('prep_$i');
        }

        final container = ProviderContainer(
          overrides: [
            storageServiceProvider.overrideWithValue(
              _PinnedSeenStorageService(otherSeenIds),
            ),
            verbServiceProvider.overrideWithValue(_EmptyVerbService()),
          ],
        );
        addTearDown(container.dispose);

        await container.read(quizViewModelProvider.notifier).startLuckyQuiz();
        final luckyIds = container
            .read(quizViewModelProvider)
            .questions
            .map((q) => q.id)
            .toSet();
        expect(
          luckyIds.containsAll(expectedIds),
          isTrue,
          reason:
              'startLuckyQuiz() must load all 18 questions from unit_imperative_requests.json (missing: ${expectedIds.difference(luckyIds)})',
        );
      },
    );

    testWidgets(
      'unit_imperative_requests.json cards render cleanly at 320x568 with large text without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320 * 2.0, 568 * 2.0);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final rawJson = File(
          'assets/data/exercises/unit_imperative_requests.json',
        ).readAsStringSync();
        final questions = QuestionLoaderService().parseQuestionsJson(
          rawJson,
          const [],
        );
        expect(questions, hasLength(18));

        final mockTts = MockTtsService();
        for (final q in questions) {
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                home: MediaQuery(
                  data: const MediaQueryData(
                    size: Size(320, 568),
                    textScaler: TextScaler.linear(1.2),
                  ),
                  child: Scaffold(
                    body: QuestionCard(
                      question: q,
                      onAnswer: (_) {},
                      onNext: () {},
                      ttsService: mockTts,
                      isCorrect: false,
                      wrongAnswers: const {},
                    ),
                  ),
                ),
              ),
            ),
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'Question ${q.id} overflowed on 320x568',
          );
        }
      },
    );

    test(
      'unit_quantifiers_and_intensifiers.json adheres to exercise invariants, has spoiler-free unique sentences, and feeds Lucky quiz',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        const unitPath =
            'assets/data/exercises/unit_quantifiers_and_intensifiers.json';
        validateExerciseFile(unitPath);

        final List<dynamic> items = jsonDecode(
          File(unitPath).readAsStringSync(),
        );
        expect(items, hasLength(22));

        final answersById = {
          for (final q in items)
            q['id'] as String: q['correctAnswer'] as String,
        };
        expect(answersById['quant_q1'], equals('tão'));
        expect(answersById['quant_q2'], equals('tão'));
        expect(answersById['quant_q3'], equals('tantas'));
        expect(answersById['quant_q4'], equals('tantos'));
        expect(answersById['quant_q5'], equals('tanto'));
        expect(answersById['quant_q6'], equals('tanta'));

        final seenPortuguese = <String>{};
        for (final q in items) {
          final id = q['id'] as String;
          final source = q['sourceItem'] as Map<String, dynamic>;
          final pt = (source['portuguese'] as String).trim();
          final en = (source['english'] as String).trim();
          final answer = (q['correctAnswer'] as String).trim();
          expect(
            seenPortuguese.add(pt),
            isTrue,
            reason:
                '$id reuses target sentence "$pt" — keep one item per sentence',
          );
          expect(
            en.contains('('),
            isFalse,
            reason:
                '$id sourceItem.english "$en" must be a plain translation without grammar rule parentheticals',
          );
          expect(
            en.contains('->'),
            isFalse,
            reason: '$id sourceItem.english "$en" must not contain rule arrows',
          );
          expect(
            en.toLowerCase().contains(answer.toLowerCase()),
            isFalse,
            reason:
                '$id sourceItem.english "$en" must not leak Portuguese answer "$answer"',
          );
          for (final opt in List<String>.from(q['options'])) {
            expect(
              opt.length,
              lessThanOrEqualTo(50),
              reason:
                  '$id option "$opt" should stay compact for 55px buttons on 320x568',
            );
          }
        }

        final expectedIds = items.map((q) => q['id'] as String).toSet();
        final otherSeenIds = <String>{};
        for (final path in [
          'assets/data/questions.json',
          'assets/data/combined_questions.json',
          'assets/data/interrogatives.json',
          'assets/data/prepositions.json',
        ]) {
          final decoded =
              jsonDecode(File(path).readAsStringSync()) as List<dynamic>;
          for (final entry in decoded) {
            if (entry is Map && entry['id'] != null) {
              otherSeenIds.add(entry['id'].toString());
              otherSeenIds.add('interrog_${entry['id']}');
              otherSeenIds.add('prep_${entry['id']}');
            }
          }
        }
        for (final entity in Directory('assets/data/exercises').listSync()) {
          if (entity is File &&
              entity.path.endsWith('.json') &&
              !entity.path.endsWith('unit_quantifiers_and_intensifiers.json')) {
            final decoded =
                jsonDecode(entity.readAsStringSync()) as List<dynamic>;
            for (final entry in decoded) {
              if (entry is Map && entry['id'] != null) {
                otherSeenIds.add(entry['id'].toString());
              }
            }
          }
        }
        for (int i = 0; i < 500; i++) {
          otherSeenIds.add('interrog_$i');
          otherSeenIds.add('prep_$i');
        }

        final container = ProviderContainer(
          overrides: [
            storageServiceProvider.overrideWithValue(
              _PinnedSeenStorageService(otherSeenIds),
            ),
            verbServiceProvider.overrideWithValue(_EmptyVerbService()),
          ],
        );
        addTearDown(container.dispose);

        await container.read(quizViewModelProvider.notifier).startLuckyQuiz();
        final luckyIds = container
            .read(quizViewModelProvider)
            .questions
            .map((q) => q.id)
            .toSet();
        expect(
          luckyIds.containsAll(expectedIds),
          isTrue,
          reason:
              'startLuckyQuiz() must load all 22 questions from unit_quantifiers_and_intensifiers.json (missing: ${expectedIds.difference(luckyIds)})',
        );
      },
    );

    testWidgets(
      'unit_quantifiers_and_intensifiers.json cards render cleanly at 320x568 with large text without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320 * 2.0, 568 * 2.0);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final rawJson = File(
          'assets/data/exercises/unit_quantifiers_and_intensifiers.json',
        ).readAsStringSync();
        final questions = QuestionLoaderService().parseQuestionsJson(
          rawJson,
          const [],
        );
        expect(questions, hasLength(22));

        final mockTts = MockTtsService();
        for (final q in questions) {
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                home: MediaQuery(
                  data: const MediaQueryData(
                    size: Size(320, 568),
                    textScaler: TextScaler.linear(1.2),
                  ),
                  child: Scaffold(
                    body: QuestionCard(
                      question: q,
                      onAnswer: (_) {},
                      onNext: () {},
                      ttsService: mockTts,
                      isCorrect: false,
                      wrongAnswers: const {},
                    ),
                  ),
                ),
              ),
            ),
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'Question ${q.id} overflowed on 320x568',
          );
        }
      },
    );

    test(
      'grammar_rules.json adheres to exercise invariants and every category has a GrammarQuizScreen tile',
      () {
        validateExerciseFile('assets/data/grammar_rules.json');
        final List<dynamic> rules = jsonDecode(
          File('assets/data/grammar_rules.json').readAsStringSync(),
        );
        final ids = rules.map((r) => r['id']).toSet();
        expect(
          ids,
          containsAll([
            'gram_wishes_001',
            'gram_wishes_005',
            'gram_intensifiers_001',
            'gram_intensifiers_005',
            'gram_intensifiers_006',
            'gram_intensifiers_008',
            'gram_indefinites_001',
            'gram_indefinites_005',
            'gram_indefinites_006',
            'gram_indefinites_008',
            'gram_irregular_plurals_001',
          ]),
        );

        final tileFilters = GrammarQuizScreen.categoryFilters.toSet();
        final ruleCategories = rules
            .map((r) => r['category'].toString())
            .toSet();
        for (final cat in ruleCategories) {
          expect(
            tileFilters.contains(cat),
            isTrue,
            reason:
                'Grammar category "$cat" in grammar_rules.json must have a tile in GrammarQuizScreen',
          );
        }
      },
    );

    test(
      'grammar_flashcards.json includes G1 through G25 with concise emoji-free explanations',
      () {
        final List<dynamic> cards = jsonDecode(
          File('assets/data/grammar_flashcards.json').readAsStringSync(),
        );
        final ids = cards.map((c) => c['id']).toSet();
        for (int i = 1; i <= 25; i++) {
          expect(
            ids.contains('G$i'),
            isTrue,
            reason: 'grammar_flashcards.json must contain G$i',
          );
        }
        final emojiRegex = RegExp(
          r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]',
          unicode: true,
        );
        for (final card in cards) {
          final explanation = (card['explanation'] ?? '').toString().trim();
          expect((card['portuguese'] ?? '').toString().trim(), isNotEmpty);
          expect((card['english'] ?? '').toString().trim(), isNotEmpty);
          expect(explanation, isNotEmpty);
          expect(
            emojiRegex.hasMatch(explanation),
            isFalse,
            reason: 'Card ${card['id']} explanation must not contain emoji',
          );
        }
        for (final i in [13, 14, 15, 16, 17, 18, 19, 20, 23, 24, 25]) {
          final card = cards.firstWhere((c) => c['id'] == 'G$i');
          expect(
            (card['explanation'] as String).length,
            lessThanOrEqualTo(360),
            reason:
                'G$i explanation should remain concise for spoken auto-advance',
          );
        }
        for (final i in [19, 20, 23, 24, 25]) {
          final card = cards.firstWhere((c) => c['id'] == 'G$i');
          expect(
            (card['explanation'] as String).contains('/'),
            isFalse,
            reason:
                'G$i explanation must spell forms out instead of slash-notation read aloud by TTS',
          );
        }
      },
    );

    test(
      'cloze exercises use 4+ underscore blanks and buildClozeReplayText reconstructs full spoken sentences',
      () {
        final threeUnderscoreOnly = RegExp(r'(?<!_)_{3}(?!_)');
        for (final entity in Directory('assets/data/exercises').listSync()) {
          if (entity is File && entity.path.endsWith('.json')) {
            final List<dynamic> items = jsonDecode(entity.readAsStringSync());
            for (final q in items) {
              if (q['type'] == 'cloze') {
                final qt = (q['questionText'] ?? '').toString();
                expect(
                  threeUnderscoreOnly.hasMatch(qt),
                  isFalse,
                  reason:
                      '${q['id']} in ${entity.path} must use 4+ underscores instead of 3',
                );
              }
            }
          }
        }

        Question makeCloze(String questionText, String answer, String srcPt) {
          return Question(
            id: 'test_cloze',
            questionText: questionText,
            options: [answer, 'x'],
            correctAnswer: answer,
            type: QuestionType.cloze,
            sourceItem: LanguageItem(
              id: 'src',
              portuguese: srcPt,
              english: 'en',
            ),
          );
        }

        expect(
          QuestionCardState.buildClozeReplayText(
            makeCloze(
              'Complete com o Presente do Conjuntivo (sujeitos diferentes): "Espero que ele ____ a tempo ao jantar."',
              'chegue',
              'Espero que ele chegue a tempo.',
            ),
          ),
          equals('Espero que ele chegue a tempo ao jantar.'),
        );

        expect(
          QuestionCardState.buildClozeReplayText(
            makeCloze(
              'Qual preposição usamos com "esperar" no sentido de aguardar alguém ("wait for")? "Estou a esperar ____ ti."',
              'por',
              'Estou a esperar por ti.',
            ),
          ),
          equals('Estou a esperar por ti.'),
        );

        expect(
          QuestionCardState.buildClozeReplayText(
            makeCloze(
              'Eu oiço música. -> Sr. Silva, (você - formal) ____ com atenção as instruções, por favor.',
              'oiça',
              'Oiça com atenção!',
            ),
          ),
          equals(
            'Eu oiço música. Sr. Silva, oiça com atenção as instruções, por favor.',
          ),
        );

        expect(
          QuestionCardState.buildClozeReplayText(
            makeCloze('O Pedro (fazer) ____ os exercícios.', 'faz', 'Ele faz'),
          ),
          equals('O Pedro faz os exercícios.'),
        );

        expect(
          QuestionCardState.buildClozeReplayText(
            makeCloze(
              "Fill in the blank: 'Não ______ bem português' (I don't speak Portuguese well)",
              'falo',
              'Não falo bem português',
            ),
          ),
          equals('Não falo bem português'),
        );
      },
    );

    test(
      'indirect_object_pronouns.json adheres to exercise invariants and includes target items',
      () {
        validateExerciseFile(
          'assets/data/exercises/indirect_object_pronouns.json',
        );

        final file = File(
          'assets/data/exercises/indirect_object_pronouns.json',
        );
        final List<dynamic> jsonList = jsonDecode(file.readAsStringSync());
        final ids = jsonList.map((e) => e['id']).toSet();
        expect(ids.contains('indir_pron_carlos_senha'), isTrue);
        expect(ids.contains('indir_pron_carlos_informal'), isTrue);
      },
    );

    test(
      'phrases.json and verb_phrases.json have valid non-empty structures and cover new topics',
      () {
        final phrasesFile = File('assets/data/phrases.json');
        expect(phrasesFile.existsSync(), isTrue);
        final List<dynamic> phrases = jsonDecode(
          phrasesFile.readAsStringSync(),
        );
        expect(phrases, isNotEmpty);
        final phraseCategories = <String>{};
        for (final p in phrases) {
          expect((p['portuguese'] ?? '').toString().trim(), isNotEmpty);
          expect((p['english'] ?? '').toString().trim(), isNotEmpty);
          if (p['category'] != null) {
            phraseCategories.add(p['category'].toString());
          }
        }
        expect(phraseCategories, contains('House & Rooms'));
        expect(phraseCategories, contains('Household Items'));
        expect(phraseCategories, contains('Body & Health'));
        expect(phraseCategories, contains('Everyday Items'));

        final verbPhrasesFile = File('assets/data/verb_phrases.json');
        expect(verbPhrasesFile.existsSync(), isTrue);
        final List<dynamic> verbPhrases = jsonDecode(
          verbPhrasesFile.readAsStringSync(),
        );
        expect(verbPhrases, isNotEmpty);
        final verbSet = <String>{};
        for (final vp in verbPhrases) {
          expect((vp['verb'] ?? '').toString().trim(), isNotEmpty);
          expect((vp['portuguese'] ?? '').toString().trim(), isNotEmpty);
          expect((vp['english'] ?? '').toString().trim(), isNotEmpty);
          verbSet.add(vp['verb'].toString());
        }
        expect(verbSet, contains('cozinhar'));
        expect(verbSet, contains('dormir'));
        expect(verbSet, contains('doer'));
        expect(verbSet, contains('carregar'));
        expect(verbSet, contains('decidir'));
        expect(verbSet, contains('trocar'));
        expect(verbSet, contains('festejar'));
        expect(verbSet, contains('aceitar'));
        expect(verbSet, contains('empurrar'));
        expect(verbSet, contains('aconselhar'));
        expect(verbSet, contains('pesquisar'));
        expect(verbSet, contains('evitar'));
        expect(verbSet, contains('cumprimentar'));
        expect(verbSet, contains('surpreender'));
        expect(verbSet, contains('desfilar'));
        expect(verbSet, contains('existir'));
        expect(verbSet, contains('sublinhar'));
        expect(verbSet, contains('esclarecer'));
        expect(verbSet, contains('colocar'));
        expect(verbSet, contains('convidar'));
        expect(verbSet, contains('oferecer'));
        expect(verbSet, contains('incomodar'));
        expect(verbSet, contains('ensinar'));
        expect(verbSet, contains('cantar'));
        expect(verbSet, contains('viajar'));
        expect(verbSet, contains('ficar'));
      },
    );

    test(
      'verbs.csv includes traduzir, sentar, espirrar, herdar, and praticar with all conjugation fields populated',
      () {
        final verbsFile = File('assets/data/verbs.csv');
        expect(verbsFile.existsSync(), isTrue);
        final lines = verbsFile.readAsLinesSync();

        for (final verb in [
          'traduzir',
          'sentar',
          'espirrar',
          'herdar',
          'praticar',
          'atender',
          'tirar',
          'decidir',
          'trocar',
          'festejar',
          'celebrar',
          'aceitar',
          'puxar',
          'empurrar',
          'aconselhar',
          'pesquisar',
          'evitar',
          'cumprimentar',
          'surpreender',
          'desfilar',
          'existir',
          'encontrar',
          'sublinhar',
          'esclarecer',
          'incomodar',
          'aplaudir',
        ]) {
          final verbLine = lines.firstWhere(
            (l) => l.startsWith('$verb,'),
            orElse: () => '',
          );
          expect(
            verbLine,
            isNotEmpty,
            reason: 'verbs.csv must contain an entry for $verb',
          );
          final parts = verbLine.split(',');
          expect(
            parts.length,
            greaterThanOrEqualTo(7),
            reason: '$verb entry in verbs.csv must have at least 7 fields',
          );
        }
      },
    );

    test('questions.json has unique IDs and all answers present in options', () {
      final file = File('assets/data/questions.json');
      expect(file.existsSync(), isTrue);

      final content = file.readAsStringSync();
      final List<dynamic> jsonList = jsonDecode(content);
      expect(jsonList, isNotEmpty);

      final seenIds = <String>{};
      for (final q in jsonList) {
        final id = q['id'] as String;
        expect(
          seenIds.add(id),
          isTrue,
          reason: 'Duplicate question ID "$id" in questions.json',
        );

        final options = List<String>.from(q['options'] ?? []);
        final answer = q['answer'] ?? q['correctAnswer'];
        expect(
          options.contains(answer),
          isTrue,
          reason: 'Question $id: answer "$answer" must be in options',
        );

        final numPart = int.tryParse(id.replaceFirst('q_', '')) ?? 0;
        if (numPart >= 6288) {
          final qText = (q['question'] ?? q['questionText'] ?? '').toString();
          expect(
            qText.contains('+ nome'),
            isFalse,
            reason:
                'Question $id ("$qText") must test Portuguese language rather than grammar rule notation',
          );
          expect(
            (answer ?? '').toString().contains('+ nome'),
            isFalse,
            reason:
                'Question $id answer "$answer" must not be a grammar rule fragment',
          );
        }
      }

      final inboxLines = File('assets/data/inbox.md')
          .readAsLinesSync()
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty && !l.startsWith('#'))
          .toList();
      expect(
        inboxLines,
        isEmpty,
        reason:
            'assets/data/inbox.md must remain empty after ingestion so future runs do not duplicate source.md',
      );
    });

    test(
      'combined_questions.json and questions.json have zero question text overlap with any exercise unit file',
      () {
        final combinedFile = File('assets/data/combined_questions.json');
        expect(combinedFile.existsSync(), isTrue);
        final List<dynamic> combinedList = jsonDecode(
          combinedFile.readAsStringSync(),
        );
        final combinedQuestions = combinedList
            .map(
              (q) =>
                  (q['question'] ?? q['questionText'] ?? '').toString().trim(),
            )
            .where((t) => t.isNotEmpty)
            .toSet();

        final questionsFile = File('assets/data/questions.json');
        expect(questionsFile.existsSync(), isTrue);
        final List<dynamic> questionsList = jsonDecode(
          questionsFile.readAsStringSync(),
        );
        final bankQuestions = questionsList
            .map(
              (q) =>
                  (q['question'] ?? q['questionText'] ?? '').toString().trim(),
            )
            .where((t) => t.isNotEmpty)
            .toSet();

        final exercisesDir = Directory('assets/data/exercises');
        expect(exercisesDir.existsSync(), isTrue);

        for (final entity in exercisesDir.listSync()) {
          if (entity is File && entity.path.endsWith('.json')) {
            final List<dynamic> exerciseList = jsonDecode(
              entity.readAsStringSync(),
            );
            for (final eq in exerciseList) {
              final text = (eq['questionText'] ?? eq['question'] ?? '')
                  .toString()
                  .trim();
              if (text.isNotEmpty) {
                expect(
                  combinedQuestions.contains(text),
                  isFalse,
                  reason:
                      'Question "$text" in ${entity.path} must not be duplicated in combined_questions.json',
                );
                expect(
                  bankQuestions.contains(text),
                  isFalse,
                  reason:
                      'Question "$text" in ${entity.path} must not be duplicated in questions.json',
                );
              }
            }
          }
        }

        // Case-insensitive bank x bank check for newly added questions (q_5734+)
        final preExistingBankLower = <String>{};
        final newBankQuestions = <Map<String, dynamic>>[];
        for (final q in questionsList) {
          final idStr = (q['id'] as String?) ?? '';
          final numPart = int.tryParse(idStr.replaceFirst('q_', '')) ?? 0;
          final textLower = (q['question'] ?? q['questionText'] ?? '')
              .toString()
              .trim()
              .toLowerCase();
          if (numPart <= 5733) {
            preExistingBankLower.add(textLower);
          } else {
            newBankQuestions.add(Map<String, dynamic>.from(q as Map));
          }
        }
        final combinedLower = combinedQuestions
            .map((t) => t.toLowerCase())
            .toSet();
        for (final nq in newBankQuestions) {
          final textLower = (nq['question'] ?? nq['questionText'] ?? '')
              .toString()
              .trim()
              .toLowerCase();
          expect(
            preExistingBankLower.contains(textLower),
            isFalse,
            reason:
                'New question ${nq['id']} ("${nq['question']}") duplicates pre-existing questions.json',
          );
          expect(
            combinedLower.contains(textLower),
            isFalse,
            reason:
                'New question ${nq['id']} ("${nq['question']}") duplicates combined_questions.json',
          );
        }
      },
    );

    test(
      'ExerciseListScreen registers valid units with existing asset paths',
      () {
        const screen = ExerciseListScreen();
        expect(screen.units, isNotEmpty);

        for (final unit in screen.units) {
          expect(unit['title'], isNotEmpty);
          expect(unit['subtitle'], isNotEmpty);
          expect(unit['path'], isNotEmpty);
          expect(unit['icon'], isNotEmpty);

          final assetFile = File(unit['path']!);
          expect(
            assetFile.existsSync(),
            isTrue,
            reason: 'Exercise unit path "${unit['path']}" must exist on disk',
          );
        }

        final unitPaths = screen.units.map((u) => u['path']).toList();
        expect(
          unitPaths.contains('assets/data/exercises/unit_conjunctions.json'),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_sentence_transformations.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_comparatives_and_duration.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_rooms_in_the_house.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains('assets/data/exercises/unit_household_items.json'),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_body_parts_and_health.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains('assets/data/exercises/unit_everyday_items.json'),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_question_formation.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_prepositions_para_por.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_imperative_formal_informal.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_synonyms_antonyms.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_past_tense_and_holidays.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_wishes_indefinites_connectors.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_traditions_and_neighborhoods.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_imperative_requests.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_quantifiers_and_intensifiers.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_verbs_prepositions_expressions.json',
          ),
          isTrue,
        );
        expect(
          unitPaths.contains(
            'assets/data/exercises/unit_indefinites_classroom_time.json',
          ),
          isTrue,
        );
      },
    );

    test(
      'CategorySelectionScreen covers all categories present in questions.json',
      () {
        const screen = CategorySelectionScreen();
        expect(screen.categories, contains('Hobbies & Leisure'));
        expect(screen.categories, contains('Office & Work'));
        expect(screen.categories, contains('House & Rooms'));
        expect(screen.categories, contains('Household Items'));
        expect(screen.categories, contains('Body & Health'));
        expect(screen.categories, contains('Everyday Items'));

        final file = File('assets/data/questions.json');
        final List<dynamic> jsonList = jsonDecode(file.readAsStringSync());
        final categoriesInBank = jsonList
            .map((q) => (q['cat'] as String?) ?? 'General')
            .toSet();

        for (final cat in categoriesInBank) {
          expect(
            screen.categories.contains(cat),
            isTrue,
            reason:
                'Category "$cat" from questions.json must have a corresponding route in CategorySelectionScreen',
          );
        }
      },
    );

    test(
      'vocabulary.json present_tense and past_tense are null or 5-person Maps and new entries do not overlap source.md',
      () {
        final vocabFile = File('assets/vocabulary.json');
        expect(vocabFile.existsSync(), isTrue);
        final List<dynamic> vocabList = jsonDecode(
          vocabFile.readAsStringSync(),
        );
        const requiredKeys = {'eu', 'tu', 'ele_ela_voce', 'nos', 'voces_eles'};

        final sourceLines = File('assets/data/source.md').readAsLinesSync();
        final sourcePt = <String>{};
        for (final line in sourceLines) {
          final s = line.trim();
          if (s.startsWith('|')) {
            final parts = s.split('|').map((p) => p.trim()).toList();
            if (parts.length >= 4 &&
                !parts[1].contains('Portugues') &&
                !parts[1].contains('---')) {
              sourcePt.add(parts[1].toLowerCase());
            }
          }
        }

        final canonicalTopicCategories = vocabList
            .where(
              (e) =>
                  e['id'] is int &&
                  (e['id'] as int) <= 1003 &&
                  e['topic_category'] != null,
            )
            .map((e) => e['topic_category'].toString())
            .toSet();

        for (final entry in vocabList) {
          final id = entry['id'];
          for (final field in ['present_tense', 'past_tense']) {
            final val = entry[field];
            if (val != null) {
              expect(
                val,
                isA<Map>(),
                reason: 'Entry $id $field must be null or a Map',
              );
              final keys = (val as Map).keys.map((k) => k.toString()).toSet();
              expect(
                keys,
                equals(requiredKeys),
                reason: 'Entry $id $field must have 5 person keys',
              );
            }
          }
          if (id is int && id >= 985) {
            final pt = (entry['portuguese'] as String).trim().toLowerCase();
            expect(
              sourcePt.contains(pt),
              isFalse,
              reason:
                  'New vocabulary.json entry $id ("$pt") must not duplicate source.md',
            );
          }
          if (id is int && id >= 1004) {
            final tc = entry['topic_category']?.toString();
            expect(
              canonicalTopicCategories.contains(tc),
              isTrue,
              reason:
                  'Entry $id topic_category "$tc" should match an existing canonical category',
            );
          }
        }

        for (int targetId = 1036; targetId <= 1168; targetId++) {
          final entry = vocabList.firstWhere(
            (e) => e['id'] == targetId,
            orElse: () => null,
          );
          expect(
            entry,
            isNotNull,
            reason: 'vocabulary.json must contain flashcard #$targetId',
          );
          final card = FlashcardItem.fromVocabJson(
            Map<String, dynamic>.from(entry as Map),
          );
          if (targetId <= 1043) {
            expect(card.category, equals('GRAMMAR'));
          }
          expect(
            card.english.contains('('),
            isFalse,
            reason:
                'Flashcard #$targetId english "${card.english}" should be spoken-friendly without grammar parentheticals',
          );
          expect(card.examplePt, isNotEmpty);
          expect(card.exampleEn, isNotEmpty);
          if (targetId >= 1044) {
            expect(
              card.portuguese.contains('/'),
              isFalse,
              reason:
                  'Flashcard #$targetId portuguese "${card.portuguese}" must not contain "/" spoken aloud by TTS',
            );
            expect(
              card.examplePt!.toLowerCase().endsWith(
                    card.portuguese.toLowerCase(),
                  ) &&
                  card.portuguese.split(' ').length > 4,
              isFalse,
              reason:
                  'Flashcard #$targetId must not repeat an identical full clause in both portuguese and examplePt',
            );
          }
        }
      },
    );
  });
}
