import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';
import '../../widgets/shared_widgets.dart';
import '../detection/detection_screen.dart';
import '../search/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  List<Plante> _plantes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final plantes = await _api.getPlantes();
      setState(() {
        _plantes = plantes.take(4).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: CustomScrollView(
        slivers: [
          // ── Hero AppBar ──────────────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.forestGreen,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Fond dégradé
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0D2B1E),
                          AppColors.forestGreen,
                          Color(0xFF2D6A4F),
                        ],
                      ),
                    ),
                  ),
                  // Pattern feuilles décoratives
                  Positioned(
                    right: -20,
                    top: -20,
                    child: Opacity(
                      opacity: 0.08,
                      child: Icon(Icons.eco,
                          size: 200, color: AppColors.mintGreen),
                    ),
                  ),
                  Positioned(
                    left: -30,
                    bottom: 20,
                    child: Opacity(
                      opacity: 0.05,
                      child: Icon(Icons.local_florist,
                          size: 160, color: AppColors.cream),
                    ),
                  ),
                  // Contenu hero
                  Positioned(
                    bottom: 30,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.amber.withOpacity(0.4)),
                          ),
                          child: Text(
                            '🌿  Phytothérapie Camerounaise',
                            style: TextStyle(
                              color: AppColors.warmAmber,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'PlantMed',
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                            color: AppColors.cream,
                            letterSpacing: -1,
                          ),
                        ),
                        Text(
                          'La nature soigne,\nla science guide.',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.cream.withOpacity(0.75),
                            height: 1.4,
                          ),
                        ),
                      ],
                    )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Actions rapides ──────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.camera_alt_outlined,
                          label: 'Détecter',
                          subtitle: 'Scanner une plante',
                          color: AppColors.forestGreen,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const DetectionScreen()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.search_outlined,
                          label: 'Explorer',
                          subtitle: 'Plantes & maladies',
                          color: AppColors.terracotta,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SearchScreen()),
                          ),
                        ),
                      ),
                    ],
                  )
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 500.ms)
                      .slideY(begin: 0.2, end: 0),
                ),

                // ── Stats rapides ────────────────────────
                _StatsRow(plantes: _plantes).animate().fadeIn(delay: 350.ms),

                // ── Plantes récentes ─────────────────────
                const SectionHeader(
                  title: 'Plantes du catalogue',
                  subtitle: 'Remèdes naturels référencés',
                ),

                if (_loading)
                  ...List.generate(3, (_) => const LoadingCard())
                else if (_plantes.isEmpty)
                  _EmptyState()
                else
                  ..._plantes.asMap().entries.map((e) => PlanteCard(
                        plante: e.value,
                        index: e.key,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PlanteDetailScreen(plante: e.value),
                          ),
                        ),
                      )),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Carte action rapide ───────────────────────────────────
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.white, size: 26),
            ),
            const SizedBox(height: 14),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: AppColors.white.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Ligne de stats ────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final List<Plante> plantes;
  const _StatsRow({required this.plantes});

  @override
  Widget build(BuildContext context) {
    final totalMaladies = plantes.fold<int>(
        0, (sum, p) => sum + p.maladies.length);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.paleGreen.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            _StatItem(value: '${plantes.length}+', label: 'Plantes'),
            _Divider(),
            _StatItem(value: '$totalMaladies+', label: 'Traitements'),
            _Divider(),
            _StatItem(value: '100%', label: 'Naturel'),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.forestGreen)),
          Text(label,
              style: TextStyle(fontSize: 12, color: AppColors.textLight)),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
      width: 1, height: 36, color: AppColors.mintGreen.withOpacity(0.3));
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.eco_outlined, size: 64, color: AppColors.mintGreen),
          const SizedBox(height: 16),
          Text('Aucune plante pour l\'instant',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Commencez par ajouter des plantes via l\'administration.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

// ─── Écran détail plante (importé ici pour simplicité) ─────
class PlanteDetailScreen extends StatelessWidget {
  final Plante plante;
  const PlanteDetailScreen({super.key, required this.plante});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.forestGreen,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: AppColors.white),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  buildAssetImage(plante.image,
                      folder: 'plants', fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.forestGreen.withOpacity(0.85),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plante.nom,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TagBadge(
                          label: '${plante.maladies.length} traitement(s)',
                          color: AppColors.amber.withOpacity(0.9),
                          textColor: AppColors.darkBrown,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  _DetailSection(
                    icon: Icons.info_outline,
                    title: 'Description',
                    child: Text(
                      plante.description.isNotEmpty
                          ? plante.description
                          : 'Aucune description disponible.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Maladies traitées
                  _DetailSection(
                    icon: Icons.healing_outlined,
                    title: 'Maladies traitées',
                    child: plante.maladies.isEmpty
                        ? Text('Aucune maladie associée.',
                            style: Theme.of(context).textTheme.bodyMedium)
                        : Column(
                            children: plante.maladies
                                .asMap()
                                .entries
                                .map((e) => _MaladieListItem(
                                      maladie: e.value,
                                      index: e.key,
                                    ))
                                .toList(),
                          ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _DetailSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.paleGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: AppColors.forestGreen),
              ),
              const SizedBox(width: 10),
              Text(title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.forestGreen,
                      )),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _MaladieListItem extends StatelessWidget {
  final Maladie maladie;
  final int index;

  const _MaladieListItem({required this.maladie, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.paleGreen),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.terracotta.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: AppColors.terracotta,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  maladie.nom,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkBrown,
                    fontSize: 14,
                  ),
                ),
                if (maladie.description.isNotEmpty)
                  Text(
                    maladie.description,
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textLight),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 80))
        .fadeIn()
        .slideX(begin: 0.1, end: 0);
  }
}
