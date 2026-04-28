import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/compte_model.dart';
import '../../models/traitement_model.dart';
import '../../services/firestore_service.dart';

class PatientDetailScreen extends StatefulWidget {
  final String idPatient;
  const PatientDetailScreen({super.key, required this.idPatient});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  final _service = FirestoreService();
  final _fmt = DateFormat('dd/MM/yyyy');
  final _fmtDt = DateFormat('dd/MM/yyyy HH:mm');

  late TabController _tabController;
  Compte? _patient;
  List<Traitement> _traitements = [];
  List<Passage> _passages = [];
  List<Repas> _repas = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _charger();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _charger() async {
    final results = await Future.wait([
      _service.getCompteById(widget.idPatient),
      _service.getTraitementsOnce(widget.idPatient),
      _service.getPassagesOnce(widget.idPatient),
      _service.getRepasOnce(widget.idPatient),
    ]);
    setState(() {
      _patient = results[0] as Compte?;
      _traitements = results[1] as List<Traitement>;
      _passages = results[2] as List<Passage>;
      _repas = results[3] as List<Repas>;
      _loading = false;
    });
  }

  Widget _empty(String msg, IconData icon) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 60, color: Colors.grey[300]),
      const SizedBox(height: 16),
      Text(msg, style: TextStyle(color: Colors.grey[500])),
    ]),
  );

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 140,
          child: Text('$label :', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
    ]),
  );

  Widget _traitTab() {
    if (_traitements.isEmpty) return _empty('Aucun traitement', Icons.medical_services_outlined);
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _traitements.length,
      itemBuilder: (_, i) {
        final t = _traitements[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ExpansionTile(
            leading: Icon(t.estEnCours ? Icons.play_circle : Icons.check_circle,
                color: t.estEnCours ? Colors.teal : Colors.grey),
            title: Text('Traitement n°${t.numTraitement}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(t.estEnCours
                ? 'En cours depuis le ${_fmt.format(t.dateDebut)}'
                : 'Du ${_fmt.format(t.dateDebut)} au ${_fmt.format(t.dateFin!)}'),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Médicaments :', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    ...t.medicaments.map((m) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.medication, size: 18, color: Colors.blueGrey),
                          title: Text(m.nomMedicament),
                          subtitle: Text(m.posologie),
                        )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _passTab() {
    if (_passages.isEmpty) return _empty('Aucun passage', Icons.wc);
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _passages.length,
      itemBuilder: (_, i) {
        final p = _passages[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Passage n°${p.numPassage}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text('${p.dureePassage} min',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ]),
              const SizedBox(height: 4),
              Text(_fmtDt.format(p.dateHeureDebut),
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const Divider(height: 16),
              _infoRow('Volume', p.volume),
              _infoRow('Consistance début', p.consistanceDebut),
              _infoRow('Consistance fin', p.consistanceFin),
              if (p.traitementComplementaire.isNotEmpty)
                _infoRow('Traitement complémentaire', p.traitementComplementaire),
              if (p.medicaments.isNotEmpty)
                _infoRow('Médicaments pris', p.medicaments.join(', ')),
            ]),
          ),
        );
      },
    );
  }

  Widget _repasTab() {
    if (_repas.isEmpty) return _empty('Aucun repas', Icons.restaurant);
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _repas.length,
      itemBuilder: (_, i) {
        final r = _repas[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ExpansionTile(
            leading: const Icon(Icons.restaurant_menu, color: Colors.orange),
            title: Text(r.typeRepas, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(_fmt.format(r.dateRepas)),
            children: r.aliments.map((a) => ListTile(
                  dense: true,
                  title: Text(a.libelleAliment.isEmpty ? '(non précisé)' : a.libelleAliment),
                  subtitle: Text(a.categorieAliment),
                )).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_patient == null) return const Scaffold(body: Center(child: Text('Patient introuvable')));

    return Scaffold(
      appBar: AppBar(
        title: Text(_patient!.nomComplet),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.indigo[200],
          tabs: [
            Tab(text: 'Traitements (${_traitements.length})', icon: const Icon(Icons.medical_services, size: 18)),
            Tab(text: 'Passages (${_passages.length})', icon: const Icon(Icons.wc, size: 18)),
            Tab(text: 'Repas (${_repas.length})', icon: const Icon(Icons.restaurant, size: 18)),
          ],
        ),
      ),
      body: Column(children: [
        Container(
          color: Colors.indigo[50],
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.indigo[200],
              child: Text(_patient!.prenomUser[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_patient!.emailUser,
                  style: const TextStyle(color: Colors.black54, fontSize: 13)),
              Text(
                '${_traitements.where((t) => t.estEnCours).length} traitement(s) actif(s)',
                style: TextStyle(color: Colors.teal[700], fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ]),
          ]),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [_traitTab(), _passTab(), _repasTab()],
          ),
        ),
      ]),
    );
  }
}