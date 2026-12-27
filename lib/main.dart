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
  home: const LouverShutterEntry(child: ShellPage()),
));

const cats = [
  ('Archi', Icons.apartment, 'Architectural exterior visualization'),
  ('Intérieur', Icons.chair_outlined, 'Interior design photography'),
  ('BTP', Icons.construction, 'Civil engineering technical render'),
  ('Paysage', Icons.park_outlined, 'Landscape architecture photography'),
];
const plots = ['Clôturée', 'Angle R+2/R+3', 'En pente'];
const shots = ['Façade jour', 'Jardin', 'Salon', 'Nuit', 'Coupe BTP'];
const styles = ['Surréaliste', 'Béton & Or', 'Nocturne', 'Brutaliste'];
const levels = ['Subtil', 'Monumental', 'Onirique'];
const engines = ['Midjourney', 'Flux', 'ControlNet'];
const ratios = ['9:16', '16:9', '1:1'];

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int tab = 0, cat = 0, plot = 0, shot = 0, sty = 0, lvl = 1, eng = 0, rat = 1, seed = 42;
  bool surreal = true, tropical = true, heroFav = true;
  final desc = TextEditingController(
    text: "Villa R+2 en béton brut suspendue au-dessus d'un miroir d'eau",
  );
  final favs = <String>[
    'Villa Console · Surréaliste — cantilevered concrete villa above reflecting pool --ar 16:9',
  ];
  String lastPrompt = '', lastNeg = '', imageUrl = '';

  @override
  void dispose() {
    desc.dispose();
    super.dispose();
  }

  String buildNeg() => [
    'warped lines, impossible stairs, crooked windows, blurry textures, messy power lines, watermark, text',
    if (tropical) 'snow, frost, autumn leaves, steep alpine roof, pine siding',
  ].join(', ');

  String buildPrompt({bool forRender = false}) {
    final plotEn = [
      'dense urban walled plot, rendered perimeter wall with ventilated breeze blocks, anthracite gate',
      'urban corner plot R+2 to R+3, articulated dual street facades, ground parking',
      'sloped terrain plot, local basalt stone retaining base, cantilevered terrace',
    ][plot];
    final shotEn = [
      'street facade hero shot in crisp daylight, 24mm tilt-shift',
      'rear garden and reflecting pool facade view, shaded outdoor lounge',
      'double-height interior living room connected to terrace, warm LED ceiling',
      'accented nocturnal view after tropical rain, warm interior glow, wet stone reflections',
      'exploded structural axonometric cutaway showing footings, ground beams, RC columns, slabs and rebar',
    ][shot];
    final styleEn = [
      'surrealist architectural rendering engine, poised sculptural massing',
      'raw board-formed concrete and brushed gold accents',
      'accented nocturnal lighting, glowing warm glass volumes',
      'monumental sculptural brutalism, dark basalt stone and anthracite metal',
    ][sty];
    final surEn = !surreal
        ? ''
        : [
            'subtle surrealist poise, slim concrete cantilever above mirror water',
            'monumental surrealist architecture, gravity-defying concrete beam, floating garden slabs, infinite reflecting pool',
            'dreamlike architectural surrealism, suspended monoliths in golden mist, inverted stair reflections',
          ][lvl];
    final tropEn = tropical
        ? 'tropical bioclimatic design, deep roof overhangs, terracotta breeze blocks, iroko louvers, black anodized aluminum, palms'
        : 'clean architectural detailing';
    final tail = forRender
        ? 'photorealistic 8k architectural render, sharp textures'
        : ['--ar ${ratios[rat]} --v 6.1 --style raw', 'composed in ${ratios[rat]} ratio, crisp photography', 'ControlNet Canny lock, preserve sketch geometry, ${ratios[rat]}'][eng];
    final out = [cats[cat].$3, desc.text.trim(), plotEn, shotEn, styleEn, if (surEn.isNotEmpty) surEn, tropEn, tail].join(', ');
    if (!forRender) {
      lastPrompt = out;
      lastNeg = buildNeg();
      if (!favs.contains(out)) favs.insert(0, out);
    }
    return out;
  }

  void launchRender() {
    buildPrompt();
    final renderPrompt = buildPrompt(forRender: true);
    final sz = [(576, 1024), (1024, 576), (768, 768)][rat];
    seed += 7;
    imageUrl = Uri.https(
      'image.pollinations.ai',
      '/prompt/${Uri.encodeComponent(renderPrompt)}',
      {'width': '${sz.$1}', 'height': '${sz.$2}', 'seed': '$seed', 'nologo': 'true', 'model': 'flux'},
    ).toString();
    copyText(lastPrompt, 'Rendu surréaliste lancé et prompt copié');
  }

  String buildWhatsappSheet() => [
    '*FICHE PROJET — ARCHI-PROMPT IA*',
    '• Projet : ${desc.text.trim()}',
    '• Discipline : ${cats[cat].$1} | Parcelle : ${plots[plot]}',
    '• Plan : ${shots[shot]} | Style : ${styles[sty]}',
    '• Mode surréaliste : ${surreal ? levels[lvl] : 'Désactivé'}',
    '• Climat tropical : ${tropical ? 'Oui (claustras, iroko, basalte)' : 'Standard'}',
    '— Archi-Prompt IA by P.-Müller',
  ].join('\n');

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
        onSelected: (_) => setState(() => onTap(i)),
      ))),
    ]),
  );

  Widget homeView() => ListView(padding: const EdgeInsets.all(14), children: [
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(colors: [Color(0xFF2B2418), Color(0xFF161616)]),
        border: Border.all(color: gold.withValues(alpha: 0.5)),
      ),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Archi-Prompt IA by P.-Müller', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        SizedBox(height: 3),
        Text('Moteur de rendus surréalistes · Prêt pour test', style: TextStyle(color: gold, fontSize: 12)),
      ]),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: desc,
      onSubmitted: (_) => setState(() { tab = 1; launchRender(); }),
      decoration: InputDecoration(
        hintText: 'Décrire votre bâtiment surréaliste...',
        prefixIcon: const Icon(Icons.search, color: Colors.white54),
        suffixIcon: IconButton(icon: const Icon(Icons.auto_awesome, color: gold), onPressed: () => setState(() { tab = 1; launchRender(); })),
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
      ),
    ),
    const SizedBox(height: 14),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(cats.length, (i) => GestureDetector(
      onTap: () => setState(() { cat = i; tab = 1; }),
      child: Column(children: [
        Container(width: 52, height: 52, decoration: BoxDecoration(shape: BoxShape.circle, color: card, border: Border.all(color: cat == i ? gold : Colors.white24)), child: Icon(cats[i].$2, color: cat == i ? gold : Colors.white70)),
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
      child: Container(margin: EdgeInsets.only(right: idx == 1 ? 8 : 0), padding: const EdgeInsets.all(14), decoration: box(sty == idx), child: Text(styles[idx], style: const TextStyle(fontWeight: FontWeight.w600))),
    ))).toList()),
  ]);
  Widget promptView() => ListView(padding: const EdgeInsets.all(14), children: [
    TextField(controller: desc, maxLines: 3, maxLength: 500, decoration: InputDecoration(labelText: 'ADN du projet', filled: true, fillColor: card, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
    Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: box(surreal),
      child: Column(children: [
        SwitchListTile(
          title: const Text('Moteur de rendus surréalistes', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: const Text('Porte-à-faux suspendu, miroirs infinis', style: TextStyle(fontSize: 11, color: Colors.white60)),
          activeThumbColor: gold,
          value: surreal,
          onChanged: (v) => setState(() => surreal = v),
        ),
        if (surreal) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 6), child: chips('Intensité', levels, lvl, (i) => lvl = i)),
      ]),
    ),
    if (imageUrl.isNotEmpty) ...[
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: box(true),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, prog) => prog == null
                  ? child
                  : const SizedBox(height: 210, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(color: gold), SizedBox(height: 10), Text('Génération du rendu IA en cours...', style: TextStyle(color: gold, fontSize: 12))]))),
              errorBuilder: (context, error, stack) => const Padding(padding: EdgeInsets.all(18), child: Text('Impossible de charger le rendu. Vérifiez votre connexion Internet.', textAlign: TextAlign.center)),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            TextButton.icon(onPressed: () => setState(launchRender), icon: const Icon(Icons.refresh, color: gold, size: 18), label: const Text('Nouvelle variante', style: TextStyle(color: gold))),
            TextButton.icon(onPressed: () => copyText(imageUrl, "Lien de l'image copié"), icon: const Icon(Icons.link, color: gold, size: 18), label: const Text('Copier lien', style: TextStyle(color: gold))),
          ]),
        ]),
      ),
    ],
    FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg, minimumSize: const Size.fromHeight(48)),
      onPressed: () => setState(launchRender),
      icon: const Icon(Icons.auto_awesome),
      label: const Text("Générer l'image surréaliste", style: TextStyle(fontWeight: FontWeight.w700)),
    ),
    const SizedBox(height: 12),
    chips('Contexte parcelle', plots, plot, (i) => plot = i),
    chips('Plan de la série', shots, shot, (i) => shot = i),
    Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: box(tropical),
      child: SwitchListTile(
        title: const Text('Climat tropical & matériaux locaux', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        activeThumbColor: gold,
        value: tropical,
        onChanged: (v) => setState(() => tropical = v),
      ),
    ),
    chips('Moteur cible', engines, eng, (i) => eng = i),
    chips('Discipline', cats.map((e) => e.$1).toList(), cat, (i) => cat = i),
    chips('Style', styles, sty, (i) => sty = i),
    chips('Format', ratios, rat, (i) => rat = i),
    OutlinedButton.icon(
      style: OutlinedButton.styleFrom(foregroundColor: gold, side: const BorderSide(color: gold), minimumSize: const Size.fromHeight(44)),
      onPressed: () => copyText(buildWhatsappSheet(), 'Fiche WhatsApp copiée'),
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
    child: Row(children: [Expanded(child: Text(f, style: const TextStyle(fontSize: 13))), IconButton(icon: const Icon(Icons.copy, color: gold), onPressed: () => copyText(f, 'Favori copié'))]),
  )).toList());

  @override
  Widget build(BuildContext context) {
    final titles = ['Archi-Prompt IA by P.-Müller', 'Créer un rendu', 'Favoris'];
    return Scaffold(
      appBar: AppBar(backgroundColor: bg, title: Text(titles[tab], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
      body: [homeView(), promptView(), favView()][tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (i) => setState(() => tab = i),
        backgroundColor: const Color(0xFF0E0E0E),
        selectedItemColor: gold,
        unselectedItemColor: Colors.white54,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.auto_awesome), label: 'Rendus'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Favoris'),
        ],
      ),
    );
  }
}

class LouverShutterEntry extends StatefulWidget {
  final Widget child;
  const LouverShutterEntry({super.key, required this.child});
  @override
  State<LouverShutterEntry> createState() => _LouverShutterEntryState();
}

class _LouverShutterEntryState extends State<LouverShutterEntry> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 520))
      ..addStatusListener((s) { if (s == AnimationStatus.completed && mounted) setState(() => _opened = true); });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (_opened) return widget.child;
    final h = MediaQuery.sizeOf(context).height;
    return Stack(children: [
      widget.child,
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _ctrl.forward,
        onVerticalDragUpdate: (d) { _ctrl.value = (_ctrl.value - (d.primaryDelta ?? 0) / (h * 0.45)).clamp(0.0, 1.0); },
        onVerticalDragEnd: (_) { if (_ctrl.value > 0.28) { _ctrl.forward(); } else { _ctrl.reverse(); } },
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            final t = Curves.easeOutCubic.transform(_ctrl.value);
            return Stack(fit: StackFit.expand, children: [
              Column(children: List.generate(8, (i) => Expanded(child: Align(alignment: Alignment.topCenter, child: FractionallySizedBox(heightFactor: (1.0 - t).clamp(0.0, 1.0), widthFactor: 1.0, child: Container(decoration: BoxDecoration(color: i.isEven ? bg : const Color(0xFF17181B), border: Border(bottom: BorderSide(color: gold.withValues(alpha: 0.45), width: 1.1))))))))),
              Opacity(opacity: (1.0 - t * 1.4).clamp(0.0, 1.0), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('LAMES ORIENTABLES  ·  ${(t * 88).round()}°', style: const TextStyle(color: gold, fontSize: 10, letterSpacing: 2.2, fontWeight: FontWeight.w600, decoration: TextDecoration.none)),
                const SizedBox(height: 12),
                const Text('ARCHI-PROMPT IA', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 3.2, decoration: TextDecoration.none)),
                const SizedBox(height: 6),
                const Text('BY P.-MÜLLER', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 3.8, decoration: TextDecoration.none)),
                const SizedBox(height: 28),
                const Icon(Icons.keyboard_arrow_up, color: gold),
                Text('GLISSER VERS LE HAUT OU TOUCHER', style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 9, letterSpacing: 1.9, decoration: TextDecoration.none)),
              ]))),
            ]);
          },
        ),
      ),
    ]);
  }
}
