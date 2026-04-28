import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/compte_model.dart';
import '../models/traitement_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _comptes => _db.collection('comptes');
  CollectionReference _traitements(String id) => _comptes.doc(id).collection('traitements');
  CollectionReference _passages(String id) => _comptes.doc(id).collection('passages');
  CollectionReference _repas(String id) => _comptes.doc(id).collection('repas');

  Stream<List<Traitement>> getTraitementsPatient(String idCompte) {
    return _traitements(idCompte)
        .orderBy('dateDebut', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => Traitement.fromFirestore(d)).toList());
  }

  Future<void> terminerTraitement(String idCompte, String idTraitement) async {
    await _traitements(idCompte).doc(idTraitement).update({
      'dateFin': Timestamp.fromDate(DateTime.now()),
    });
  }

  Stream<List<Compte>> getAllPatients() {
    return _comptes
        .where('role', isEqualTo: 'Patient')
        .orderBy('nomUser')
        .snapshots()
        .map((s) => s.docs.map((d) => Compte.fromFirestore(d)).toList());
  }

  Future<Compte?> getCompteById(String idCompte) async {
    final doc = await _comptes.doc(idCompte).get();
    if (!doc.exists) return null;
    return Compte.fromFirestore(doc);
  }

  Future<List<Traitement>> getTraitementsOnce(String idCompte) async {
    final s = await _traitements(idCompte).orderBy('dateDebut', descending: true).get();
    return s.docs.map((d) => Traitement.fromFirestore(d)).toList();
  }

  Future<List<Passage>> getPassagesOnce(String idCompte) async {
    final s = await _passages(idCompte).orderBy('dateHeureDebut', descending: true).get();
    return s.docs.map((d) => Passage.fromFirestore(d)).toList();
  }

  Future<List<Repas>> getRepasOnce(String idCompte) async {
    final s = await _repas(idCompte).orderBy('dateRepas', descending: true).get();
    return s.docs.map((d) => Repas.fromFirestore(d)).toList();
  }
}