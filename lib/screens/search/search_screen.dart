import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../home/home_screen.dart';

// ══════════════════════════════════════════════
//  SEARCH SCREEN (TabBar principal)
// ══════════════════════════════════════════════

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: const Text('Explorer'),
        backgroundColor: AppColors.forestGreen,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.amber,
          indicatorWeight: 3,
          labelColor: AppColors.cream,
          unselectedLabelColor: AppColors.cream.withOpacity(0.55),
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.5,
          ),
          tabs: const [
            Tab(icon: Icon(Icons.eco_outlined, size: 18), text: 'Plantes'),
            Tab(icon: Icon(Icons.healing_outlined, size: 18), text: 'Maladies'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _PlantesList(),
          _MaladiesList(),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════
//  LISTE DES PLANTES
// ══════════════════════════════════════════════

class _PlantesList extends StatefulWidget {
  const _PlantesList();

  @override
  State<_PlantesList> createState() => _PlantesListState();
}

class _PlantesListState extends State<_PlantesList>
    with AutomaticKeepAliveClientMixin {
  final ApiService _api = ApiService();
  final TextEditingController _searchCtrl = TextEditingController();
  List<Plante> _all = [];
  List<Plante> _filtered = [];
  bool _loading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadPlantes();
    _searchCtrl.addListener(_filter);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPlantes() async {
    try {
      final plantes = await _api.getPlantes();
      setState(() {
        _all = plantes;
        _filtered = plantes;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  void _filter() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _all
          .where((p) =>
              p.nom.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        // ── Barre de recherche ──────────────────────
        _SearchBar(controller: _searchCtrl, hint: 'Rechercher une plante…'),

        // ── Compteur ───────────────────────────────
        if (!_loading)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Text(
                  '${_filtered.length} plante(s)',
                  style: TextStyle(
                      color: AppColors.textLight,
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),

        // ── Liste ───────────────────────────────────
        Expanded(
          child: _loading
              ? ListView.builder(
                  itemCount: 5,
                  itemBuilder: (_, __) => const LoadingCard(),
                )
              : _filtered.isEmpty
                  ? _EmptySearch(query: _searchCtrl.text)
                  : RefreshIndicator(
                      onRefresh: _loadPlantes,
                      color: AppColors.forestGreen,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: _filtered.length,
                        itemBuilder: (_, i) => PlanteCard(
                          plante: _filtered[i],
                          index: i,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PlanteDetailScreen(plante: _filtered[i]),
                            ),
                          ),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════
//  LISTE DES MALADIES
// ══════════════════════════════════════════════

class _MaladiesList extends StatefulWidget {
  const _MaladiesList();

  @override
  State<_MaladiesList> createState() => _MaladiesListState();
}

class _MaladiesListState extends State<_MaladiesList>
    with AutomaticKeepAliveClientMixin {
  final ApiService _api = ApiService();
  final TextEditingController _searchCtrl = TextEditingController();
  List<Maladie> _all = [];
  List<Maladie> _filtered = [];
  bool _loading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadMaladies();
    _searchCtrl.addListener(_filter);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMaladies() async {
    try {
      final maladies = await _api.getMaladies();
      setState(() {
        _all = maladies;
        _filtered = maladies;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  void _filter() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _all
          .where((m) =>
              m.nom.toLowerCase().contains(q) ||
              m.description.toLowerCase().contains(q))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        _SearchBar(controller: _searchCtrl, hint: 'Rechercher une maladie…'),

        if (!_loading)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Text(
                  '${_filtered.length} maladie(s)',
                  style: TextStyle(
                      color: AppColors.textLight,
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),

        Expanded(
          child: _loading
              ? ListView.builder(
                  itemCount: 5,
                  itemBuilder: (_, __) => const LoadingCard(),
                )
              : _filtered.isEmpty
                  ? _EmptySearch(query: _searchCtrl.text)
                  : RefreshIndicator(
                      onRefresh: _loadMaladies,
                      color: AppColors.terracotta,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: _filtered.length,
                        itemBuilder: (_, i) => MaladieCard(
                          maladie: _filtered[i],
                          index: i,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  MaladieDetailScreen(maladie: _filtered[i]),
                            ),
                          ),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════
//  DÉTAIL MALADIE
// ══════════════════════════════════════════════

class MaladieDetailScreen extends StatefulWidget {
  final Maladie maladie;
  const MaladieDetailScreen({super.key, required this.maladie});

  @override
  State<MaladieDetailScreen> createState() => _MaladieDetailScreenState();
}

class _MaladieDetailScreenState extends State<MaladieDetailScreen> {
  final ApiService _api = ApiService();
  List<Plante> _plantes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPlantes();
  }

  Future<void> _loadPlantes() async {
    try {
      final plantes = await _api.getPlantesByMaladie(widget.maladie.id);
      setState(() {
        _plantes = plantes;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maladie = widget.maladie;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: CustomScrollView(
        slivers: [
          // ── Hero ────────────────────────────────────
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.terracotta,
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
                  buildAssetImage(maladie.image,
                      folder: 'diseases', fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.terracotta.withOpacity(0.9),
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
                          maladie.nom,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TagBadge(
                          label:
                              '${_plantes.length} remède(s) naturel(s)',
                          color: AppColors.white.withOpacity(0.2),
                          textColor: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Contenu ─────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  _MaladieSection(
                    icon: Icons.info_outline,
                    title: 'À propos de cette maladie',
                    iconColor: AppColors.terracotta,
                    child: Text(
                      maladie.description.isNotEmpty
                          ? maladie.description
                          : 'Aucune description disponible.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Plantes qui soignent
                  _MaladieSection(
                    icon: Icons.eco_outlined,
                    title: 'Plantes qui soignent',
                    iconColor: AppColors.forestGreen,
                    child: _loading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.forestGreen,
                            ),
                          )
                        : _plantes.isEmpty
                            ? Text('Aucune plante associée.',
                                style: Theme.of(context).textTheme.bodyMedium)
                            : Column(
                                children: _plantes
                                    .asMap()
                                    .entries
                                    .map((e) => _PlanteRemede(
                                          plante: e.value,
                                          index: e.key,
                                          onTap: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => PlanteDetailScreen(
                                                  plante: e.value),
                                            ),
                                          ),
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

// ─── Section détail maladie ────────────────────────────────
class _MaladieSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconColor;
  final Widget child;

  const _MaladieSection({
    required this.icon,
    required this.title,
    required this.iconColor,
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
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 10),
              Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: iconColor)),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

// ─── Item plante remède ────────────────────────────────────
class _PlanteRemede extends StatelessWidget {
  final Plante plante;
  final int index;
  final VoidCallback onTap;

  const _PlanteRemede({
    required this.plante,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.paleGreen.withOpacity(0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.mintGreen.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: buildAssetImage(
                plante.image,
                width: 52,
                height: 52,
                folder: 'plants',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plante.nom,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.forestGreen,
                      fontSize: 14,
                    ),
                  ),
                  if (plante.description.isNotEmpty)
                    Text(
                      plante.description,
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textLight),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                color: AppColors.mintGreen, size: 20),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: index * 80))
        .fadeIn()
        .slideX(begin: 0.1, end: 0);
  }
}

// ─── Composants partagés ───────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const _SearchBar({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: AppColors.textLight, fontSize: 14),
          prefixIcon:
              Icon(Icons.search, color: AppColors.mintGreen, size: 20),
          filled: true,
          fillColor: AppColors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AppColors.paleGreen),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AppColors.paleGreen),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                BorderSide(color: AppColors.mintGreen, width: 1.5),
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear,
                      color: AppColors.textLight, size: 18),
                  onPressed: () => controller.clear(),
                )
              : null,
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  final String query;
  const _EmptySearch({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 56, color: AppColors.mintGreen),
            const SizedBox(height: 16),
            Text(
              query.isEmpty ? 'Aucun résultat' : 'Aucun résultat pour "$query"',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppColors.textMedium),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
