import 'dart:math' as math;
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
          ),
      ),
      const SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(cats.length, (i) => GestureDetector(
        onTap: () => setState(() { cat = i; tab = 1; }),
        child: Column(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(shape: BoxShape.circle, color: card, border: Border.all(color: cat == i ? gold : Colors.white24)),
            child: Icon(cats[i].$2, color: cat == i ? gold : Colors.white70),
          ),
          const SizedBox(height: 5),
          Text(cats[i].$1, style: TextStyle(fontSize: 12, color: cat == i ? gold : Colors.white70)),
        ]),
      ))),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: box(true),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Expanded(child: Text('Villa Console · Surréaliste', style: TextStyle(fontWeight: FontWeight.w600))),
          IconButton(icon: Icon(heroFav ? Icons.favorite : Icons.favorite_border, color: gold), onPressed: () => setState(() => heroFav = !heroFav)),
        ]),
      ),
      const SizedBox(height: 14),
      const Text('Styles rapides', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      const SizedBox(height: 8),
      Row(children: [1, 2].map((idx) => Expanded(child: GestureDetector(
        onTap: () => setState(() { sty = idx; tab = 1; }),
        child: Container(
          margin: EdgeInsets.only(right: idx == 1 ? 8 : 0),
          padding: const EdgeInsets.all(14),
          decoration: box(sty == idx),
          child: Text(styles[idx], style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ))).toList()),
    ]);
  }

  Widget promptView() => ListView(padding: const EdgeInsets.all(14), children: [
    TextField(controller: desc, maxLines: 3, maxLength: 500, decoration: InputDecoration(labelText: 'ADN du projet', filled: true, fillColor: card, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
    chips('Contexte parcelle', plots, plot, (i) => plot = i),
    chips('Plan de la série', shots, shot, (i) => shot = i),
    Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: box(tropical),
      child: SwitchListTile(
        title: const Text('Climat tropical & matériaux locaux', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: const Text('Claustras, iroko, basalte, alu noir', style: TextStyle(fontSize: 11, color: Colors.white60)),
        activeThumbColor: gold,
        value: tropical,
        onChanged: (v) => setState(() => tropical = v),
      ),
    ),
    chips('Moteur cible', engines, eng, (i) => eng = i),
    chips('Discipline', cats.map((e) => e.$1).toList(), cat, (i) => cat = i),
    chips('Style', styles, sty, (i) => sty = i),
    chips('Format', ratios, rat, (i) => rat = i),
    FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg, minimumSize: const Size.fromHeight(48)),
      onPressed: () => setState(() => copyText(buildPrompt(), 'Prompt de la série copié')),
      icon: const Icon(Icons.auto_awesome),
      label: const Text('Générer et copier le prompt', style: TextStyle(fontWeight: FontWeight.w700)),
    ),
    const SizedBox(height: 8),
    OutlinedButton.icon(
      style: OutlinedButton.styleFrom(foregroundColor: gold, side: const BorderSide(color: gold), minimumSize: const Size.fromHeight(44)),
      onPressed: () => copyText(buildWhatsappSheet(), 'Fiche client WhatsApp copiée'),
      icon: const Icon(Icons.share, size: 18),
      label: const Text('Copier la fiche WhatsApp'),
    ),
    const SizedBox(height: 8),
    OutlinedButton.icon(
      style: OutlinedButton.styleFrom(foregroundColor: gold, side: BorderSide(color: gold.withValues(alpha: 0.6)), minimumSize: const Size.fromHeight(44)),
      onPressed: () => setState(() { lastNeg = buildNeg(); copyText(lastNeg, 'Prompt négatif copié'); }),
      icon: const Icon(Icons.block, size: 18),
      label: const Text('Copier le prompt négatif'),
    ),
    if (lastPrompt.isNotEmpty) ...[const SizedBox(height: 12), Container(padding: const EdgeInsets.all(12), decoration: box(true), child: SelectableText(lastPrompt))],
    if (lastNeg.isNotEmpty) ...[const SizedBox(height: 8), Container(padding: const EdgeInsets.all(12), decoration: box(), child: SelectableText(lastNeg, style: const TextStyle(fontSize: 12, color: Colors.white70)))],
  ]);

  Widget favView() => ListView(padding: const EdgeInsets.all(14), children: favs.map((f) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: box(),
    child: Row(children: [
      Expanded(child: Text(f, style: const TextStyle(fontSize: 13))),
      IconButton(icon: const Icon(Icons.copy, color: gold), onPressed: () => copyText(f, 'Favori copié')),
    ]),
  )).toList());

  Widget settingsView() => ListView(padding: const EdgeInsets.all(14), children: [
    Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: box(true),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        chips('Concept de lancement (5)', launchNames, widget.launchMode, widget.onLaunchModeChanged),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: gold, side: const BorderSide(color: gold)),
          onPressed: widget.onReplayLaunch,
          icon: const Icon(Icons.play_arrow, size: 18),
          label: const Text('Tester ce lancement maintenant'),
        ),
      ]),
    ),
    Container(decoration: box(), child: Column(children: [
      ListTile(title: const Text('Modèle IA'), trailing: Text('${models[mdl]} >', style: const TextStyle(color: gold)), onTap: () => setState(() => mdl = (mdl + 1) % models.length)),
      ListTile(title: const Text('Résolution'), trailing: Text('${resList[res]} >', style: const TextStyle(color: gold)), onTap: () => setState(() => res = (res + 1) % resList.length)),
      ListTile(title: const Text('Format par défaut'), trailing: Text('${ratios[rat]} >', style: const TextStyle(color: gold)), onTap: () => setState(() => rat = (rat + 1) % ratios.length)),
      SwitchListTile(title: const Text('Thème sombre'), activeThumbColor: gold, value: dark, onChanged: (v) => setState(() => dark = v)),
      SwitchListTile(title: const Text('Sauvegarde auto'), activeThumbColor: gold, value: autoSave, onChanged: (v) => setState(() => autoSave = v)),
    ])),
  ]);

  @override
  Widget build(BuildContext context) {
    final titles = ['Archi-Prompt IA by P.-Müller', 'Créer un prompt', 'Favoris', 'Paramètres'];
    return Scaffold(
      appBar: AppBar(backgroundColor: bg, title: Text(titles[tab], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
      body: [homeView(), promptView(), favView(), settingsView()][tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (i) => setState(() => tab = i),
        backgroundColor: const Color(0xFF0E0E0E),
        selectedItemColor: gold,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.auto_awesome), label: 'Prompts'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Favoris'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
class _LaunchFrame extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Widget Function(BuildContext, double) builder;
  const _LaunchFrame({super.key, required this.child, required this.duration, required this.builder});
  @override
  State<_LaunchFrame> createState() => _LaunchFrameState();
}

class _LaunchFrameState extends State<_LaunchFrame> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed && mounted) setState(() => _done = true);
      })
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;
    return Stack(children: [
      widget.child,
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _done = true),
        child: ColoredBox(
          color: bg,
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (c, _) => widget.builder(c, _ctrl.value),
          ),
        ),
      ),
    ]);
  }
}

Widget _studioBadge(String code, double opacity) => Opacity(
  opacity: opacity.clamp(0.0, 1.0),
  child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(border: Border.all(color: gold.withValues(alpha: 0.75))),
      child: Text(code, style: const TextStyle(color: gold, fontSize: 10, letterSpacing: 2.2, decoration: TextDecoration.none)),
    ),
    const SizedBox(height: 16),
    const Text('ARCHI-PROMPT IA', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 3.2, decoration: TextDecoration.none)),
    const SizedBox(height: 6),
    const Text('BY P.-MÜLLER', style: TextStyle(color: gold, fontSize: 12, letterSpacing: 3.8, decoration: TextDecoration.none)),
  ]),
);

// 0 · Planche & Axes
class StudioIntroPage extends StatelessWidget {
  final Widget child;
  const StudioIntroPage({super.key, required this.child});
  @override
  Widget build(BuildContext context) => _LaunchFrame(
    child: child,
    duration: const Duration(milliseconds: 2200),
    builder: (c, v) {
      final t = Curves.easeOutCubic.transform(v);
      return Stack(fit: StackFit.expand, children: [
        CustomPaint(painter: _DraftingAxesPainter(t)),
        Center(child: _studioBadge('PLANCHE 00 · ATELIER', (v - 0.35) / 0.45)),
      ]);
    },
  );
}

class _DraftingAxesPainter extends CustomPainter {
  final double t;
  _DraftingAxesPainter(this.t);
  @override
  void paint(Canvas canvas, Size s) {
    final g = Paint()..color = gold.withValues(alpha: 0.14)..strokeWidth = 0.8;
    final a = Paint()..color = gold.withValues(alpha: 0.55)..strokeWidth = 1.2;
    const step = 48.0;
    for (double x = 0; x < s.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, s.height * t), g);
    }
    for (double y = 0; y < s.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(s.width * t, y), g);
    }
    canvas.drawLine(Offset(0, s.height * 0.5), Offset(s.width * t, s.height * 0.5), a);
    canvas.drawLine(Offset(s.width * 0.5, 0), Offset(s.width * 0.5, s.height * t), a);
  }
  @override
  bool shouldRepaint(_DraftingAxesPainter old) => old.t != t;
}

// 1 · Coupe & console
class ElevationLaunchPage extends StatelessWidget {
  final Widget child;
  const ElevationLaunchPage({super.key, required this.child});
  @override
  Widget build(BuildContext context) => _LaunchFrame(
    child: child,
    duration: const Duration(milliseconds: 2200),
    builder: (c, v) {
      final t = Curves.easeOutCubic.transform(v);
      return Stack(fit: StackFit.expand, children: [
        CustomPaint(painter: _ElevationPainter(t)),
        Align(alignment: const Alignment(0, 0.45), child: _studioBadge('COUPE AA · PORTE-À-FAUX', (v - 0.4) / 0.4)),
      ]);
    },
  );
}

class _ElevationPainter extends CustomPainter {
  final double t;
  _ElevationPainter(this.t);
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = gold..style = PaintingStyle.stroke..strokeWidth = 1.6;
    final fill = Paint()..color = gold.withValues(alpha: 0.15);
    final baseY = s.height * 0.45;
    final cx = s.width * 0.32;
    canvas.drawLine(Offset(24, baseY), Offset(24 + (s.width - 48) * t, baseY), p);
    final core = Rect.fromLTWH(cx, baseY - 120 * t, 46, 120 * t);
    canvas.drawRect(core, fill);
    canvas.drawRect(core, p);
    final cant = Rect.fromLTWH(cx + 46, baseY - 120 * t, 140 * t, 36);
    canvas.drawRect(cant, fill);
    canvas.drawRect(cant, p);
  }
  @override
  bool shouldRepaint(_ElevationPainter old) => old.t != t;
}

// 2 · Course solaire
class SolarLouversLaunchPage extends StatelessWidget {
  final Widget child;
  const SolarLouversLaunchPage({super.key, required this.child});
  @override
  Widget build(BuildContext context) => _LaunchFrame(
    child: child,
    duration: const Duration(milliseconds: 2200),
    builder: (c, v) {
      final t = Curves.easeInOutCubic.transform(v);
      return Stack(fit: StackFit.expand, children: [
        CustomPaint(painter: _SolarPainter(t)),
        Align(alignment: const Alignment(0, 0.35), child: _studioBadge('AZIMUT 04°S · ÉQUATEUR', (v - 0.3) / 0.45)),
      ]);
    },
  );
}

class _SolarPainter extends CustomPainter {
  final double t;
  _SolarPainter(this.t);
  @override
  void paint(Canvas canvas, Size s) {
    final arc = Paint()..color = gold.withValues(alpha: 0.45)..style = PaintingStyle.stroke..strokeWidth = 1.2;
    final r = s.width * 0.38;
    final c = Offset(s.width * 0.5, s.height * 0.45);
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), math.pi, math.pi, false, arc);
    final ang = math.pi + math.pi * t;
    final sun = Offset(c.dx + r * math.cos(ang), c.dy + r * math.sin(ang));
    canvas.drawCircle(sun, 16, Paint()..color = gold.withValues(alpha: 0.25));
    canvas.drawCircle(sun, 6, Paint()..color = gold);
  }
  @override
  bool shouldRepaint(_SolarPainter old) => old.t != t;
}

// 3 · Volet brise-soleil
class LouverShutterEntry extends StatelessWidget {
  final Widget child;
  const LouverShutterEntry({super.key, required this.child});
  @override
  Widget build(BuildContext context) => _LaunchFrame(
    child: child,
    duration: const Duration(milliseconds: 2000),
    builder: (c, v) {
      final open = Curves.easeOutCubic.transform(v);
      return Stack(fit: StackFit.expand, children: [
        Column(children: List.generate(10, (i) => Expanded(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..scale(1.0, (1.0 - open * 0.85).clamp(0.05, 1.0)),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 18),
              decoration: BoxDecoration(color: card, border: Border.all(color: gold.withValues(alpha: 0.45))),
            ),
          ),
        ))),
        Center(child: _studioBadge('CLAUSTRAS · VENTILATION', 1.0 - (v - 0.65).clamp(0.0, 0.35) / 0.35)),
      ]);
    },
  );
}

// 4 · Tampon de visa
class StampVisaLaunch extends StatelessWidget {
  final Widget child;
  const StampVisaLaunch({super.key, required this.child});
  @override
  Widget build(BuildContext context) => _LaunchFrame(
    child: child,
    duration: const Duration(milliseconds: 2000),
    builder: (c, v) {
      final scale = v < 0.35 ? 1.8 - (v / 0.35) * 0.8 : 1.0;
      return Center(
        child: Transform.rotate(
          angle: -0.06,
          child: Transform.scale(
            scale: scale,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              decoration: BoxDecoration(border: Border.all(color: gold, width: 2.2)),
              child: _studioBadge('VISA · BON POUR EXÉCUTION', v / 0.3),
            ),
          ),
        ),
      );
    },
  );
}
