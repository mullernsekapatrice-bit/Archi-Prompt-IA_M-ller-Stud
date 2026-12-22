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
  ('Couture', Icons.content_cut, 'Haute couture fashion design and garment tailoring visualization'),
];
const plots = ['Clôturée', 'Angle R+2/R+3', 'En pente'];
const shots = ['Façade jour', 'Jardin', 'Salon', 'Nuit', 'Coupe BTP'];
const fashionContexts = ['Atelier & Mannequin', 'Défilé & Podium', 'Shooting Studio'];
const fashionShots = ['Silhouette entière', 'Détail coupe & coutures', 'Croquis de patron', 'Gala nocturne', 'Mise en scène éditoriale'];
const styles = ['Surréaliste', 'Béton & Or', 'Nocturne', 'Brutaliste'];
const engines = ['Midjourney', 'Flux', 'ControlNet'];
const ratios = ['9:16', '16:9', '1:1'];
const models = ['Surréaliste v3', 'Surréaliste v2', 'Photoréaliste'];
const resList = ['4K Ultra', '2K Studio', 'HD Rapide'];
const surrealLevels = ['Subtil & Poétique', 'Onirique & Sculptural', 'Gravité Zéro'];
const surrealMotifs = [
  'Miroir d’eau infini',
  'Volume en lévitation',
  'Brume dorée équatoriale',
  'Géométrie impossible',
  'Nature suspendue',
];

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
    'Robe de soirée structurée en pagne wax premium, soie noire et broderies fil d’or',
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
  int surrealLvl = 1;
  final selectedMotifs = <int>{0, 2};
  bool tropical = true, dark = true, autoSave = true, heroFav = true;
  final desc = TextEditingController(
    text: "Villa R+2 en béton brut suspendue au-dessus d'un miroir d'eau",
  );
  final favs = <String>[
    'Villa Console · Surréaliste — cantilevered concrete villa above reflecting pool --ar 16:9',
  ];
  String lastPrompt = '', lastNeg = '', lastSurrealPrompt = '';

  bool get isFashion => cat == 4;

  @override
  void dispose() {
    desc.dispose();
    super.dispose();
  }

  String buildNeg() => isFashion
      ? [
          'deformed hands, extra fingers, distorted face, asymmetrical eyes, blurry fabric texture',
          'low resolution, messy seams, floating limbs, watermark, signature, text',
        ].join(', ')
      : [
          'warped perspective lines, impossible stairs, crooked windows, blurry textures',
          'low resolution, messy power lines, watermark, signature, text',
          if (tropical) 'snow, frost, autumn leaves, steep alpine roof, pine siding',
        ].join(', ');

  String buildPrompt({bool forceSurreal = false}) {
    final contextEn = isFashion
        ? [
            'haute couture tailoring workshop, wooden dressmaker mannequin, pattern drafting table, warm atelier light',
            'high-fashion runway catwalk show, dramatic architectural spotlighting, sleek dark floor reflections',
            'minimalist luxury fashion photography studio, softbox rim lighting, crisp fabric drape',
          ][plot]
        : [
            'dense urban walled plot, rendered perimeter wall with ventilated breeze blocks, motorized anthracite gate, shaded parking',
            'urban corner plot R+2 to R+3, articulated dual street facades, clean sidewalk setback, ground parking',
            'sloped terrain plot, local basalt stone retaining base, cantilevered terrace overlooking horizon',
          ][plot];

    final shotEn = isFashion
        ? [
            'full-body editorial fashion portrait, 85mm lens, sharp garment silhouette and tailoring lines',
            'macro close-up on intricate stitching, structured pleats, lapels and bespoke fabric weave',
            'flat-lay fashion illustration and technical sewing pattern blueprint with measurements and fabric swatches',
            'evening gala red-carpet look under warm golden ambient lights, dramatic shadows',
            'avant-garde lookbook campaign shot, dynamic movement, sculpted garment structure',
          ][shot]
        : [
            'street facade hero shot in crisp daylight, eye-level 24mm tilt-shift',
            'rear garden and reflecting pool facade view, shaded outdoor lounge',
            'double-height interior living room connected to terrace, warm recessed LED ceiling',
            'accented nocturnal view after tropical rain, warm interior glow and wet stone reflections',
            'exploded structural axonometric cutaway showing footings, ground beams, RC columns, slabs and rebar',
          ][shot];

    final effectiveStyle = forceSurreal ? 0 : sty;
    final styleEn = isFashion
        ? [
            'surrealist sculptural avant-garde fashion, architectural origami folds, gravity-defying silhouette',
            'deep matte black fabric paired with metallic gold thread embroidery and structured shoulders',
            'moody nocturnal luxury editorial, rich contrast and warm golden highlights',
            'monumental minimalist tailoring, heavy structured wool, raw linen and sharp geometric cuts',
          ][effectiveStyle]
        : [
            'surrealist architectural rendering engine, gravity-defying cantilever, dreamlike poise',
            'raw board-formed concrete and brushed gold accents',
            'accented nocturnal lighting, glowing warm glass volumes',
            'monumental sculptural brutalism, dark basalt stone and anthracite metal',
          ][effectiveStyle];

    final matEn = isFashion
        ? (tropical
            ? 'authentic African wax print textiles, woven raffia accents, rich silk, hand-dyed indigo cotton, gold filigree'
            : 'fine Italian wool, structured organza, raw silk, tailored satin finish')
        : (tropical
            ? 'tropical bioclimatic design, deep roof overhangs, terracotta breeze blocks, iroko louvers, black anodized aluminum, palms'
            : 'temperate architectural detailing, clean facade joints');

    final surrealBoost = forceSurreal
        ? [
            [
              'subtle surrealist atmosphere, poetic reflection, hyper-detailed photorealism',
              'dreamlike surrealist composition, monolithic floating planes, dramatic chiaroscuro',
              'zero-gravity surrealist vision, suspended architectural masses defying physics, ethereal horizon',
            ][surrealLvl],
            if (selectedMotifs.contains(0)) 'endless mirror water reflection',
            if (selectedMotifs.contains(1)) 'levitating structural volume',
            if (selectedMotifs.contains(2)) 'golden equatorial mist and volumetric light rays',
            if (selectedMotifs.contains(3)) 'impossible Escher-inspired spatial geometry',
            if (selectedMotifs.contains(4)) 'floating lush tropical flora',
          ].join(', ')
        : '';

    final engTail = [
      '--ar ${ratios[rat]} --v 6.1 --style raw',
      'composed in ${ratios[rat]} ratio, crisp photography, balanced light',
      'ControlNet Canny and Depth lock, preserve input sketch geometry, ${ratios[rat]} frame',
    ][eng];

    final out = [
