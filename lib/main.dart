import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const bg = Color(0xFF111214);
const card = Color(0xFF1A1C20);
const gold = Color(0xFFC8A96A);

void main() => runApp(MaterialApp(
  title: 'Archi-Prompt IA',
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(primary: gold, surface: card),
    useMaterial3: true,
  ),
  home: const PromptPage(),
));

const jobs = {
  'Architecte': [
    ['Architectural exterior visualization'],
    ['contemporary cantilevered villa', 'imposing monolithic modern block', 'tropical courtyard pavilion'],
    ['minimalist tropical modernism', 'sculptural brutalism', 'biophilic contemporary'],
    ['raw concrete, dark anthracite metal and dark stone', 'board-formed concrete and teak', 'terracotta brise-soleil and glass'],
  ],
  'Intérieur': [
    ['Interior design photography'],
    ['double-height living room', 'executive studio suite', 'boutique hotel lobby'],
    ['japandi warm minimalism', 'quiet architectural luxury', 'organic dark modern'],
    ['fluted oak and travertine', 'honed marble and brushed brass', 'limewash plaster and microcement'],
  ],
  'Ingénieur BTP': [
    ['Civil engineering technical visualization'],
    ['long-span cantilevered concrete beam', 'cable-stayed bridge', 'steel truss hall'],
    ['clean engineering render', 'active construction site', 'structural axonometric cutaway'],
    ['prestressed concrete girders', 'anthracite steel I-beams and bolts', 'reinforced concrete formwork'],
  ],
  'Paysagiste': [
    ['Landscape architecture photography'],
    ['courtyard garden with dark lap pool', 'shaded urban plaza', 'rooftop terrace garden'],
    ['lush tropical landscape', 'ecological naturalistic planting', 'zen mineral and water garden'],
    ['basalt stones and palms', 'permeable gravel and timber deck', 'dark stone walls and reflecting pond'],
  ],
};

const lights = ['accented nocturnal architectural lighting', 'golden hour warm sunlight', 'blue hour twilight', 'soft overcast daylight'];
const cams = ['close-up entrance architectural view', 'eye-level 24mm tilt-shift', 'three-quarter hero perspective', 'elevated drone view'];
const ratios = ['16:9', '4:3', '4:5', '1:1'];

class PromptPage extends StatefulWidget {
  const PromptPage({super.key});
  @override
  State<PromptPage> createState() => _PromptPageState();
}

class _PromptPageState extends State<PromptPage> {
  String job = 'Architecte';
  int sub = 0, sty = 0, mat = 0;
  String light = lights[0], cam = cams[0], ratio = ratios[0];
  bool surreal = true, sketch = false;
  final note = TextEditingController();

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  String buildPrompt() {
    final d = jobs[job]!;
    final extra = note.text.trim();
    return [
      if (surreal) 'Surrealist architectural rendering engine, dreamlike atmospheric gravity and monumental poise',
      '${d[0][0]} of ${d[1][sub]}',
      '${d[2][sty]} style',
      'featuring ${d[3][mat]}',
      if (surreal) 'dramatic projecting cantilever beam, lush vertical vegetation integration',
      light,
      cam,
      if (extra.isNotEmpty) extra,
      if (sketch) 'strictly preserve original sketch geometry and camera view',
      'ultra-detailed textures, balanced exposure --ar $ratio',
    ].join(', ');
  }

  Widget pick(String label, List<String> items, String val, ValueChanged<String> onCh) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        initialValue: val,
        isExpanded: true,
        dropdownColor: card,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: card,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Colors.white12)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: gold)),
        ),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) { if (v != null) setState(() => onCh(v)); },
      ),
    );

  @override
  Widget build(BuildContext context) {
    final d = jobs[job]!;
    final prompt = buildPrompt();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: const Text('ARCHI-PROMPT STUDIO', style: TextStyle(letterSpacing: 2, fontSize: 15, fontWeight: FontWeight.w600, color: gold)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: gold.withValues(alpha: 0.35), height: 1)),
      ),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Wrap(spacing: 6, runSpacing: 6, children: jobs.keys.map((k) => ChoiceChip(
          label: Text(k),
          selected: job == k,
          selectedColor: gold,
          labelStyle: TextStyle(color: job == k ? bg : Colors.white70, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          onSelected: (_) => setState(() { job = k; sub = 0; sty = 0; mat = 0; }),
        )).toList()),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(color: card, border: Border.all(color: gold.withValues(alpha: 0.5)), borderRadius: BorderRadius.circular(4)),
          child: SwitchListTile(
            title: const Text('Moteur surréaliste', style: TextStyle(color: gold, fontWeight: FontWeight.w600)),
            subtitle: const Text('Poutre saillante, végétal intégré, ambiance onirique', style: TextStyle(fontSize: 12, color: Colors.white60)),
            activeThumbColor: gold,
            value: surreal,
            onChanged: (v) => setState(() => surreal = v),
          ),
        ),
        const SizedBox(height: 12),
        pick('Sujet / Ouvrage', d[1], d[1][sub], (v) => sub = d[1].indexOf(v)),
        pick('Style', d[2], d[2][sty], (v) => sty = d[2].indexOf(v)),
        pick('Matériaux', d[3], d[3][mat], (v) => mat = d[3].indexOf(v)),
        pick('Éclairage', lights, light, (v) => light = v),
        pick('Caméra', cams, cam, (v) => cam = v),
        TextField(
          controller: note,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Détail libre',
            filled: true,
            fillColor: card,
            suffixIcon: note.text.isEmpty ? null : IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(note.clear)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Colors.white12)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: gold)),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Respecter mon esquisse / 3D'),
          activeThumbColor: gold,
          value: sketch,
          onChanged: (v) => setState(() => sketch = v),
        ),
        Wrap(spacing: 6, children: ratios.map((r) => ChoiceChip(
          label: Text(r),
          selected: ratio == r,
          selectedColor: gold,
          labelStyle: TextStyle(color: ratio == r ? bg : Colors.white70),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          onSelected: (_) => setState(() => ratio = r),
        )).toList()),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: card, border: Border.all(color: gold.withValues(alpha: 0.45)), borderRadius: BorderRadius.circular(4)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('PROMPT GÉNÉRÉ', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SelectableText(prompt, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: prompt));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt copié')));
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('COPIER LE PROMPT', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1)),
            ),
          ]),
        ),
      ]),
    );
  }
}
