import 'package:cloud_firestore/cloud_firestore.dart';

class Compte {
  final String id;
  final String nomUser;
  final String prenomUser;
  final String emailUser;
  final String role;

  Compte({
    required this.id,
    required this.nomUser,
    required this.prenomUser,
    required this.emailUser,
    required this.role,
  });

  String get nomComplet => '$prenomUser $nomUser';
  bool get estPatient => role == 'Patient';
  bool get estMedecin => role == 'Medecin';

  factory Compte.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Compte(
      id: doc.id,
      nomUser: data['nomUser'] ?? '',
      prenomUser: data['prenomUser'] ?? '',
      emailUser: data['emailUser'] ?? '',
      role: data['role'] ?? 'Patient',
    );
  }
}

class AlimentRepas {
  final String libelleAliment;
  final String categorieAliment;

  AlimentRepas({required this.libelleAliment, required this.categorieAliment});

  factory AlimentRepas.fromMap(Map<String, dynamic> map) {
    return AlimentRepas(
      libelleAliment: map['libelleAliment'] ?? '',
      categorieAliment: map['categorieAliment'] ?? '',
    );
  }
}

class Passage {
  final String id;
  final int numPassage;
  final int dureePassage;
  final DateTime dateHeureDebut;
  final String traitementComplementaire;
  final String volume;
  final String consistanceDebut;
  final String consistanceFin;
  final List<String> medicaments;

  Passage({
    required this.id,
    required this.numPassage,
    required this.dureePassage,
    required this.dateHeureDebut,
    required this.traitementComplementaire,
    required this.volume,
    required this.consistanceDebut,
    required this.consistanceFin,
    required this.medicaments,
  });

  factory Passage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Passage(
      id: doc.id,
      numPassage: data['numPassage'] ?? 0,
      dureePassage: data['dureePassage'] ?? 0,
      dateHeureDebut: (data['dateHeureDebut'] as Timestamp).toDate(),
      traitementComplementaire: data['traitementComplementaire'] ?? '',
      volume: data['volume'] ?? '',
      consistanceDebut: data['consistanceDebut'] ?? '',
      consistanceFin: data['consistanceFin'] ?? '',
      medicaments: List<String>.from(
        (data['medicaments'] as List<dynamic>? ?? [])
            .map((m) => (m as Map<String, dynamic>)['nomMedoc'] ?? ''),
      ),
    );
  }
}

class Repas {
  final String id;
  final int numRepas;
  final DateTime dateRepas;
  final String typeRepas;
  final List<AlimentRepas> aliments;

  Repas({
    required this.id,
    required this.numRepas,
    required this.dateRepas,
    required this.typeRepas,
    required this.aliments,
  });

  factory Repas.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Repas(
      id: doc.id,
      numRepas: data['numRepas'] ?? 0,
      dateRepas: (data['dateRepas'] as Timestamp).toDate(),
      typeRepas: data['typeRepas'] ?? '',
      aliments: (data['aliments'] as List<dynamic>? ?? [])
          .map((a) => AlimentRepas.fromMap(a as Map<String, dynamic>))
          .toList(),
    );
  }
}