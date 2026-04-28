import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/traitement_model.dart';
import '../../services/firestore_service.dart';

class TraitementsScreen extends StatelessWidget {
  final String idCompte;
  final _service = FirestoreService();
  final _fmt = DateFormat('dd/MM/yyyy');

  TraitementsScreen({super.key, required this.idCompte});

  Future<void> _confirmerFin(BuildContext context, Traitement t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Fin de traitement'),
        content: Text(
            'Terminer le traitement n°${t.numTraitement} commencé le ${_fmt.format(t.dateDebut)} ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red[700]),
            child: const Text('Terminer'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await _service.terminerTraitement(idCompte, t.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Traitement n°${t.numTraitement} terminé'),
            backgroundColor: Colors.green[700],
          ),
        );
      }
    }
  }

  Widget _buildCard(BuildContext context, Traitement t) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: t.estEnCours ? Colors.teal : Colors.grey[300]!,
          width: t.estEnCours ? 1.5 : 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Traitement n°${t.numTraitement}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Chip(
                  label: Text(
                    t.estEnCours ? 'En cours' : 'Terminé',
                    style: TextStyle(
                      color: t.estEnCours ? Colors.teal[800] : Colors.grey[700],
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  backgroundColor: t.estEnCours ? Colors.teal[50] : Colors.grey[100],
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text('Début : ${_fmt.format(t.dateDebut)}'),
            ]),
            if (t.dateFin != null) ...[
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.event_available, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Fin : ${_fmt.format(t.dateFin!)}'),
              ]),
            ],
            const Divider(height: 20),
            const Text('Médicaments :', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            ...t.medicaments.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.medication, size: 16, color: Colors.blueGrey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(color: Colors.black87, fontSize: 13),
                            children: [
                              TextSpan(
                                  text: m.nomMedicament,
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                              TextSpan(text: '  –  ${m.posologie}'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
            if (t.estEnCours) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmerFin(context, t),
                  icon: const Icon(Icons.stop_circle_outlined, color: Colors.red),
                  label: const Text('Indiquer la fin de suivi',
                      style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes traitements'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Traitement>>(
        stream: _service.getTraitementsPatient(idCompte),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final traitements = snapshot.data ?? [];
          if (traitements.isEmpty) {
            return const Center(child: Text('Aucun traitement enregistré'));
          }
          final enCours = traitements.where((t) => t.estEnCours).toList();
          final termines = traitements.where((t) => !t.estEnCours).toList();
          return ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 24),
            children: [
              if (enCours.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text('EN COURS',
                      style: TextStyle(
                          color: Colors.teal, fontWeight: FontWeight.bold,
                          fontSize: 12, letterSpacing: 1.2)),
                ),
                ...enCours.map((t) => _buildCard(context, t)),
              ],
              if (termines.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text('TERMINÉS (${termines.length})',
                      style: TextStyle(
                          color: Colors.grey[600], fontWeight: FontWeight.bold,
                          fontSize: 12, letterSpacing: 1.2)),
                ),
                ...termines.map((t) => _buildCard(context, t)),
              ],
            ],
          );
        },
      ),
    );
  }
}