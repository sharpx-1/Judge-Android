import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const pageColor = Color(0xFF1B1210);
const surfaceColor = Color(0xFF2A1B17);
const textColor = Color(0xFFF6EBDD);
const accentColor = Color(0xFFFF4B3A);
const goldColor = Color(0xFFE8B84A);

void main() => runApp(const JudgeApp());

class Penalty {
  Penalty({required this.name, required this.category, required this.value, required this.order});
  String name;
  String category;
  double value;
  int order;
  Map<String, dynamic> toJson() => {'name': name, 'category': category, 'value': value, 'order': order};
  factory Penalty.fromJson(Map<String, dynamic> j) => Penalty(
    name: j['name'] as String,
    category: j['category'] as String,
    value: (j['value'] as num).toDouble(),
    order: (j['order'] as num).toInt(),
  );
}

final starterPenalties = <Penalty>[
  Penalty(name: 'Ελαφρύ ξέχασμα με στιγμιαία παύση', category: 'Να ξεχάσει', value: .1, order: 0),
  Penalty(name: 'Η φούντα ή το μαντήλι των όπλων πέφτει', category: 'Διακόσμηση & κουστούμι', value: .1, order: 1),
  Penalty(name: 'Ξεκούμπωμα στολής ή η ζώνη πέφτει', category: 'Διακόσμηση & κουστούμι', value: .1, order: 2),
  Penalty(name: 'Βγαίνει το παπούτσι', category: 'Διακόσμηση & κουστούμι', value: .1, order: 3),
  Penalty(name: 'Μπλέξιμο όπλου με σώμα στιγμιαία', category: 'Όπλα & σώμα', value: .1, order: 4),
  Penalty(name: 'Το όπλο αγγίζει το πάτωμα στιγμιαία', category: 'Όπλα & σώμα', value: .1, order: 5),
  Penalty(name: 'Στιγμιαία απώλεια λαβής όπλου', category: 'Όπλα & σώμα', value: .1, order: 6),
  Penalty(name: 'Παραμόρφωμα όπλου', category: 'Όπλα & σώμα', value: .2, order: 7),
  Penalty(name: 'Μεγάλη απώλεια λαβής όπλου', category: 'Όπλα & σώμα', value: .2, order: 8),
  Penalty(name: 'Προφανές άγγιγμα όπλου στο πάτωμα', category: 'Όπλα & σώμα', value: .2, order: 9),
  Penalty(name: 'Προφανές μπλέξιμο όπλου με σώμα', category: 'Όπλα & σώμα', value: .2, order: 10),
  Penalty(name: 'Το όπλο σπάει', category: 'Όπλα & σώμα', value: .3, order: 11),
  Penalty(name: 'Το όπλο πέφτει στο πάτωμα', category: 'Όπλα & σώμα', value: .3, order: 12),
  Penalty(name: 'Μέρος του σώματος έξω από τον χώρο', category: 'Έξω από τον χώρο', value: .1, order: 13),
  Penalty(name: 'Ολόκληρο το σώμα έξω από τον χώρο', category: 'Έξω από τον χώρο', value: .2, order: 14),
  Penalty(name: 'Αστάθεια, ταλάντευση ή αναπήδηση', category: 'Χάσιμο ισορροπίας', value: .1, order: 15),
  Penalty(name: 'Διαδοχική και πρόσθετη στήριξη σε μια κίνηση', category: 'Χάσιμο ισορροπίας', value: .2, order: 16),
  Penalty(name: 'Προφανής πρόσθετη στήριξη με χέρι, αγκώνα ή όπλο', category: 'Χάσιμο ισορροπίας', value: .2, order: 17),
  Penalty(name: 'Πτώση (πάτωμα με αγκώνα, ώμο, κεφάλι, κορμό ή γλουτό)', category: 'Χάσιμο ισορροπίας', value: .3, order: 18),
  Penalty(name: 'Εκτός στόχου χτύπημα', category: 'Προσχεδιασμένη μάχη', value: .1, order: 19),
  Penalty(name: 'Αποτυχημένη επίθεση ή άμυνα', category: 'Προσχεδιασμένη μάχη', value: .2, order: 20),
  Penalty(name: 'Λανθασμένη επίθεση ή άμυνα', category: 'Προσχεδιασμένη μάχη', value: .3, order: 21),
];

String points(double value) => value.toStringAsFixed(value == value.roundToDouble() ? 1 : 2).replaceAll('.', ',');

class JudgeApp extends StatelessWidget {
  const JudgeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Judge',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: pageColor,
      colorScheme: const ColorScheme.dark(primary: accentColor, surface: surfaceColor, onSurface: textColor),
      appBarTheme: const AppBarTheme(backgroundColor: pageColor, foregroundColor: textColor, centerTitle: true),
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    ),
    home: const ScoringPage(),
  );
}

class ScoringPage extends StatefulWidget {
  const ScoringPage({super.key});
  @override
  State<ScoringPage> createState() => _ScoringPageState();
}

class _ScoringPageState extends State<ScoringPage> {
  List<Penalty> penalties = [];
  final Map<int, int> counts = {};
  final List<int> history = [];
  String athlete = '';
  bool loaded = false;

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('judge_penalties_v1');
    setState(() {
      penalties = raw == null ? starterPenalties.map((p) => Penalty(name: p.name, category: p.category, value: p.value, order: p.order)).toList() : (jsonDecode(raw) as List).map((e) => Penalty.fromJson(Map<String, dynamic>.from(e))).toList();
      penalties.sort((a,b) => a.order.compareTo(b.order));
      loaded = true;
    });
  }
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('judge_penalties_v1', jsonEncode(penalties.map((p) => p.toJson()).toList()));
  }
  int _id(Penalty p) => identityHashCode(p);
  int count(Penalty p) => counts[_id(p)] ?? 0;
  double get total => penalties.fold(0, (sum, p) => sum + count(p) * p.value);
  void tap(Penalty p) => setState(() { counts[_id(p)] = count(p) + 1; history.add(_id(p)); });
  void removeOne(Penalty p) => setState(() { final i = history.lastIndexOf(_id(p)); if (i >= 0) { history.removeAt(i); counts[_id(p)] = (count(p) - 1).clamp(0, 99999); } });
  void undo() => setState(() { if (history.isNotEmpty) { final id = history.removeLast(); counts[id] = ((counts[id] ?? 1) - 1).clamp(0, 99999); } });
  List<String> get categories => penalties.map((p) => p.category).toSet().toList();

  @override
  Widget build(BuildContext context) {
    if (!loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(
        title: Text(athlete.isEmpty ? 'Πίνακας Κριτή' : athlete, style: const TextStyle(fontSize: 17)),
        leading: IconButton(tooltip: 'Αναίρεση τελευταίας ποινής', onPressed: history.isEmpty ? null : undo, icon: const Icon(Icons.undo)),
        actions: [PopupMenuButton<String>(onSelected: (v) async {
          if (v == 'athlete') await _newAthlete();
          if (v == 'edit') { await Navigator.push(context, MaterialPageRoute(builder: (_) => PenaltyEditor(penalties: penalties, onSave: _save))); setState(() {}); }
        }, itemBuilder: (_) => const [PopupMenuItem(value: 'athlete', child: Text('Νέος αθλητής')), PopupMenuItem(value: 'edit', child: Text('Επεξεργασία ποινών'))])],
      ),
      body: Column(children: [
        Container(color: surfaceColor, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6), child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('ΕΚΠΤΩΣΗ', style: TextStyle(fontSize: 10, letterSpacing: 2)), Text('−${points(total)}', style: const TextStyle(color: accentColor, fontSize: 27, fontWeight: FontWeight.w900))]),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [const Text('ΠΟΙΝΕΣ', style: TextStyle(fontSize: 10, letterSpacing: 2)), Text('${history.length}', style: const TextStyle(color: goldColor, fontSize: 23, fontWeight: FontWeight.w900))]),
        ])),
        Expanded(child: penalties.isEmpty ? const Center(child: Text('Καμία ποινή. Πρόσθεσε ποινές από το μενού.')) : LayoutBuilder(builder: (context, constraints) {
          final landscape = constraints.maxWidth > constraints.maxHeight;
          final cols = landscape ? 3 : 2;
          final groups = List.generate(cols, (_) => <String>[]);
          final weights = List.filled(cols, 0);
          for (final cat in categories) { var target = 0; for (var i=1;i<cols;i++) { if (weights[i] < weights[target]) target=i; } groups[target].add(cat); weights[target] += penalties.where((p) => p.category == cat).length; }
          final compact = constraints.maxWidth < 600 || constraints.maxHeight < 500;
          return Padding(padding: EdgeInsets.all(compact ? 5 : 10), child: SizedBox(height: constraints.maxHeight - (compact ? 10 : 20), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var c=0;c<groups.length;c++) Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: compact ? 3 : 7), child: Column(children: [
              for (final cat in groups[c]) ...[
                Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(top: 2, bottom: 3), child: Text(cat.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: goldColor, fontSize: compact ? 9 : 11, fontWeight: FontWeight.w900, letterSpacing: 1)))),
                for (final p in penalties.where((p) => p.category == cat)) Expanded(child: Padding(padding: EdgeInsets.only(bottom: compact ? 3 : 5), child: _PenaltyTile(penalty: p, count: count(p), compact: compact, onTap: () => tap(p), onRemove: () => removeOne(p)))),
              ],
            ]))),
          ])));
        })),
        SafeArea(
  top: false,
  child: Padding(
    padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
    child: SizedBox(
      width: double.infinity,
      height: 42,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _showResult,
        icon: const Icon(Icons.verified),
        label: const Text(
          'ΤΕΛΟΣ',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
      ),
    ),
  ),
),
      ]),
    );
  }

  Future<void> _newAthlete() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('Νέος αθλητής'), content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Όνομα αθλητή (προαιρετικό)')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ακύρωση')), ElevatedButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Έναρξη'))]));
    if (name != null) setState(() { athlete = name; counts.clear(); history.clear(); });
  }
  void _showResult() => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => ResultPage(
      athlete: athlete,
      total: total,
      historyCount: history.length,
      penalties: penalties,
      counts: {
        for (final p in penalties) p.name: count(p),
      },
      onNextAthlete: () {
        setState(() {
          counts.clear();
          history.clear();
          athlete = '';
        });
      },
    ),
  ),
).then((_) => setState(() {}));
}

class _PenaltyTile extends StatelessWidget {
  const _PenaltyTile({required this.penalty, required this.count, required this.compact, required this.onTap, required this.onRemove});
  final Penalty penalty; final int count; final bool compact; final VoidCallback onTap; final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) => Material(color: surfaceColor, borderRadius: BorderRadius.circular(10), child: InkWell(borderRadius: BorderRadius.circular(10), onTap: onTap, onLongPress: count > 0 ? onRemove : null, child: Container(padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 10, vertical: 3), decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: count > 0 ? accentColor : textColor.withOpacity(.08), width: count > 0 ? 2 : 1)), child: Row(children: [
    Text('−${points(penalty.value)}', style: TextStyle(color: accentColor, fontWeight: FontWeight.w900, fontSize: compact ? 11 : 17)),
    SizedBox(width: compact ? 4 : 8),
    Expanded(child: Text(penalty.name, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: textColor, fontSize: compact ? 9 : 13, fontWeight: FontWeight.w600, height: 1.05))),
    if (count > 0) Container(margin: const EdgeInsets.only(left: 3), padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: goldColor, shape: BoxShape.circle), child: Text('$count', style: const TextStyle(color: pageColor, fontWeight: FontWeight.bold, fontSize: 10))),
  ]))));
}

class PenaltyEditor extends StatefulWidget {
  const PenaltyEditor({super.key, required this.penalties, required this.onSave});
  final List<Penalty> penalties; final Future<void> Function() onSave;
  @override State<PenaltyEditor> createState() => _PenaltyEditorState();
}
class _PenaltyEditorState extends State<PenaltyEditor> {
  Future<void> edit([Penalty? p]) async {
    final name = TextEditingController(text: p?.name ?? '');
    final cat = TextEditingController(text: p?.category ?? 'Όπλα & σώμα');
    var value = p?.value ?? .1;
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDialog) => AlertDialog(title: Text(p == null ? 'Νέα ποινή' : 'Επεξεργασία ποινής'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText: 'Όνομα')), const SizedBox(height: 10), TextField(controller: cat, decoration: const InputDecoration(labelText: 'Κατηγορία')), const SizedBox(height: 18), Text('Έκπτωση: −${points(value)}'), Slider(value: value, min: .05, max: 2, divisions: 39, label: points(value), onChanged: (v) => setDialog(() => value = v))])), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ακύρωση')), ElevatedButton(onPressed: () { if (name.text.trim().isNotEmpty) Navigator.pop(ctx, {'name': name.text.trim(), 'category': cat.text.trim().isEmpty ? 'Άλλο' : cat.text.trim(), 'value': value}); }, child: const Text('Αποθήκευση'))])));
    if (result == null) return;
    setState(() { if (p == null) { widget.penalties.add(Penalty(name: result['name'], category: result['category'], value: value, order: widget.penalties.length)); } else { p.name = result['name']; p.category = result['category']; p.value = value; } });
    await widget.onSave();
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Λίστα ποινών'), leading: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Τέλος')), actions: [IconButton(onPressed: () => edit(), icon: const Icon(Icons.add), tooltip: 'Προσθήκη ποινής')]), body: ListView.builder(itemCount: widget.penalties.length, itemBuilder: (ctx, i) { final p = widget.penalties[i]; return Dismissible(key: ObjectKey(p), direction: DismissDirection.endToStart, background: Container(color: accentColor, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete)), onDismissed: (_) async { setState(() => widget.penalties.remove(p)); await widget.onSave(); }, child: ListTile(title: Text(p.name), subtitle: Text(p.category, style: const TextStyle(color: goldColor)), trailing: Text('−${points(p.value)}', style: const TextStyle(color: accentColor, fontWeight: FontWeight.bold)), onTap: () => edit(p))); }));
}

class ResultPage extends StatelessWidget { 
const ResultPage({
  super.key,
  required this.athlete,
  required this.total,
  required this.historyCount,
  required this.penalties,
  required this.counts,
  required this.onNextAthlete,
});

  final VoidCallback onNextAthlete;
  final String athlete; final double total; final int historyCount; final List<Penalty> penalties; final Map<String, int> counts;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Αποτέλεσμα'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 24),
          Text(
            athlete.isEmpty ? 'ΤΕΛΙΚΗ ΕΚΠΤΩΣΗ' : athlete.toUpperCase(),
            style: const TextStyle(
              color: goldColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border.all(color: accentColor, width: 4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '−${points(total)}',
                  style: const TextStyle(
                    color: accentColor,
                    fontSize: 58,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '$historyCount ${historyCount == 1 ? 'ΠΟΙΝΗ' : 'ΠΟΙΝΕΣ'}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                for (final p in penalties.where(
                  (p) => (counts[p.name] ?? 0) > 0,
                ))
                  ListTile(
                    title: Text(p.name),
                    leading: Text(
                      '${counts[p.name]}×',
                      style: const TextStyle(
                        color: goldColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: Text(
                      '−${points((counts[p.name] ?? 0) * p.value)}',
                      style: const TextStyle(color: accentColor),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Πίσω'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                      ),
                      onPressed: () =>
                          onPressed: () {
                            onNextAthlete();
                            Navigator.pop(context);
                      },
                      child: const Text('ΕΠΟΜΕΝΟΣ ΑΘΛΗΤΗΣ'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
