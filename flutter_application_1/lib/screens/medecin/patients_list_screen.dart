import 'package:flutter/material.dart';
import '../../models/compte_model.dart';
import '../../services/firestore_service.dart';
import 'patient_detail_screen.dart';

class PatientsListScreen extends StatelessWidget {
  final _service = FirestoreService();

  PatientsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes patients'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Compte>>(
        stream: _service.getAllPatients(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final patients = snapshot.data ?? [];
          if (patients.isEmpty) {
            return const Center(child: Text('Aucun patient trouvé'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: patients.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final p = patients[index];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo[100],
                    child: Text(
                      p.prenomUser.isNotEmpty ? p.prenomUser[0].toUpperCase() : '?',
                      style: TextStyle(color: Colors.indigo[800], fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(p.nomComplet,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(p.emailUser),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => PatientDetailScreen(idPatient: p.id))),
                ),
              );
            },
          );
        },
      ),
    );
  }
}