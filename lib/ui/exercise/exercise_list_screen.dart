import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'exercise_screen.dart';
import '../vocabulary/vocabulary_list_screen.dart';

class ExerciseListScreen extends StatelessWidget {
  const ExerciseListScreen({super.key});

  final List<Map<String, String>> units = const [
    {
      'title': 'Unit 2: Irregular Verbs (Part 1)',
      'subtitle': 'Presente do Indicativo: Sentir, Dormir, etc.',
      'path': 'assets/data/exercises/unit_2.json',
      'hintPath': 'assets/images/unit_2_hint.png',
      'icon': 'school',
    },
    {
      'title': 'Unit 3: Verbo Ser',
      'subtitle': 'Identity vs Location (Ser vs Ficar)',
      'path': 'assets/data/exercises/unit_3.json',
      'hintPath': 'assets/images/unit_3_hint.png',
      'icon': 'person',
    },
    {
      'title': 'Unit 4: Irregular Verbs (Part 2)',
      'subtitle': 'Ter, Ver, Fazer, Dizer, etc.',
      'path': 'assets/data/exercises/unit_4.json',
      'hintPath': 'assets/images/unit_4_hint.png',
      'icon': 'build',
    },
    {
      'title': 'Unit 5: Regular Verbs',
      'subtitle': 'Presente do Indicativo: -ar, -er, -ir',
      'path': 'assets/data/exercises/unit_5.json',
      'hintPath': 'assets/images/unit_5_hint.png',
      'icon': 'chat',
    },
    {
      'title': 'Unit 6: New Vocabulary',
      'subtitle': 'Practice new vocabulary from new.md',
      'path': 'assets/data/exercises/unit_6.json',
      'icon': 'book',
    },
    {
      'title': 'Unit 7: Even More Vocabulary',
      'subtitle': 'Practice new vocabulary from Even_More_words.md',
      'path': 'assets/data/exercises/unit_7.json',
      'icon': 'book',
    },
    {
      'title': 'Unit 8: Monday Mar 9 Vocabulary',
      'subtitle':
          'Practice new words and related phrases from mon_mar_9_words.md',
      'path': 'assets/data/exercises/unit_8.json',
      'icon': 'book',
    },
    {
      'title': 'Verb Conjugation Quiz',
      'subtitle': 'Practice all verbs from your vocabulary',
      'path': 'assets/data/exercises/verb_conjugation_quiz.json',
      'icon': 'school',
    },
    {
      'title': 'Unit 10: Word Order & Pronouns',
      'subtitle': 'Reorder elements and conjugate reflexive verbs',
      'path': 'assets/data/exercises/unit_10.json',
      'icon': 'school',
    },
    {
      'title': 'Prepositional Pronouns',
      'subtitle': 'Practice comigo, contigo, connosco, etc.',
      'path': 'assets/data/exercises/prepositional_pronouns.json',
      'icon': 'chat',
    },
    {
      'title': 'Indirect Object Pronouns',
      'subtitle': 'Practice me, te, lhe, nos, vos, lhes.',
      'path': 'assets/data/exercises/indirect_object_pronouns.json',
      'icon': 'chat',
    },
    {
      'title': 'Conjunctions: Quando, Porque, Mas, E',
      'subtitle': 'Practice connectors and linking words from Class 6',
      'path': 'assets/data/exercises/unit_conjunctions.json',
      'icon': 'chat',
    },
    {
      'title': 'Unit 11: Comparatives, Time & Life Events',
      'subtitle': 'Practice tão... como, tanto... como, há vs desde, marriage & deixis',
      'path': 'assets/data/exercises/unit_comparatives_and_duration.json',
      'icon': 'school',
    },
    {
      'title': 'Sentence Transformations & Grammar',
      'subtitle': 'Practice future tense, comparatives, há/desde & pronouns',
      'path': 'assets/data/exercises/unit_sentence_transformations.json',
      'icon': 'school',
    },
    {
      'title': 'Unit 12: Rooms in the House',
      'subtitle': 'As divisões da casa: cozinha, sala, quarto, casa de banho...',
      'path': 'assets/data/exercises/unit_rooms_in_the_house.json',
      'icon': 'home',
    },
    {
      'title': 'Unit 13: Household Items & Appliances',
      'subtitle': 'Objetos da casa: frigorífico, loiça, aspirador, utensílios...',
      'path': 'assets/data/exercises/unit_household_items.json',
      'icon': 'build',
    },
    {
      'title': 'Unit 14: Parts of the Body & Health',
      'subtitle': 'O corpo humano: partes do corpo, dores, sintomas e cuidados...',
      'path': 'assets/data/exercises/unit_body_parts_and_health.json',
      'icon': 'person',
    },
    {
      'title': 'Unit 15: Everyday Items & Belongings',
      'subtitle': 'Objetos do dia a dia: telemóvel, chaves, carteira, passe...',
      'path': 'assets/data/exercises/unit_everyday_items.json',
      'icon': 'school',
    },
    {
      'title': 'Unit 16: Question Formation',
      'subtitle': 'Faça perguntas para as respostas dadas (Quem, Onde, Porque, Como...)',
      'path': 'assets/data/exercises/unit_question_formation.json',
      'icon': 'chat',
    },
    {
      'title': 'Unit 17: Prepositions: Para vs. Por',
      'subtitle': 'Objetivo, destino, opinião vs. motivo, trajeto, duração e contrações',
      'path': 'assets/data/exercises/unit_prepositions_para_por.json',
      'icon': 'school',
    },
    {
      'title': 'Unit 18: The Imperative: Tu vs. Você',
      'subtitle': 'Formas afirmativas formais e informais: conselhos, pedidos e instruções',
      'path': 'assets/data/exercises/unit_imperative_formal_informal.json',
      'icon': 'build',
    },
    {
      'title': 'Unit 19: Synonyms & Antonyms',
      'subtitle': 'Sinónimos e antónimos essenciais: festejar/celebrar, aceitar/recusar, pôr/tirar...',
      'path': 'assets/data/exercises/unit_synonyms_antonyms.json',
      'icon': 'chat',
    },
    {
      'title': 'Unit 20: Past Tense & Seasonal Vocabulary',
      'subtitle': 'Pretérito Perfeito vs Imperfeito, mesa, talheres, futebol e tradições de Natal',
      'path': 'assets/data/exercises/unit_past_tense_and_holidays.json',
      'icon': 'school',
    },
    {
      'title': 'Unit 21: Wishes, Indefinites & Connectors',
      'subtitle': 'Esperar/desejar (+ inf vs conjuntivo), alguém/ninguém/tudo/nada, tão vs tanto, após/a seguir',
      'path': 'assets/data/exercises/unit_wishes_indefinites_connectors.json',
      'icon': 'chat',
    },
    {
      'title': 'Unit 22: Neighborhoods, Traditions & Celebrations',
      'subtitle': 'Passagem de Ano, passas, presépio, bairros antigos, veem/põem, boleia & expressões',
      'path': 'assets/data/exercises/unit_traditions_and_neighborhoods.json',
      'icon': 'home',
    },
    {
      'title': 'Unit 23: Polite Questions to Imperative',
      'subtitle': 'Transformar perguntas no Imperativo: tu (3.ª p. presente) vs. você (1.ª p. presente)',
      'path': 'assets/data/exercises/unit_imperative_requests.json',
      'icon': 'chat',
    },
    {
      'title': 'Unit 24: Variable Indefinites & Tão / Tanto',
      'subtitle': 'Algum, nenhum, muito, pouco, todo, outro (género/número) & tão vs. tanto/a/os/as',
      'path': 'assets/data/exercises/unit_quantifiers_and_intensifiers.json',
      'icon': 'school',
    },
    {
      'title': 'Unit 25: A2 Verbs, Prepositions & Expressions',
      'subtitle': 'Contar com, candidatar-se a, arrepender-se de, despedir-se de, nem... nem & veem/vêm',
      'path': 'assets/data/exercises/unit_verbs_prepositions_expressions.json',
      'icon': 'chat',
    },
    {
      'title': 'Unit 26: A2 Indefinites, Classroom & Time',
      'subtitle': 'Alguém/ninguém, nenhum, antes/depois do/da/das, quando & enquanto',
      'path': 'assets/data/exercises/unit_indefinites_classroom_time.json',
      'icon': 'school',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercises'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'vocabulary') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VocabularyListScreen(),
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) {
              return const [
                PopupMenuItem<String>(
                  value: 'vocabulary',
                  child: Text('Vocabulary'),
                ),
              ];
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: units.length,
        itemBuilder: (context, index) {
          final unit = units[index];
          return FadeInUp(
            duration: const Duration(milliseconds: 300),
            delay: Duration(milliseconds: (index % 6) * 100),
            child: Card(
              elevation: 4,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.1),
                  child: Icon(
                    _getIcon(unit['icon']!),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: Text(
                  unit['title']!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(unit['subtitle']!),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ExerciseScreen(
                        unitName: unit['title']!,
                        unitPath: unit['path']!,
                        hintPath: unit['hintPath'],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'school':
        return Icons.school;
      case 'person':
        return Icons.person;
      case 'home':
        return Icons.home;
      case 'build':
        return Icons.build;
      case 'chat':
        return Icons.chat_bubble_outline;
      default:
        return Icons.book;
    }
  }
}
