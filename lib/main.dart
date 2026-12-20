import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const bg = Color(0xFF121212);
const card = Color(0xFF1E1E1E);
const gold = Color(0xFFB58938);

void main() => runApp(MaterialApp(
  title: 'Archi-Prompt IA by P.-Muller',
  debugShowCheckedModeBanner: false,
  theme: ThemeData.dark().copyWith(
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(primary: gold, surface: card),
  ),
  home: const ShellPage(),
));

const cats = [
  ('Archi', Icons.apartment, 'Architectural exterior visualization'),
  ('Intérieur', Icons.chair_outlined, 'Interior design photography'),
  ('BTP', Icons.construction, 'Civil engineering technical render'),
  ('Paysage', Icons.park_outlined, 'Landscape architecture photography'),
];
const styles = ['Surréaliste', 'Béton & Or', 'Nocturne', 'Brutaliste'];
const quickIdx = <int>[1, 2];
const engines = ['Midjourney', 'Flux', 'ControlNet'];
const ratios = ['9:16', '16:9', '1:1'];
const models = ['Surréaliste v3', 'Surréaliste v2', 'Photoréaliste'];
const resList = ['4K Ultra', '2K Studio', 'HD Rapide'];

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int tab = 0, cat = 0, sty = 0, eng = 0, rat = 1, mdl = 0, res = 0;
  bool tropical = true, dark = true, autoSave = true, heroFav = true;
  final desc = TextEditingController(
    text: "Villa R+2 en béton brut suspendue au-dessus d'un miroir d'eau, lumière dorée crépusculaire",
  );
  final favs = <String>[
    'Villa Console · Surréaliste — cantilevered raw concrete villa above reflecting pool, golden twilight --ar 16:9',
  ];
  String lastPrompt = '';
  String lastNeg = '';

  @override
  void dispose() {
    desc.dispose();
    super.dispose();
  }

  String buildNeg() => [
    'warped perspective lines, impossible stairs, crooked windows, floating columns',
    'blurry textures, low resolution, messy power lines, watermark, signature, text',
    if (tropical) 'snow, frost, autumn leaves, steep alpine roof, european pine siding',
  ].join(', ');

  String buildPrompt() {
    final styleEn = switch (sty) {
      0 => 'surrealist architectural rendering engine, gravity-defying cantilever, dreamlike poise',
      1 => 'raw board-formed concrete and brushed gold accents',
      2 => 'accented nocturnal lighting after tropical rain, glowing warm glass volumes',
      _ => 'monumental sculptural brutalism, dark basalt stone and anthracite metal',
    };
    final tropEn = tropical
        ? 'tropical bioclimatic design, deep roof overhangs, terracotta and perforated concrete breeze blocks, iroko timber louvers, black anodized aluminum, cross ventilation, palms and bougainvillea'
        : 'temperate architectural detailing, clean facade joints';
    final engTail = switch (eng) {
      0 => '--ar ${ratios[rat]} --v 6.1 --style raw',
      1 => 'composed in ${ratios[rat]} aspect ratio, natural crisp photography, balanced dynamic range',
      _ => 'ControlNet Canny and Depth lock, strictly preserve input sketch geometry, massing, openings and camera angle, ${ratios[rat]} frame',
    };
    final out = '${cats[cat].$3}, ${desc.text.trim()}, $styleEn, $tropEn, ${models[mdl]}, ${resList[res]}, $engTail';
    lastPrompt = out;
    lastNeg = buildNeg();
    if (autoSave && !favs.contains(out)) favs.insert(0, out);
    return out;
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

  Widget homeView() => ListView(padding: const EdgeInsets.all(14), children: [
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(colors: [Color(0xFF2B2418), Color(0xFF161616)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: gold.withValues(alpha: 0.45)),
      ),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Archi-Prompt IA by P.-Muller', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        SizedBox(height: 2),
        Text('Rendus & prompts surréalistes · Climat tropical', style: TextStyle(color: gold, fontSize: 12)),
      ]),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: desc,
      onSubmitted: (_) => setState(() => tab = 1),
      decoration: InputDecoration(
        hintText: 'Décrire votre rendu...',
        prefixIcon: const Icon(Icons.search, color: Colors.white54),
        suffixIcon: IconButton(icon: const Icon(Icons.send, color: gold), onPressed: () => setState(() => tab = 1)),
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
      ),
    ),
    const SizedBox(height: 14),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(cats.length, (i) {
      final sel = cat == i;
      return GestureDetector(
        onTap: () => setState(() { cat = i; tab = 1; }),
        child: Column(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(shape: BoxShape.circle, color: card, border: Border.all(color: sel ? gold : Colors.white24)),
            child: Icon(cats[i].$2, color: sel ? gold : Colors.white70),
          ),
          const SizedBox(height: 5),
          Text(cats[i].$1, style: TextStyle(fontSize: 12, color: sel ? gold : Colors.white70)),
        ]),
      );
    })),
    const SizedBox(height: 16),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Text('Rendus populaires', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      GestureDetector(onTap: () => setState(() => tab = 1), child: const Text('Voir tout →', style: TextStyle(color: gold, fontSize: 12))),
    ]),
    const SizedBox(height: 8),
    Container(
      padding: const EdgeInsets.all(14),
      decoration: box(true),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Expanded(child: Text('Villa Console · Surréaliste', style: TextStyle(fontWeight: FontWeight.w600))),
        IconButton(
          icon: Icon(heroFav ? Icons.favorite : Icons.favorite_border, color: gold),
          onPressed: () => setState(() => heroFav = !heroFav),
        ),
      ]),
    ),
    const SizedBox(height: 14),
    const Text('Styles rapides', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
    const SizedBox(height: 8),
    Row(children: quickIdx.map((idx) => Expanded(
      child: GestureDetector(
        onTap: () => setState(() { sty = idx; tab = 1; }),
        child: Container(
          margin: EdgeInsets.only(right: idx == 1 ? 8 : 0),
          padding: const EdgeInsets.all(14),
          decoration: box(sty == idx),
          child: Text(styles[idx], style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
    )).toList()),
  ]);

  Widget promptView() => ListView(padding: const EdgeInsets.all(14), children: [
    const Text('Prompt texte', style: TextStyle(fontWeight: FontWeight.w600)),
    const SizedBox(height: 8),
    TextField(
      controller: desc,
      maxLines: 3,
      maxLength: 500,
      decoration: InputDecoration(filled: true, fillColor: card, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
    ),
    Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: box(tropical),
      child: SwitchListTile(
        title: const Text('Climat tropical & matériaux locaux', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: const Text('Claustras, iroko, basalte, débords de toit, alu noir', style: TextStyle(fontSize: 11, color: Colors.white60)),
        activeThumbColor: gold,
        value: tropical,
        onChanged: (v) => setState(() => tropical = v),
      ),
    ),
    const Text('Moteur cible', style: TextStyle(fontWeight: FontWeight.w600)),
    const SizedBox(height: 6),
    Wrap(spacing: 6, children: List.generate(engines.length, (i) => ChoiceChip(
      label: Text(engines[i]),
      selected: eng == i,
      selectedColor: gold.withValues(alpha: 0.25),
      onSelected: (_) => setState(() => eng = i),
    ))),
    const SizedBox(height: 10),
    const Text('Discipline', style: TextStyle(fontWeight: FontWeight.w600)),
    const SizedBox(height: 6),
    Wrap(spacing: 6, children: List.generate(cats.length, (i) => ChoiceChip(
      label: Text(cats[i].$1),
      selected: cat == i,
      selectedColor: gold.withValues(alpha: 0.25),
      onSelected: (_) => setState(() => cat = i),
    ))),
    const SizedBox(height: 10),
    const Text('Style', style: TextStyle(fontWeight: FontWeight.w600)),
    const SizedBox(height: 6),
    Wrap(spacing: 6, children: List.generate(styles.length, (i) => ChoiceChip(
      label: Text(styles[i]),
      selected: sty == i,
      selectedColor: gold.withValues(alpha: 0.25),
      onSelected: (_) => setState(() => sty = i),
    ))),
    const SizedBox(height: 10),
    const Text('Format', style: TextStyle(fontWeight: FontWeight.w600)),
    const SizedBox(height: 6),
    Wrap(spacing: 6, children: List.generate(ratios.length, (i) => ChoiceChip(
      label: Text(ratios[i]),
      selected: rat == i,
      selectedColor: gold.withValues(alpha: 0.25),
      onSelected: (_) => setState(() => rat = i),
    ))),
    const SizedBox(height: 14),
    FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg, minimumSize: const Size.fromHeight(48)),
