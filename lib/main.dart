import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const ArchiPromptApp());
}

class ArchiPromptApp extends StatelessWidget {
  const ArchiPromptApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Archi-Prompt IA by P.-Müller',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E0E10),
        primaryColor: const Color(0xFFD4AF37),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          secondary: Color(0xFFD4AF37),
          surface: Color(0xFF18181B),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class SpecialtyData {
  final String name;
  final IconData icon;
  final String defaultInputHint;
  final List<String> plotLabels;
  final List<String> plotEn;
  final List<String> shotLabels;
  final List<String> shotEn;
  final List<String> styleLabels;
  final List<String> styleEn;
  final String matTropicalEn;
  final String matTemperateEn;

  const SpecialtyData({
    required this.name,
    required this.icon,
    required this.defaultInputHint,
    required this.plotLabels,
    required this.plotEn,
    required this.shotLabels,
    required this.shotEn,
    required this.styleLabels,
    required this.styleEn,
    required this.matTropicalEn,
    required this.matTemperateEn,
  });
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // 0: Accueil, 1: Prompts, 2: Rendu surréaliste, 3: Favoris, 4: Profil
  int navIndex = 0;
  // 0: Archi, 1: Intérieur, 2: BTP, 3: Paysage, 4: Couture
  int specialtyIndex = 0;

  int plot = 0;
  int shot = 0;
  int sty = 0;
  int rat = 0;
  int eng = 0;
  bool tropical = true;
  bool forceSurreal = false;
  int surrealLvl = 0;
  final Set<int> selectedMotifs = {};
  final List<String> favorites = [
    'dense urban walled plot, ventilated breeze blocks, raw board-formed concrete and brushed gold accents, tropical bioclimatic design --ar 16:9 --v 6.1 --style raw',
  ];

  final TextEditingController _customIdeaCtrl = TextEditingController();

  final List<String> ratios = ['16:9', '4:3', '1:1', '9:16', '21:9'];
  final List<String> engines = ['Midjourney v6.1', 'D5 / Lumion IA', 'ControlNet Sketch'];
  final List<String> surrealLevels = ['Subtil', 'Onirique', 'Zéro Gravité'];
  final List<String> motifsLabels = [
    'Miroir d\'eau infini',
    'Volumes en lévitation',
    'Brume dorée & rayons',
    'Géométrie Escher',
    'Flore flottante',
  ];

  static const Color kGold = Color(0xFFD4AF37);
  static const Color kCardBg = Color(0xFF1A1A1D);
  static const Color kCircleBg = Color(0xFF1F1F23);

  final List<SpecialtyData> specialties = const [
    // 0: ARCHI
    SpecialtyData(
      name: 'Archi',
      icon: Icons.apartment_rounded,
      defaultInputHint: 'Villa R+2 en béton brut suspendue...',
      plotLabels: ['Parcelle murée', 'Angle R+2/R+3', 'Terrain en pente', 'Villa patio'],
      plotEn: [
        'dense urban walled plot, rendered perimeter wall with ventilated breeze blocks, motorized anthracite gate',
        'urban corner plot R+2 to R+3, articulated dual street facades, clean sidewalk setback, ground parking',
        'sloped terrain plot, local basalt stone retaining base, cantilevered terrace overlooking horizon',
        'contemporary courtyard villa with central atrium and shaded verandas',
      ],
      shotLabels: ['Façade rue 24mm', 'Jardin & piscine', 'Séjour double hauteur', 'Nocturne après pluie'],
      shotEn: [
        'street facade hero shot in crisp daylight, eye level 24mm tilt-shift',
        'rear garden and reflecting pool facade view, shaded outdoor lounge',
        'double-height interior living room connected to terrace, warm recessed LED ceiling',
        'accented nocturnal view after tropical rain, warm interior glow and wet stone reflections',
      ],
      styleLabels: ['Béton & Or', 'Nocturne', 'Surréaliste poétique', 'Brutalisme basalte'],
      styleEn: [
        'raw board-formed concrete and brushed gold accents',
        'accented nocturnal lighting, glowing warm glass volumes',
        'surrealist architectural rendering engine, gravity-defying cantilever, dreamlike poise',
        'monumental sculptural brutalism, dark basalt stone and anthracite metal',
      ],
      matTropicalEn: 'tropical bioclimatic design, deep roof overhangs, terracotta breeze blocks, iroko louvers, black anodized aluminum',
      matTemperateEn: 'temperate architectural detailing, clean facade joints, triple-glazed curtain wall, natural limestone',
    ),

    // 1: INTÉRIEUR
    SpecialtyData(
      name: 'Intérieur',
      icon: Icons.weekend_outlined,
      defaultInputHint: 'Salon cathédrale travertin & laiton...',
      plotLabels: ['Salon cathédrale', 'Cuisine îlot pierre', 'Suite hôtel luxe', 'Espace coworking'],
      plotEn: [
        'open-plan luxury living room with double-height ceiling, mezzanine and bespoke sofa',
        'minimalist contemporary kitchen with monolithic natural stone island and hidden cabinetry',
        'executive boutique hotel suite with custom integrated walnut millwork and warm textiles',
        'modern coworking lounge with acoustic wooden slats, indoor planters and ergonomic seating',
      ],
      shotLabels: ['Grand angle 24mm', 'Gros plan mobilier', 'Plan 3D isométrique', 'Lumière rasante'],
      shotEn: [
        'wide-angle interior architectural photography, 24mm lens, straight verticals, natural daylight',
        'intimate vignette close-up on bespoke furniture textures, fabric weave and ambient lighting',
        'isometric 3D cutaway floor plan showing spatial flow, zoning and custom furnishing',
        'dramatic grazing sunlight casting soft shadows across textured plaster walls',
      ],
      styleLabels: ['Luxe minimaliste', 'Nocturne feutré', 'Chaleureux organique', 'Avant-garde'],
      styleEn: [
        'quiet luxury minimalist interior, travertine stone, bouclé fabric and brushed brass details',
        'moody nocturnal interior lighting, hidden cove LEDs, sculptural pendant lamps',
        'warm organic modern design, earthy limewash walls, curved oak furniture and linen',
        'avant-garde sculptural interior with monolithic forms and gallery-like atmosphere',
      ],
      matTropicalEn: 'tropical indoor-outdoor living, ceiling fans, woven rattan accents, terrazzo flooring, lush indoor palms',
      matTemperateEn: 'herringbone oak parquet, honed Carrara marble, matte black steel hardware, soft wool rugs',
    ),

    // 2: BTP
    SpecialtyData(
      name: 'BTP',
      icon: Icons.construction_rounded,
      defaultInputHint: 'Axonométrie fondations & ferraillage R+3...',
      plotLabels: ['Pont béton/acier', 'Ossature immeuble', 'Fouilles & Soutènement', 'Réseau VRD'],
      plotEn: [
        'reinforced concrete and structural steel box-girder bridge construction over wide river',
        'high-rise commercial building reinforced concrete structural skeleton during active construction',
        'deep underground foundation excavation with secant pile retaining walls, tiebacks and tower cranes',
        'civil engineering urban drainage and underground utility infrastructure trench network',
      ],
      shotLabels: ['Axonométrie ferraillage', 'Inspection drone', 'Maquette BIM 3D', 'Coupe technique'],
      shotEn: [
        'exploded structural axonometric cutaway showing isolated footings, ground beams, RC columns, slabs and rebar',
        'high-resolution drone aerial inspection view of active civil engineering construction site',
        'technical BIM 3D coordination model render with color-coded MEP ducts and structural framing',
        'detailed architectural and structural cross-section cutaway showing foundation layers and soil strata',
      ],
      styleLabels: ['Rendu BIM 3D', 'Chantier réel', 'Schéma technique', 'Ouvrage monumental'],
      styleEn: [
        'clean Navisworks and Revit BIM 3D visualization, crisp lighting, technical precision',
        'hyper-realistic civil engineering photography, crisp industrial details, realistic concrete formwork',
        'clear educational engineering illustration with clean linework and shaded structural components',
        'monumental infrastructure engineering aesthetic, dramatic scale and structural clarity',
      ],
      matTropicalEn: 'tropical climate civil engineering, heavy stormwater drainage channels, laterite soil stabilization, corrosion-resistant concrete',
      matTemperateEn: 'high-strength post-tensioned concrete, structural weathering steel, precision bolted steel connections',
    ),

    // 3: PAYSAGE
    SpecialtyData(
      name: 'Paysage',
      icon: Icons.park_outlined,
      defaultInputHint: 'Jardin tropical avec miroir d\'eau...',
      plotLabels: ['Parc & Berges', 'Jardin piscine', 'Toiture végétale', 'Place publique'],
      plotEn: [
        'urban waterfront public park with wooden boardwalks, tiered rain gardens and cycle paths',
        'luxury tropical resort courtyard with infinity lap pool, sunken firepit lounge and stepping stones',
        'bioclimatic rooftop garden terrace with wooden pergola, raised planters and panoramic city view',
        'contemporary civic plaza with geometric water mirrors, granite paving and sculptural benches',
      ],
      shotLabels: ['Plan masse aérien', 'Allée piétonne', 'Crépuscule éclairage', 'Bord de bassin'],
      shotEn: [
        'bird-eye aerial masterplan perspective showing circulation paths, zoning and tree canopy layers',
        'eye-level pedestrian pathway view dappled with warm sunlight filtering through foliage',
        'eye-level pedestrian pathway view dappled with warm sunlight filtering through foliage',
        'twilight landscape photography highlighting warm uplighting on trees and water reflections',
        'low-angle reflection view across still water basin towards landscaped pavilion',
      ],
      styleLabels: ['Oasis luxuriante', 'Minimalisme minéral', 'Scénographie nocturne', 'Écologique'],
      styleEn: [
        'lush multi-layered botanical sanctuary, rich foliage textures and tranquil water elements',
        'architectural minimalist landscape, clean gravel beds, monolithic stone planters and clipped hedges',
        'dramatic evening landscape lighting design, glowing bollards and illuminated tree canopies',
        'sustainable ecological landscape design, bioswales, permeable paving and biodiversity',
      ],
      matTropicalEn: 'equatorial tropical flora, royal palms, monstera, heliconia, crushed laterite paths, weathered iroko decking',
      matTemperateEn: 'temperate ornamental grasses, Japanese maples, architectural boulders, natural bluestone pavers',
    ),

    // 4: COUTURE
    SpecialtyData(
      name: 'Couture',
      icon: Icons.checkroom_outlined,
      defaultInputHint: 'Robe sculpturale origami noir & or...',
      plotLabels: ['Atelier couture', 'Défilé podium', 'Studio minimaliste', 'Gala tapis rouge'],
      plotEn: [
        'haute couture tailoring workshop, wooden dressmaker mannequin, pattern drafting table, warm atelier light',
        'high fashion runway catwalk show, dramatic architectural spotlighting, sleek dark floor reflections',
        'minimalist luxury fashion photography studio, softbox rim lighting, crisp fabric drape',
        'evening gala red-carpet look under warm golden ambient lights, dramatic shadows',
      ],
      shotLabels: ['Portrait 85mm', 'Macro tissage', 'Patron & Coupe', 'Lookbook dynamique'],
      shotEn: [
        'full-body editorial fashion portrait, 85mm lens, sharp garment silhouette and tailoring lines',
        'macro close-up on intricate stitching, structured pleats, lapels and bespoke fabric weave',
        'flat-lay fashion illustration and technical sewing pattern blueprint with measurements and fabric swatches',
        'avant-garde lookbook campaign shot, dynamic movement, sculpted garment structure',
      ],
      styleLabels: ['Origami sculptural', 'Noir & Broderie or', 'Éditorial nocturne', 'Tailoring pur'],
      styleEn: [
        'surrealist sculptural avant-garde fashion, architectural origami folds, gravity-defying silhouette',
        'deep matte black fabric paired with metallic gold thread embroidery and structured shoulders',
        'moody nocturnal luxury editorial, rich contrast and warm golden highlights',
        'monumental minimalist tailoring, heavy structured wool, raw linen and sharp geometric cuts',
      ],
      matTropicalEn: 'authentic African wax print textiles, woven raffia accents, rich silk, hand-dyed indigo cotton, gold filigree',
      matTemperateEn: 'fine Italian wool, structured organza, raw silk, tailored satin finish',
    ),
  ];

  String buildPrompt({bool surrealOverride = false}) {
    final current = specialties[specialtyIndex];
    final safePlot = plot < current.plotEn.length ? plot : 0;
    final safeShot = shot < current.shotEn.length ? shot : 0;
    final safeSty = sty < current.styleEn.length ? sty : 0;

    final customNote = _customIdeaCtrl.text.trim();
    final contextEn = current.plotEn[safePlot];
    final shotEn = current.shotEn[safeShot];
    final isSurrealActive = forceSurreal || surrealOverride || navIndex == 2;
    final effectiveStyle = isSurrealActive ? 0 : safeSty;
    final styleEn = current.styleEn[effectiveStyle];
    final matEn = tropical ? current.matTropicalEn : current.matTemperateEn;

    String surrealBoost = '';
    if (isSurrealActive) {
      final surrealBase = [
        'subtle surrealist atmosphere, poetic reflection, hyper-detailed photorealism',
        'dreamlike surrealist composition, monolithic floating planes, dramatic chiaroscuro',
        'zero-gravity surrealist vision, suspended architectural masses defying physics, ethereal horizon',
      ];
      final motifsEn = <String>[];
      if (selectedMotifs.contains(0)) motifsEn.add('endless mirror water reflection');
      if (selectedMotifs.contains(1)) motifsEn.add('levitating structural volume');
      if (selectedMotifs.contains(2)) motifsEn.add('golden equatorial mist and volumetric light rays');
      if (selectedMotifs.contains(3)) motifsEn.add('impossible escher-inspired spatial geometry');
      if (selectedMotifs.contains(4)) motifsEn.add('floating lush tropical flora');

      surrealBoost = [surrealBase[surrealLvl], ...motifsEn].join(', ');
    }

    final engTailOptions = [
      '--ar ${ratios[rat]} --v 6.1 --style raw',
      'composed in ${ratios[rat]} ratio, crisp photography, balanced global illumination, 8k',
      'ControlNet Canny and Depth lock, preserve input sketch geometry, ${ratios[rat]} frame',
    ];

    final out = <String>[
      if (customNote.isNotEmpty) customNote,
      contextEn,
      shotEn,
      styleEn,
      matEn,
      surrealBoost,
      engTailOptions[eng],
    ].where((s) => s.trim().isNotEmpty).toList();

    return out.join(', ');
  }

  void _copyPrompt(String prompt) {
    Clipboard.setData(ClipboardData(text: prompt));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Prompt copié dans le presse-papiers !',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: kGold,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _buildFiveCircularSpecialties() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(specialties.length, (idx) {
          final item = specialties[idx];
          final isSelected = specialtyIndex == idx;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  specialtyIndex = idx;
                  plot = 0;
                  shot = 0;
                  sty = 0;
                });
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? kGold.withOpacity(0.16) : kCircleBg,
                      border: Border.all(
                        color: isSelected ? kGold : Colors.white12,
                        width: isSelected ? 1.6 : 1.0,
                      ),
                    ),
                    child: Icon(
                      item.icon,
                      size: 24,
                      color: isSelected ? kGold : Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? kGold : Colors.white70,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentSpec = specialties[specialtyIndex];
    final prompt = buildPrompt();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E0E10),
        elevation: 0,
        title: const Text(
          'Archi-Prompt IA by P.-Müller',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: IndexedStack(
        index: navIndex,
        children: [
          // ONGLET 0 : ACCUEIL
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kGold.withOpacity(0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Archi-Prompt IA by P.-Müller',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Série cohérente • Parcelles urbaines • ${tropical ? "Climat tropical" : "Climat tempéré"}',
                      style: TextStyle(
                        color: kGold.withOpacity(0.85),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
                    Text(
                      'Série cohérente • Parcelles urbaines • ${tropical ? "Climat tropical" : "Climat tempéré"}',
                      style: TextStyle(
                        color: kGold.withOpacity(0.85),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                  // Barre de saisie rapide
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.white54, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _customIdeaCtrl,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: currentSpec.defaultInputHint,
                          hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send_rounded, color: kGold),
                      tooltip: 'Copier le prompt généré',
                      onPressed: () => _copyPrompt(prompt),
                    ),
                  ],
                ),
              ),

              _buildFiveCircularSpecialties(),

              GestureDetector(
                onTap: () {
                  setState(() {
                    forceSurreal = !forceSurreal;
                  });
                  _copyPrompt(buildPrompt());
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
                  decoration: BoxDecoration(
                    color: kCardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kGold.withOpacity(0.45)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${currentSpec.plotLabels[plot]} • ${forceSurreal ? "Rendu surréaliste" : currentSpec.styleLabels[sty]}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (!favorites.contains(prompt)) {
                              favorites.insert(0, prompt);
                            }
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Sauvegardé dans les favoris')),
                          );
                        },
                        child: const Icon(Icons.favorite, color: kGold, size: 22),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),
              const Text(
                'Styles rapides',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: currentSpec.styleLabels.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                ),
                itemBuilder: (context, i) {
                  final active = sty == i && !forceSurreal;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        forceSurreal = false;
                        sty = i;
                      });
                    },
                    child: Container(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: kCardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: active ? kGold : Colors.white12,
                          width: active ? 1.4 : 1.0,
                        ),
                      ),
                      child: Text(
                        currentSpec.styleLabels[i],
                        style: TextStyle(
                          color: active ? kGold : Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      prompt,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => _copyPrompt(prompt),
                      icon: const Icon(Icons.copy, color: Colors.black, size: 18),
                      label: const Text(
                        'COPIER LE PROMPT',
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kGold,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),

          // ONGLET 1 : PROMPTS
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildFiveCircularSpecialties(),
              _buildSectionTitle('Programme / Sujet (${currentSpec.name})'),
              _buildChipGroup(currentSpec.plotLabels, plot, (i) => setState(() => plot = i)),
              _buildSectionTitle('Cadrage & Vue technique'),
              _buildChipGroup(currentSpec.shotLabels, shot, (i) => setState(() => shot = i)),
              _buildSectionTitle('Matériaux & Style'),
              _buildChipGroup(currentSpec.styleLabels, sty, (i) => setState(() => sty = i)),
              _buildSectionTitle('Format & Moteur IA'),
              _buildChipGroup(ratios, rat, (i) => setState(() => rat = i)),
              const SizedBox(height: 8),
              _buildChipGroup(engines, eng, (i) => setState(() => eng = i)),
              const SizedBox(height: 16),
              SwitchListTile(
                tileColor: kCardBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: const Text('Contexte Climat Tropical'),
                activeColor: kGold,
                value: tropical,
                onChanged: (v) => setState(() => tropical = v),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _copyPrompt(prompt),
                icon: const Icon(Icons.copy, color: Colors.black),
                label: const Text('COPIER LE PROMPT', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGold,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),

          // ONGLET 2 : RENDU SURRÉALISTE
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildFiveCircularSpecialties(),
              const Text(
                'Rendu surréaliste',
                style: TextStyle(color: kGold, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Générez des visions architecturales, spatiales et artistiques affranchies de la gravité.',
                style: TextStyle(color: Colors.white60, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              _buildSectionTitle('Intensité onirique'),
              _buildChipGroup(surrealLevels, surrealLvl, (i) => setState(() => surrealLvl = i)),
              _buildSectionTitle('Motifs surréalistes'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(motifsLabels.length, (i) {
                  final active = selectedMotifs.contains(i);
                  return FilterChip(
                    label: Text(motifsLabels[i]),
                    selected: active,
                    selectedColor: kGold.withOpacity(0.25),
                    checkmarkColor: kGold,
                    onSelected: (v) => setState(() => v ? selectedMotifs.add(i) : selectedMotifs.remove(i)),
                  );
                }),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kGold.withOpacity(0.4)),
                ),
                child: Text(
                  buildPrompt(surrealOverride: true),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: Colors.white70),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _copyPrompt(buildPrompt(surrealOverride: true)),
                icon: const Icon(Icons.auto_awesome, color: Colors.black),
                label: const Text(
                  'COPIER LE RENDU SURRÉALISTE',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGold,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),

          // ONGLET 3 : FAVORIS
          favorites.isEmpty
              ? const Center(child: Text('Aucun prompt favori sauvegardé.', style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favorites.length,
                  itemBuilder: (context, idx) {
                    return Card(
                      color: kCardBg,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          favorites[idx],
                          style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: Colors.white70),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.copy, color: kGold),
                          onPressed: () => _copyPrompt(favorites[idx]),
                        ),
                      ),
                    );
                  },
                ),

          // ONGLET 4 : PROFIL
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const CircleAvatar(
                radius: 36,
                backgroundColor: kCardBg,
                child: Icon(Icons.architecture, color: kGold, size: 36),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Studio P.-Müller',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const Center(
                child: Text(
                  'Architecture • Design • BTP • Paysage • Couture',
                  style: TextStyle(fontSize: 12, color: kGold),
                ),
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                tileColor: kCardBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: const Text('Climat tropical par défaut'),
                subtitle: const Text('Adapte automatiquement les essences de bois, la végétation et le drainage'),
                activeColor: kGold,
                value: tropical,
                onChanged: (v) => setState(() => tropical = v),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navIndex,
        onTap: (i) => setState(() => navIndex = i),
        backgroundColor: const Color(0xFF141417),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kGold,
        unselectedItemColor: Colors.white54,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome_outlined),
            activeIcon: Icon(Icons.auto_awesome),
            label: 'Prompts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.blur_on),
            activeIcon: Icon(Icons.blur_circular),
            label: 'Rendu surréaliste',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favoris',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(color: kGold, fontWeight: FontWeight.w600, fontSize: 13),
      ),
    );
  }

  Widget _buildChipGroup(List<String> labels, int selectedIndex, ValueChanged<int> onSelect) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: List.generate(labels.length, (i) {
        final selected = selectedIndex == i;
        return ChoiceChip(
          label: Text(labels[i], style: const TextStyle(fontSize: 12)),
          selected: selected,
          selectedColor: kGold,
          backgroundColor: kCardBg,
          labelStyle: TextStyle(
            color: selected ? Colors.black : Colors.white70,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
          onSelected: (_) => onSelect(i),
        );
      }),
    );
  }
}
