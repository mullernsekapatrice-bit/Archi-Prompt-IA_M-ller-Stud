import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MaterialApp(
  title: 'Archi-Prompt IA',
  debugShowCheckedModeBanner: false,
  home: PromptPage(),
));

const data = {
  'Architecte': [
    ['contemporary two-story villa', 'mixed-use urban building', 'tropical courtyard house'],
    ['minimalist tropical modernism', 'contemporary brutalism', 'biophilic architecture'],
    ['board-formed concrete and teak', 'limestone and black aluminum', 'terracotta brise-soleil and glass'],
  ],
  'Intérieur': [
    ['double-height living room', 'executive office suite', 'boutique hotel lobby'],
    ['japandi warm minimalism', 'contemporary quiet luxury', 'organic modern'],
    ['fluted oak and travertine', 'honed marble and brushed brass', 'limewash plaster and microcement'],
  ],
  'Ingénieur BTP': [
    ['cable-stayed concrete bridge', 'long-span steel truss hall', 'cantilevered concrete structure'],
    ['clean engineering render', 'active construction site view', 'structural axonometric diagram'],
    ['prestressed concrete girders', 'exposed steel I-beams and bolts', 'reinforced concrete formwork'],
  ],
  'Paysagiste': [
    ['courtyard garden with pool', 'shaded public urban plaza', 'rooftop terrace garden'],
    ['lush tropical landscape', 'ecological naturalistic planting', 'zen mineral and water garden'],
    ['basalt stones and palms', 'permeable gravel and timber deck', 'stone walls and reflecting pond'],
  ],
};

const lights = ['golden hour warm sunlight', 'soft overcast daylight', 'blue hour twilight'];
const cams = ['eye-level 24mm tilt-shift', 'three-quarter perspective', 'elevated drone view'];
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
  bool sketch = false;
  final note = TextEditingController();

  String buildPrompt() {
    final d = data[job]!;
    final extra = note.text.trim();
    return [
      '$job visualization of ${d[0][sub]}',
      '${d[1][sty]} style',
      'with ${d[2][mat]}',
      light,
      cam,
      if (extra.isNotEmpty) extra,
      if (sketch) 'strictly preserve original sketch geometry and camera view',
      'photorealistic, crisp textures --ar $ratio',
    ].join(', ');
  }

  Widget pick(String label, List<String> items, String val, ValueChanged<String> onCh) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        initialValue: val,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) { if (v != null) setState(() => onCh(v)); },
      ),
    );

  @override
  Widget build(BuildContext context) {
    final d = data[job]!;
    final prompt = buildPrompt();
    return Scaffold(
      appBar: AppBar(title: const Text('Archi-Prompt IA')),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Wrap(spacing: 6, children: data.keys.map((k) => ChoiceChip(
          label: Text(k),
          selected: job == k,
          onSelected: (_) => setState(() { job = k; sub = 0; sty = 0; mat = 0; }),
        )).toList()),
        const SizedBox(height: 12),
        pick('Sujet / Ouvrage', d[0], d[0][sub], (v) => sub = d[0].indexOf(v)),
        pick('Style', d[1], d[1][sty], (v) => sty = d[1].indexOf(v)),
        pick('Matériaux', d[2], d[2][mat], (v) => mat = d[2].indexOf(v)),
        pick('Éclairage', lights, light, (v) => light = v),
        pick('Caméra', cams, cam, (v) => cam = v),
        TextField(
          controller: note,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Détail libre', border: OutlineInputBorder()),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Respecter mon esquisse / 3D'),
          value: sketch,
          onChanged: (v) => setState(() => sketch = v),
        ),
        Wrap(spacing: 6, children: ratios.map((r) => ChoiceChip(
          label: Text(r),
          selected: ratio == r,
          onSelected: (_) => setState(() => ratio = r),
        )).toList()),
        const SizedBox(height: 12),
        SelectableText(prompt),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: prompt));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt copié')));
          },
          child: const Text('Copier le prompt'),
        ),
      ]),
    );
  }
}
