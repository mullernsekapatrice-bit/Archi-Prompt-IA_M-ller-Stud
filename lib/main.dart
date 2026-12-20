import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const bg = Color(0xFF121212);
const card = Color(0xFF1E1E1E);
const gold = Color(0xFFB58938);

void main() => runApp(MaterialApp(
  title: 'Archi-Prompt IA',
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
const ratios = ['9:16', '16:9', '1:1'];
const models = ['Surréaliste v3', 'Surréaliste v2', 'Photoréaliste'];
const resList = ['4K Ultra', '2K Studio', 'HD Rapide'];

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});
  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int tab = 0, cat = 0, sty = 0, rat = 1, mdl = 0, res = 0;
  bool dark = true, autoSave = true, heroFav = true;
  final desc = TextEditingController(
    text: "Villa monolithique en béton brut suspendue au-dessus d'un miroir d'eau, lumière dorée crépusculaire",
  );
  final favs = <String>[
    'Villa Console · Surréaliste — cantilevered raw concrete villa above reflecting pool, golden twilight --ar 16:9',
  ];
  String lastPrompt = '';

  String buildPrompt() {
    final styleEn = switch (sty) {
      0 => 'surrealist architectural rendering engine, gravity-defying cantilever, dreamlike poise',
      1 => 'raw board-formed concrete and brushed gold accents',
      2 => 'accented nocturnal lighting, glowing warm glass volumes',
      _ => 'monumental sculptural brutalism, dark stone and anthracite metal',
    };
    final out = '${cats[cat].$3}, ${desc.text.trim()}, $styleEn, ${models[mdl]}, ${resList[res]} --ar ${ratios[rat]}';
    lastPrompt = out;
    if (autoSave && !favs.contains(out)) favs.insert(0, out);
    return out;
  }

  void copyOut(String p) {
    Clipboard.setData(ClipboardData(text: p));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt généré et copié')));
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
        Text('Archi-Prompt IA', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        SizedBox(height: 2),
        Text('Rendus & prompts surréalistes', style: TextStyle(color: gold, fontSize: 12)),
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
      onPressed: () => setState(() => copyOut(buildPrompt())),
      icon: const Icon(Icons.auto_awesome),
      label: const Text('Générer le rendu', style: TextStyle(fontWeight: FontWeight.w700)),
    ),
    if (lastPrompt.isNotEmpty) ...[
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(12), decoration: box(true), child: SelectableText(lastPrompt)),
    ],
  ]);

  Widget favView() => ListView(padding: const EdgeInsets.all(14), children: favs.map((f) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: box(),
    child: Row(children: [
      Expanded(child: Text(f, style: const TextStyle(fontSize: 13))),
      IconButton(icon: const Icon(Icons.copy, color: gold), onPressed: () => copyOut(f)),
    ]),
  )).toList());

  Widget settingsView() => ListView(padding: const EdgeInsets.all(14), children: [
    const Text('MOTEUR DE RENDU', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.4)),
    const SizedBox(height: 8),
    Container(decoration: box(), child: Column(children: [
      ListTile(title: const Text('Modèle IA'), trailing: Text('${models[mdl]} >', style: const TextStyle(color: gold)), onTap: () => setState(() => mdl = (mdl + 1) % models.length)),
      ListTile(title: const Text('Résolution'), trailing: Text('${resList[res]} >', style: const TextStyle(color: gold)), onTap: () => setState(() => res = (res + 1) % resList.length)),
      ListTile(title: const Text('Format par défaut'), trailing: Text('${ratios[rat]} >', style: const TextStyle(color: gold)), onTap: () => setState(() => rat = (rat + 1) % ratios.length)),
    ])),
    const SizedBox(height: 14),
    const Text('APPARENCE & EXPORT', style: TextStyle(color: gold, fontSize: 11, letterSpacing: 1.4)),
    const SizedBox(height: 8),
    Container(decoration: box(), child: Column(children: [
      SwitchListTile(title: const Text('Thème sombre'), activeThumbColor: gold, value: dark, onChanged: (v) => setState(() => dark = v)),
      const ListTile(title: Text('Accentuation'), trailing: Text('Or brossé', style: TextStyle(color: gold))),
      SwitchListTile(title: const Text('Sauvegarde auto'), activeThumbColor: gold, value: autoSave, onChanged: (v) => setState(() => autoSave = v)),
      const ListTile(title: Text("Format d'export"), trailing: Text('PNG sans perte', style: TextStyle(color: Colors.white70))),
    ])),
  ]);

  @override
  Widget build(BuildContext context) {
    final titles = ['Archi-Prompt IA by P.-Muller', 'Créer un prompt', 'Favoris', 'Paramètres'];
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
