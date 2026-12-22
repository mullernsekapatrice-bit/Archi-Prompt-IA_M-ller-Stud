import 'dart:math';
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
  int navIndex = 0; // 0: Accueil, 1: Prompts, 2: Rendu surréaliste, 3: Favoris, 4: Profil
  int specialtyIndex = 0; // 0: Archi, 1: Intérieur, 2: BTP, 3: Paysage, 4: Couture

  int plot = 0;
  int shot = 0;
  int sty = 0;
  int rat = 0;
  int eng = 0;

  int btpPhase = 0; // 0: Semelles, 1: Socles, 2: Longrines, 3: Élévation, 4: Dalle, 5: Toiture
  int coutureMode = 0; // 0: Stylisme, 1: Modélisme Patron, 2: Moulage Mannequin, 3: Défilé

  bool tropical = true;
  bool forceSurreal = false;
  int surrealLvl = 0;
  final Set<int> selectedMotifs = {};

  String? generatedImageUrl;
  int imageSeed = 42;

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

  final List<String> btpPhaseLabels = [
    '1. Semelles',
    '2. Socles',
    '3. Longrines',
    '4. Élévation',
    '5. Dalle',
    '6. Toiture',
  ];

  final List<String> btpPhaseEn = [
    'active construction site foundation excavation trench, lean concrete blinding layer, isolated reinforced concrete pad footings (semelles isolées) with exposed steel rebar cages and starter bars',
    'reinforced concrete foundation pedestals and starter columns (socles et amorces de poteaux) emerging from footings, wooden formwork and vertical steel reinforcement bars',
    'reinforced concrete ground tie beams (longrines de redressement) connecting foundation pedestals, timber shuttering, compacted laterite backfill between foundation grid',
    'superstructure masonry elevation stage, hollow concrete block walls (agglos), reinforced concrete column formwork, window lintels and horizontal tie beams',
    'reinforced concrete floor slab construction (dalle pleine et plancher hourdis), dense steel rebar mesh grid, formwork props and shoring jacks before concrete pouring',
    'roofing construction stage, structural steel and treated timber roof trusses (charpente), ribbed aluminum roofing sheets and rainwater gutter installation',
  ];

  final List<String> coutureModeLabels = [
    'Croquis Styliste',
    'Patron Modéliste',
    'Moulage Mannequin',
    'Défilé & Lookbook',
  ];

  final List<String> coutureModeEn = [
    'fashion designer expressive watercolor and ink croquis illustration, elongated silhouette, garment drape annotations and fabric swatches on textured paper',
    'technical fashion pattern-making flat-lay blueprint (patronage couture), 2D sewing pattern pieces with dart lines, seam allowances, grainline arrows, tailor chalk and measuring tape',
    'haute couture draping on wooden dressmaker mannequin (moulage sur buste), pinned muslin toile and structured fabric folds in sunlit atelier',
    'luxury editorial runway lookbook photography, bespoke tailored silhouette, crisp garment construction and dramatic studio lighting',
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
      defaultInputHint: 'Ferraillage semelles et longrines chantier R+3...',
      plotLabels: ['Bâtiment R+2/R+3', 'Villa résidentielle', 'Ouvrage génie civil', 'Hangar industriel'],
      plotEn: [
        'multi-story R+3 reinforced concrete building construction site',
        'modern residential villa structural frame construction site',
        'civil engineering reinforced concrete infrastructure worksite',
        'industrial warehouse reinforced concrete and steel structure site',
      ],
      shotLabels: ['Vue chantier 3/4', 'Inspection drone', 'Axonométrie technique', 'Détail ferraillage'],
      shotEn: [        'realistic eye-level construction site photography, clear structural details, natural daylight',
        'high-resolution drone aerial inspection view of active construction site layout',
        'exploded 3D structural axonometric cutaway diagram showing concrete and rebar assembly',
        'close-up engineering inspection shot on steel reinforcement ties, concrete formwork and alignment',
      ],
      styleLabels: ['Photo chantier réel', 'Maquette BIM 3D', 'Schéma pédagogique', 'Ingénierie monumentale'],
      styleEn: [
        'hyper-realistic civil engineering site photography, crisp concrete texture, safety barriers, documentary clarity',
        'clean Revit and Navisworks BIM 3D structural coordination render, crisp lighting',
        'clear educational construction detail illustration with clean shaded structural layers',
        'monumental engineering photography, dramatic scale and structural precision',
      ],
      matTropicalEn: 'tropical climate construction site, red laterite earth, tropical sunlight, corrugated site fencing',
      matTemperateEn: 'standard European construction site, steel scaffolding, high-strength concrete',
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
      defaultInputHint: 'Patron et robe sculpturale en pagne wax & or...',
      plotLabels: ['Robe de soirée', 'Ensemble tailleur', 'Tenue traditionnelle', 'Manteau structuré'],
      plotEn: [
        'haute couture sculptural evening gown with architectural pleats and fitted bodice',
        'bespoke contemporary tailored blazer suit with sharp lapels and structured shoulders',
        'modern luxury African ceremonial outfit blending heritage craftsmanship and contemporary cut',
        'avant-garde structured coat with origami collar and geometric seam lines',
      ],
      shotLabels: ['Vue face complète', 'Détail coupe & pince', 'Mise à plat technique', 'Profil sculptural'],
      shotEn: [
        'full-view studio presentation showing complete garment silhouette and proportions',
        'close-up detail on precision tailoring seams, darts, pleats and handcrafted embroidery',
        'overhead flat-lay technical fashion layout with pattern blocks, scissors and fabric swatches',
        'three-quarter angle highlighting volume, drape and structural construction',
      ],
      styleLabels: ['Origami sculptural', 'Noir & Broderie or', 'Éditorial atelier', 'Minimalisme pur'],
      styleEn: [
        'sculptural avant-garde fashion design, architectural folds, crisp garment structure',
        'deep matte black fabric paired with metallic gold thread embroidery and refined finish',
        'warm sunlit haute couture atelier aesthetic, authentic tailoring craftsmanship',
        'clean minimalist luxury fashion design, pure lines and impeccable fit',
      ],
      matTropicalEn: 'authentic vibrant African wax print fabric, woven raffia trim, raw silk, gold filigree',
      matTemperateEn: 'fine Italian wool, structured organza, heavy satin, crisp linen',
    ),
  ];

  String buildPrompt({bool surrealOverride = false, bool cleanForImageApi = false}) {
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

    String specialtyExtra = '';
    if (specialtyIndex == 2) {
      specialtyExtra = btpPhaseEn[btpPhase];
    } else if (specialtyIndex == 4) {
      specialtyExtra = coutureModeEn[coutureMode];
    }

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
      cleanForImageApi ? 'photorealistic, ultra detailed, 8k resolution' : '--ar ${ratios[rat]} --v 6.1 --style raw',
      'composed in ${ratios[rat]} ratio, crisp photography, balanced global illumination, 8k',
      'ControlNet Canny and Depth lock, preserve input sketch geometry, ${ratios[rat]} frame',
    ];

    final out = <String>[
      if (customNote.isNotEmpty) customNote,
      if (specialtyExtra.isNotEmpty) specialtyExtra,
      contextEn,
      shotEn,
      styleEn,
      matEn,
      surrealBoost,
      engTailOptions[eng],
    ].where((s) => s.trim().isNotEmpty).toList();

    return out.join(', ');
  }

  void _generateRenderImage({bool surrealOverride = false}) {
    final cleanPrompt = buildPrompt(surrealOverride: surrealOverride, cleanForImageApi: true);
    final encoded = Uri.encodeComponent(cleanPrompt);
    final newSeed = Random().nextInt(999999);

    int width = 1024;
    int height = 576;
    if (ratios[rat] == '1:1') {
      width = 768;
      height = 768;
    } else if (ratios[rat] == '9:16') {
      width = 576;
      height = 1024;
    } else if (ratios[rat] == '4:3') {
      width = 896;
      height = 672;
    }

    setState(() {
      imageSeed = newSeed;
      generatedImageUrl =
          'https://pollinations.ai';
    });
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

      Widget _buildImagePreviewCard({bool surrealOverride = false}) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kGold.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: kGold, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Moteur de Rendu Visuel IA',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              if (generatedImageUrl != null)
                IconButton(
                  icon: const Icon(Icons.refresh, color: kGold, size: 20),
                  tooltip: 'Générer une autre variante',
                  onPressed: () => _generateRenderImage(surrealOverride: surrealOverride),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () => _generateRenderImage(surrealOverride: surrealOverride),
            icon: const Icon(Icons.image_outlined, color: Colors.black, size: 20),
            label: Text(
              surrealOverride ? 'GÉNÉRER LE RENDU SURRÉALISTE' : 'GÉNÉRER L\'IMAGE IA',
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: kGold,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          if (generatedImageUrl != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                generatedImageUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 220,
                    color: const Color(0xFF121214),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: kGold),
                        SizedBox(height: 12),
                        Text(
                          'Calcul du rendu IA en cours...',
                          style: TextStyle(color: kGold, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    color: const Color(0xFF121214),
                    child: const Text(
                      'Impossible de charger l\'image. Vérifiez votre connexion Internet.',
                      style: TextStyle(color: Colors.redAccent, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ),
          ],
        ],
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

  Widget _buildSpecialtyTools() {
    if (specialtyIndex == 2) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kCardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kGold.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.layers_outlined, color: kGold, size: 18),
                SizedBox(width: 8),
                Text(
                  'Étapes de réalisation chantier (Phasing)',
                  style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildChipGroup(btpPhaseLabels, btpPhase, (i) => setState(() => btpPhase = i)),
          ],
        ),
      );
    }

    if (specialtyIndex == 4) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kCardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kGold.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.content_cut, color: kGold, size: 18),
                SizedBox(width: 8),
                Text(
                  'Outils Styliste & Modéliste',
                  style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildChipGroup(coutureModeLabels, coutureMode, (i) => setState(() => coutureMode = i)),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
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
                      'Studio IA • Chantier BTP • Stylisme • ${tropical ? "Climat tropical" : "Climat tempéré"}',
                      style: TextStyle(
                        color: kGold.withOpacity(0.85),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
const Icon(Icons.edit_note, color: kGold, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _customIdeaCtrl,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white, fontSize: 13.5),
                        decoration: InputDecoration(
                          hintText: currentSpec.defaultInputHint,
                          hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    if (_customIdeaCtrl.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white54, size: 18),
                        onPressed: () {
                          _customIdeaCtrl.clear();
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ),

              // Les 5 spécialités circulaires
              _buildFiveCircularSpecialties(),

              // Outils spécifiques (BTP Phasing ou Couture)
              _buildSpecialtyTools(),

              // Paramètres rapides
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Contexte & Projet',
                      style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    _buildChipGroup(currentSpec.plotLabels, plot, (i) => setState(() => plot = i)),
                    const SizedBox(height: 14),
                    const Text(
                      'Cadrage & Vue',
                      style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    _buildChipGroup(currentSpec.shotLabels, shot, (i) => setState(() => shot = i)),
                    const SizedBox(height: 14),
                    const Text(
                      'Direction Artistique',
                      style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    _buildChipGroup(currentSpec.styleLabels, sty, (i) => setState(() => sty = i)),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: kGold,
                      title: const Text(
                        'Adaptation Climat Tropical',
                        style: TextStyle(color: Colors.white, fontSize: 13.5),
                      ),
                      subtitle: const Text(
                        'Végétation équatoriale, brise-soleil, matériaux locaux',
                        style: TextStyle(color: Colors.white54, fontSize: 11.5),
                      ),
                      value: tropical,
                      onChanged: (val) => setState(() => tropical = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Carte du prompt généré
              _buildPromptOutputCard(prompt),

              // Carte de génération d'image IA
              _buildImagePreviewCard(surrealOverride: false),
              const SizedBox(height: 24),
            ],
          ),

          // ONGLET 1 : PROMPTS AVANCÉS & MOTEURS
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Paramètres Avancés de Rendu',
                style: TextStyle(color: kGold, fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Format d\'image (Aspect Ratio)',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    _buildChipGroup(ratios, rat, (i) => setState(() => rat = i)),
                    const SizedBox(height: 16),
                    const Text(
                      'Moteur IA Cible',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    _buildChipGroup(engines, eng, (i) => setState(() => eng = i)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildPromptOutputCard(prompt),
              const SizedBox(height: 24),
            ],
          ),

          // ONGLET 2 : STUDIO SURRÉALISTE
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kGold.withOpacity(0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_fix_high, color: kGold),
                        SizedBox(width: 8),
                        Text(
                          'Laboratoire Surréaliste',
                          style: TextStyle(color: kGold, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Transformez vos concepts architecturaux et designs en visions oniriques.',
                      style: TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Intensité Surréaliste',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    _buildChipGroup(surrealLevels, surrealLvl, (i) => setState(() => surrealLvl = i)),
                    const SizedBox(height: 14),
                    const Text(
                      'Motifs Oniriques (Multi-sélection)',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(motifsLabels.length, (i) {
                        final active = selectedMotifs.contains(i);
                        return FilterChip(
                          label: Text(motifsLabels[i]),
                          selected: active,
                          selectedColor: kGold,
                          backgroundColor: kCircleBg,
                          labelStyle: TextStyle(
                            color: active ? Colors.black : Colors.white70,
                            fontSize: 12,
                            fontWeight: active ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (val) {
                            setState(() {
                              if (val) {
                                selectedMotifs.add(i);
                              } else {
                                selectedMotifs.remove(i);
                              }
                            });
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildPromptOutputCard(buildPrompt(surrealOverride: true)),
              _buildImagePreviewCard(surrealOverride: true),
              const SizedBox(height: 24),
            ],
          ),

          // ONGLET 3 : FAVORIS
          favorites.isEmpty
              ? const Center(
                  child: Text(
                    'Aucun prompt sauvegardé pour le moment.',
                    style: TextStyle(color: Colors.white54),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final fav = favorites[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: kCardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fav,
                            style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.4),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () => _copyPrompt(fav),
                                icon: const Icon(Icons.copy, color: kGold, size: 16),
                                label: const Text('Copier', style: TextStyle(color: kGold)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                onPressed: () {
                                  setState(() {
                                    favorites.removeAt(index);
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

          // ONGLET 4 : PROFIL & À PROPOS
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kGold.withOpacity(0.45)),
                ),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 34,
                      backgroundColor: kCircleBg,
                      child: Icon(Icons.architecture, color: kGold, size: 34),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Archi-Prompt IA by P.-Müller',
                      style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Suite Créative : Archi • Intérieur • BTP • Paysage • Couture',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kGold.withOpacity(0.85), fontSize: 12.5),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white12),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem('Spécialités', '5'),
                        _buildStatItem('Favoris', '${favorites.length}'),
                        _buildStatItem('Version', '1.0'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navIndex,
        onTap: (idx) => setState(() => navIndex = idx),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF141416),
        selectedItemColor: kGold,
        unselectedItemColor: Colors.white54,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.tune), label: 'Prompts'),
          BottomNavigationBarItem(icon: Icon(Icons.auto_fix_high), label: 'Surréaliste'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: 'Favoris'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildChipGroup(List<String> items, int selectedIndex, ValueChanged<int> onSelected) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(items.length, (i) {
        final isSelected = selectedIndex == i;
        return ChoiceChip(
          label: Text(items[i]),
          selected: isSelected,
          selectedColor: kGold,
          backgroundColor: kCircleBg,
          side: BorderSide(color: isSelected ? kGold : Colors.white12),
          labelStyle: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          onSelected: (_) => onSelected(i),
        );
      }),
    );
  }

  Widget _buildPromptOutputCard(String promptText) {
    final isSaved = favorites.contains(promptText);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141417),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kGold.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PROMPT IA GÉNÉRÉ',
                style: TextStyle(
                  color: kGold,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: kGold,
                      size: 20,
                    ),
                    tooltip: 'Sauvegarder en favori',
                    onPressed: () {
                      setState(() {
                        if (isSaved) {
                          favorites.remove(promptText);
                        } else {
                          favorites.add(promptText);
                        }
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: kGold, size: 20),
                    tooltip: 'Copier le prompt',
                    onPressed: () => _copyPrompt(promptText),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          SelectableText(
            promptText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(color: kGold, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }
}
