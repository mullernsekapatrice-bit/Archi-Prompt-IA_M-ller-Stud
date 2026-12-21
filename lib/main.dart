import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const bg = Color(0xFF121212);
const card = Color(0xFF1E1E1E);
const gold = Color(0xFFB58938);

void main() => runApp(MaterialApp(
  title: 'Archi-Prompt IA by P.-Müller',
  debugShowCheckedModeBanner: false,
  theme: ThemeData.dark().copyWith(
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(primary: gold, surface: card),
  ),
  home: const AppRoot(),
));

const launchNames = [
  'Planche & Axes',
  'Coupe & console',
  'Course solaire',
  'Volet brise-soleil',
  'Tampon de visa',
];
const cats = [
  ('Archi', Icons.apartment, 'Architectural exterior visualization'),
  ('Intérieur', Icons.chair_outlined, 'Interior design photography'),
  ('BTP', Icons.construction, 'Civil engineering technical render'),
  ('Paysage', Icons.park_outlined, 'Landscape architecture photography'),
];
const plots = ['Clôturée', 'Angle R+2/R+3', 'En pente'];
const shots = ['Façade jour', 'Jardin', 'Salon', 'Nuit', 'Coupe BTP'];
const styles = ['Surréaliste', 'Béton & Or', 'Nocturne', 'Brutaliste'];
const engines = ['Midjourney', 'Flux', 'ControlNet'];
const ratios = ['9:16', '16:9', '1:1'];
const models = ['Surréaliste v3', 'Surréaliste v2', 'Photoréaliste'];
const resList = ['4K Ultra', '2K Studio', 'HD Rapide'];

(String, String, String) studioBriefNow() {
  final now = DateTime.now();
  final day = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
  final plate = 'PL. ${day.toString().padLeft(3, '0')}';
  final tip = switch (now.hour) {
    >= 5 && < 11 => 'Lumière franche matinale · Contrôle des volumes',
    >= 11 && < 17 => 'Soleil zénithal · Test des brise-soleil et claustras',
    >= 17 && < 19 => 'Heure dorée équatoriale · Façades de présentation',
    _ => 'Ambiance nocturne après averse · Reflets et gorges LED',
  };
  const briefs = [
    'Villa R+2 sur parcelle clôturée avec claustras terre cuite et portail anthracite',
    'Immeuble d’angle R+3 avec double façade ventilée et parking ombragé',
    'Coupe axonométrique BTP : semelles, longrines, poteaux-poutres et dalle',
    'Patio tropical minéral en pierre basaltique avec bassin miroir et bois iroko',
  ];
  return (plate, tip, briefs[day % briefs.length]);
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});
  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  int launchMode = 0;
  int launchNonce = 0;

  void setLaunchMode(int mode, {bool replay = false}) {
    setState(() {
      launchMode = mode;
      if (replay) launchNonce++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final shell = ShellPage(
      launchMode: launchMode,
      onLaunchModeChanged: (m) => setLaunchMode(m),
      onReplayLaunch: () => setLaunchMode(launchMode, replay: true),
    );
    final k = ValueKey('$launchMode-$launchNonce');
    return switch (launchMode) {
      0 => StudioIntroPage(key: k, child: shell),
      1 => ElevationLaunchPage(key: k, child: shell),
      2 => SolarLouversLaunchPage(key: k, child: shell),
      3 => LouverShutterEntry(key: k, child: shell),
      _ => StampVisaLaunch(key: k, child: shell),
    };
  }
}

class ShellPage extends StatefulWidget {
  final int launchMode;
  final ValueChanged<int> onLaunchModeChanged;
  final VoidCallback onReplayLaunch;
  const ShellPage({
    super.key,
    required this.launchMode,
    required this.onLaunchModeChanged,
    required this.onReplayLaunch,
  });
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int tab = 0, cat = 0, plot = 0, shot = 0, sty = 0, eng = 0, rat = 1, mdl = 0, res = 0;
  bool tropical = true, dark = true, autoSave = true, heroFav = true;
  final desc = TextEditingController(
    text: "Villa R+2 en béton brut suspendue au-dessus d'un miroir d'eau",
  );
  final favs = <String>[
    'Villa Console · Surréaliste — cantilevered concrete villa above reflecting pool --ar 16:9',
  ];
  String lastPrompt = '', lastNeg = '';

  @override
  void dispose() {
    desc.dispose();
    super.dispose();
  }

  String buildNeg() => [
    'warped perspective lines, impossible stairs, crooked windows, blurry textures',
    'low resolution, messy power lines, watermark, signature, text',
    if (tropical) 'snow, frost, autumn leaves, steep alpine roof, pine siding',
  ].join(', ');

  String buildPrompt() {
    final plotEn = [
      'dense urban walled plot, rendered perimeter wall with ventilated breeze blocks, motorized anthracite gate, shaded parking',
      'urban corner plot R+2 to R+3, articulated dual street facades, clean sidewalk setback, ground parking',
      'sloped terrain plot, local basalt stone retaining base, cantilevered terrace overlooking horizon',
    ][plot];
    final shotEn = [
      'street facade hero shot in crisp daylight, eye-level 24mm tilt-shift',
      'rear garden and reflecting pool facade view, shaded outdoor lounge',
      'double-height interior living room connected to terrace, warm recessed LED ceiling',
      'accented nocturnal view after tropical rain, warm interior glow and wet stone reflections',
      'exploded structural axonometric cutaway showing footings, ground beams, RC columns, slabs and rebar',
    ][shot];
    final styleEn = [
      'surrealist architectural rendering engine, gravity-defying cantilever, dreamlike poise',
      'raw board-formed concrete and brushed gold accents',
      'accented nocturnal lighting, glowing warm glass volumes',
      'monumental sculptural brutalism, dark basalt stone and anthracite metal',
    ][sty];
    final tropEn = tropical
        ? 'tropical bioclimatic design, deep roof overhangs, terracotta breeze blocks, iroko louvers, black anodized aluminum, palms'
        : 'temperate architectural detailing, clean facade joints';
    final engTail = [
      '--ar ${ratios[rat]} --v 6.1 --style raw',
      'composed in ${ratios[rat]} ratio, crisp photography, balanced light',
      'ControlNet Canny and Depth lock, preserve input sketch geometry, ${ratios[rat]} frame',
    ][eng];
    final out = [
      cats[cat].$3,
      'consistent project DNA: ${desc.text.trim()}',
      plotEn,
      shotEn,
      styleEn,
      tropEn,
      models[mdl],
      resList[res],
      engTail,
    ].join(', ');
    lastPrompt = out;
    lastNeg = buildNeg();
    if (autoSave && !favs.contains(out)) favs.insert(0, out);
    return out;
  }

  String buildWhatsappSheet() {
    final mat = tropical
        ? 'Béton banché brut, claustras terre cuite, bois iroko, pierre basaltique, alu anodisé noir'
        : 'Béton architectural, pierre naturelle, menuiserie aluminium sombre';
    return [
      '*FICHE PROJET — ARCHI-PROMPT IA*',
      '• Projet : ${desc.text.trim()}',
      '• Discipline : ${cats[cat].$1}',
      '• Contexte parcelle : ${plots[plot]}',
      '• Plan de la série : ${shots[shot]}',
      '• Ambiance : ${styles[sty]}',
      '• Palette matériaux : $mat',
      '• Format visuel : ${ratios[rat]} (${resList[res]})',
      '— Archi-Prompt IA by P.-Müller',
    ].join('\n');
  }

  void copyText(String p, String msg) {
    Clipboard.setData(ClipboardData(text: p));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  BoxDecoration box([bool hi = false]) => BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: hi ? gold : Colors.white12),
  );

  Widget chips(String label, List<String> items, int sel, ValueChanged<int> onTap) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Wrap(spacing: 6, runSpacing: 4, children: List.generate(items.length, (i) => ChoiceChip(
        label: Text(items[i]),
        selected: sel == i,
        selectedColor: gold.withValues(alpha: 0.25),
        onSelected: (v) => setState(() => onTap(i)),
      ))),
    ]),
  );

  Widget homeView() {
    final (plate, lightTip, dailyBrief) = studioBriefNow();
    return ListView(padding: const EdgeInsets.all(14), children: [
      GestureDetector(
        onTap: () => setState(() { desc.text = dailyBrief; tab = 1; }),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(colors: [Color(0xFF2B2418), Color(0xFF161616)]),
            border: Border.all(color: gold.withValues(alpha: 0.5)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Archi-Prompt IA by P.-Müller', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(plate, style: const TextStyle(color: gold, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 6),
            Text(lightTip, style: const TextStyle(color: gold, fontSize: 12)),
            const SizedBox(height: 6),
            Text('Planche du jour : $dailyBrief', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: desc,
        onSubmitted: (v) => setState(() => tab = 1),
        decoration: InputDecoration(
          hintText: 'Décrire le projet...',
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          suffixIcon: IconButton(icon: const Icon(Icons.send, color: gold), onPressed: () => setState(() => tab = 1)),
          filled: true,
          fillColor: card,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
