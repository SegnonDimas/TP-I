import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/question_model.dart';
import '../models/result_model.dart';
import '../../domain/entities/access_code.dart';
import 'dart:math';

abstract class MbtiRemoteDataSource {
  Future<List<QuestionModel>> getQuestions();
  Future<void> saveResult(ResultModel result);
  Future<List<ResultModel>> getAllResults();
  Future<void> updateResult(ResultModel result);
  Future<void> deleteResult(String id);
  Future<List<ResultModel>> getResultsByType(String mbtiType);
  Future<String> generateAccessCode(bool isMastercardScholar);
  Future<AccessCode?> validateAccessCode(String code);
}

class MbtiRemoteDataSourceImpl implements MbtiRemoteDataSource {
  final FirebaseFirestore firestore;

  MbtiRemoteDataSourceImpl({required this.firestore});

  @override
  Future<String> generateAccessCode(bool isMastercardScholar) async {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // No I, O, 0, 1 for clarity
    final random = Random();
    final code = String.fromCharCodes(Iterable.generate(8, (_) => chars.codeUnitAt(random.nextInt(chars.length))));

    await firestore.collection('access_codes').add({
      'code': code,
      'isUsed': false,
      'isMastercardScholar': isMastercardScholar,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return code;
  }

  @override
  Future<AccessCode?> validateAccessCode(String code) async {
    final snapshot = await firestore
        .collection('access_codes')
        .where('code', isEqualTo: code.toUpperCase())
        .where('isUsed', isEqualTo: false)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final doc = snapshot.docs.first;
    final data = doc.data();

    // Mark as used
    await doc.reference.update({'isUsed': true});

    return AccessCode(
      id: doc.id,
      code: data['code'],
      isUsed: true,
      isMastercardScholar: data['isMastercardScholar'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  @override
  Future<List<QuestionModel>> getQuestions() async {
    return _staticQuestions;
  }

  @override
  Future<void> saveResult(ResultModel result) async {
    print("DEBUG Firestore: Tentative de sauvegarde pour ${result.userName} avec le code ${result.code}");
    try {
      await firestore.collection('results').add(result.toJson());
      print("DEBUG Firestore: Sauvegarde réussie");
    } catch (e) {
      print("DEBUG Firestore: Erreur lors de la sauvegarde: $e");
      rethrow;
    }
  }

  @override
  Future<List<ResultModel>> getAllResults() async {
    print("DEBUG Firestore: Récupération de tous les résultats...");
    final snapshot = await firestore.collection('results').orderBy('date', descending: true).get();
    print("DEBUG Firestore: ${snapshot.docs.length} documents récupérés");
    return snapshot.docs.map((doc) => ResultModel.fromJson(doc.data(), doc.id)).toList();
  }

  @override
  Future<void> updateResult(ResultModel result) async {
    await firestore.collection('results').doc(result.id).update(result.toJson());
  }

  @override
  Future<void> deleteResult(String id) async {
    await firestore.collection('results').doc(id).delete();
  }

  @override
  Future<List<ResultModel>> getResultsByType(String mbtiType) async {
    final snapshot = await firestore
        .collection('results')
        .where('mbtiType', isEqualTo: mbtiType)
        .get();
    
    final results = snapshot.docs.map((doc) => ResultModel.fromJson(doc.data(), doc.id)).toList();
    
    // Sort in memory to avoid requiring a composite index in Firestore
    results.sort((a, b) => b.date.compareTo(a.date));
    
    return results;
  }

  final List<QuestionModel> _staticQuestions = [
    // E vs I (IDs 1-20)
    QuestionModel(id: 'q1', text: 'Vous êtes dynamique.', dimension: 'E'),
    QuestionModel(id: 'q2', text: 'Vous aimez parler.', dimension: 'E'),
    QuestionModel(id: 'q3', text: 'Vous pensez à voix haute.', dimension: 'E'),
    QuestionModel(id: 'q4', text: 'Vous agissez, puis pensez.', dimension: 'E'),
    QuestionModel(id: 'q5', text: 'Vous n\'aimez pas être seul', dimension: 'E'),
    QuestionModel(id: 'q6', text: 'Vous aimez établir de nouveaux contacts.', dimension: 'E'),
    QuestionModel(id: 'q7', text: 'Vous préférez parler plutôt qu\'écrire.', dimension: 'E'),
    QuestionModel(id: 'q8', text: 'Vous pouvez facilement être distrait', dimension: 'E'),
    QuestionModel(id: 'q9', text: 'Vous aimez faire plusieurs choses à la fois', dimension: 'E'),
    QuestionModel(id: 'q10', text: 'Vous avez parfois un discours changeant', dimension: 'E'),
    QuestionModel(id: 'q11', text: 'Vous êtes calme', dimension: 'I'),
    QuestionModel(id: 'q12', text: 'Vous aimez écouter', dimension: 'I'),
    QuestionModel(id: 'q13', text: 'Vous réfléchissez posément', dimension: 'I'),
    QuestionModel(id: 'q14', text: 'Vous pensez, puis agissez', dimension: 'I'),
    QuestionModel(id: 'q15', text: 'Vous vous sentez bien quand vous êtes seul', dimension: 'I'),
    QuestionModel(id: 'q16', text: 'Vous aimez approfondir vos contacts', dimension: 'I'),
    QuestionModel(id: 'q17', text: 'Vous êtes considéré comme plutôt secret et réservé', dimension: 'I'),
    QuestionModel(id: 'q18', text: 'Vous possédez une bonne capacité de concentration', dimension: 'I'),
    QuestionModel(id: 'q19', text: 'Vous préférez vous concentrer sur une chose à la fois', dimension: 'I'),
    QuestionModel(id: 'q20', text: 'Vous êtes indépendant', dimension: 'I'),

    // S vs N (IDs 21-40)
    QuestionModel(id: 'q21', text: 'Vous vous attachez aux faits et aux détails', dimension: 'S'),
    QuestionModel(id: 'q22', text: 'Vous aimez les choses utiles', dimension: 'S'),
    QuestionModel(id: 'q23', text: 'Vous vivez dans l\'instant présent', dimension: 'S'),
    QuestionModel(id: 'q24', text: 'Vous faites confiance à l\'expérience', dimension: 'S'),
    QuestionModel(id: 'q25', text: 'Vous aimez approfondir vos compétences', dimension: 'S'),
    QuestionModel(id: 'q26', text: 'Vous restez fidèle aux méthodes qui ont fait leurs preuves', dimension: 'S'),
    QuestionModel(id: 'q27', text: 'Vous préférez les instructions étape par étape', dimension: 'S'),
    QuestionModel(id: 'q28', text: 'Vous êtes pratique', dimension: 'S'),
    QuestionModel(id: 'q29', text: 'Vous aimez ce qui est concret, réel, directement observable', dimension: 'S'),
    QuestionModel(id: 'q30', text: 'Vous êtes réaliste : vous voyez ce qui existe', dimension: 'S'),
    QuestionModel(id: 'q31', text: 'Vous vous intéressez aux idées', dimension: 'N'),
    QuestionModel(id: 'q32', text: 'Vous remarquez tout ce qui est nouveau ou différent', dimension: 'N'),
    QuestionModel(id: 'q33', text: 'Vous pensez aux implications futures', dimension: 'N'),
    QuestionModel(id: 'q34', text: 'Vous suivez votre instinct', dimension: 'N'),
    QuestionModel(id: 'q35', text: 'Vous aimez apprendre de nouvelles compétences', dimension: 'N'),
    QuestionModel(id: 'q36', text: 'Vous n\'aimez pas la routine', dimension: 'N'),
    QuestionModel(id: 'q37', text: 'Vous cherchez à comprendre', dimension: 'N'),
    QuestionModel(id: 'q38', text: 'Vous êtes théorique', dimension: 'N'),
    QuestionModel(id: 'q39', text: 'Vous êtes attirés par les idées originales', dimension: 'N'),
    QuestionModel(id: 'q40', text: 'Vous êtes imaginatifs : vous voyez les possibilités.', dimension: 'N'),

    // T vs F (IDs 41-60)
    QuestionModel(id: 'q41', text: 'Vous vous efforcez d\'être objectif dans vos décisions', dimension: 'T'),
    QuestionModel(id: 'q42', text: 'Vous apparaissez calme et réservé', dimension: 'T'),
    QuestionModel(id: 'q43', text: 'Vous avez le sens aigu de la justice', dimension: 'T'),
    QuestionModel(id: 'q44', text: 'Vous vous impliquez peu, vous prenez de la distance', dimension: 'T'),
    QuestionModel(id: 'q45', text: 'Vous êtes critique (vous remarquez vite les failles et les défauts)', dimension: 'T'),
    QuestionModel(id: 'q46', text: 'Vous aimez argumenter pour le plaisir', dimension: 'T'),
    QuestionModel(id: 'q47', text: 'Vous êtes franc et direct', dimension: 'T'),
    QuestionModel(id: 'q48', text: 'Vous êtes motivé par vos projets', dimension: 'T'),
    QuestionModel(id: 'q49', text: 'Vous aimez vous placer en observateur', dimension: 'T'),
    QuestionModel(id: 'q50', text: 'Vous êtes sensible à la logique', dimension: 'T'),
    QuestionModel(id: 'q51', text: 'Vous fondez vos décisions sur vos valeurs et vos sentiments', dimension: 'F'),
    QuestionModel(id: 'q52', text: 'Vous êtes sociable et amical', dimension: 'F'),
    QuestionModel(id: 'q53', text: 'Vous avez tendance à la clémence', dimension: 'F'),
    QuestionModel(id: 'q54', text: 'Vous prenez les choses à coeur', dimension: 'F'),
    QuestionModel(id: 'q55', text: 'Vous tentez de faire plaisir (prompt à faire des compliments)', dimension: 'F'),
    QuestionModel(id: 'q56', text: 'Vous évitez la discussion et le conflit', dimension: 'F'),
    QuestionModel(id: 'q57', text: 'Vous êtes diplomate et faite preuve de tact', dimension: 'F'),
    QuestionModel(id: 'q58', text: 'Vous êtes motivé par l\'estime des autes', dimension: 'F'),
    QuestionModel(id: 'q59', text: 'Vous êtes sensible (facilement blessé)', dimension: 'F'),
    QuestionModel(id: 'q60', text: 'Vous faites confiance à vos impressions', dimension: 'F'),

    // J vs P (IDs 61-80)
    QuestionModel(id: 'q61', text: 'Vous aimez organiser et planifier', dimension: 'J'),
    QuestionModel(id: 'q62', text: 'Vous êtes sérieux et conventionnel', dimension: 'J'),
    QuestionModel(id: 'q63', text: 'Vous suivez votre calendrier et êtes parfaitement pontuel', dimension: 'J'),
    QuestionModel(id: 'q64', text: 'Vous aimez terminer vos projets', dimension: 'J'),
    QuestionModel(id: 'q65', text: 'Vous travaillez d\'abord, vous vous amusez ensuite', dimension: 'J'),
    QuestionModel(id: 'q66', text: 'Vous n\'aimez pas le stress de dernière minute', dimension: 'J'),
    QuestionModel(id: 'q67', text: 'Vous ne discutez pas les règles', dimension: 'J'),
    QuestionModel(id: 'q68', text: 'Vous cherchez à maitriser', dimension: 'J'),
    QuestionModel(id: 'q69', text: 'Vous êtes à l\'aise au sein de structures bien définies', dimension: 'J'),
    QuestionModel(id: 'q70', text: 'Vous n\'aimez pas le provisoir, l\'incertain', dimension: 'J'),
    QuestionModel(id: 'q71', text: 'Vous aimez vivre de façon flexible', dimension: 'P'),
    QuestionModel(id: 'q72', text: 'Vous êtes ludique et non-conventionnel', dimension: 'P'),
    QuestionModel(id: 'q73', text: 'Vous n\'avez ni l\'heure, ni délais', dimension: 'P'),
    QuestionModel(id: 'q74', text: 'Vous aimez démarrer des projets', dimension: 'P'),
    QuestionModel(id: 'q75', text: 'Vous vous amusez d\'abord, et vous travaillez ensuite', dimension: 'P'),
    QuestionModel(id: 'q76', text: 'Vous rechignez à vous engager', dimension: 'P'),
    QuestionModel(id: 'q77', text: 'Vous discutez les règles', dimension: 'P'),
    QuestionModel(id: 'q78', text: 'Vous cherchez à comprendre', dimension: 'P'),
    QuestionModel(id: 'q79', text: 'Vous aimez conserver votre liberté d\'action', dimension: 'P'),
    QuestionModel(id: 'q80', text: 'Vous restez ouvert, aimez vivre des expériences, vous adapter', dimension: 'P'),
  ];
}
