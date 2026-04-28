import 'package:cloud_firestore/cloud_firestore.dart';

class Medicament {
  final String nomMedicament;
  final String posologie;

  Medicament({required this.nomMedicament, required this.posologie});

  factory Medicament.fromMap(Map<String, dynamic> map) {
    return Medicament(
      nomMedicament: map['nomMedicament'] ?? '',
      posologie: map['posologie'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'nomMedicament': nomMedicament, 'posologie': posologie};
  }
}

class Traitement {
  final String id;
  final int numTraitement;
  final DateTime dateDebut;
  final DateTime? dateFin;
  final List<Medicament> medicaments;

  Traitement({
    required this.id,
    required this.numTraitement,
    required this.dateDebut,
    this.dateFin,
    required this.medicaments,
  });

  bool get estEnCours => dateFin == null;

  factory Traitement.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Traitement(
      id: doc.id,
      numTraitement: data['numTraitement'] ?? 0,
      dateDebut: (data['dateDebut'] as Timestamp).toDate(),
      dateFin: data['dateFin'] != null
          ? (data['dateFin'] as Timestamp).toDate()
          : null,
      medicaments: (data['medicaments'] as List<dynamic>? ?? [])
          .map((m) => Medicament.fromMap(m as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'numTraitement': numTraitement,
      'dateDebut': Timestamp.fromDate(dateDebut),
      'dateFin': dateFin != null ? Timestamp.fromDate(dateFin!) : null,
      'medicaments': medicaments.map((m) => m.toMap()).toList(),
    };
  }
}