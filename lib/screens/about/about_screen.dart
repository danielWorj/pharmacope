import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: CustomScrollView(
        slivers: [
          // ── Hero ──────────────────────────────────
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.forestGreen,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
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
                  Positioned(
                    right: -30,
                    top: -30,
                    child: Opacity(
                      opacity: 0.07,
                      child: Icon(Icons.local_florist,
                          size: 220, color: AppColors.mintGreen),
                    ),
                  ),
                  Positioned(
                    bottom: 30,
                    left: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.amber.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.amber.withOpacity(0.4),
                                width: 1.5),
                          ),
                          child: Text('🌿',
                              style: const TextStyle(fontSize: 28)),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'À propos',
                          style: TextStyle(
                            color: AppColors.cream,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'PlantMed — Phytothérapie Camerounaise',
                          style: TextStyle(
                            color: AppColors.cream.withOpacity(0.7),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.3),
                  ),
                ],
              ),
            ),
          ),

          // ── Contenu ───────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mission
                  _AboutCard(
                    index: 0,
                    icon: Icons.favorite_outline,
                    iconColor: AppColors.terracotta,
                    title: 'Notre mission',
                    content:
                        'PlantMed valorise et préserve le savoir ancestral de la phytothérapie camerounaise. '
                        'Notre objectif est de rendre accessibles, via la technologie, les remèdes naturels '
                        'utilisés depuis des générations par les guérisseurs traditionnels du Cameroun.',
                  ),

                  // Comment ça marche
                  _AboutCard(
                    index: 1,
                    icon: Icons.camera_alt_outlined,
                    iconColor: AppColors.forestGreen,
                    title: 'Comment ça fonctionne ?',
                    content:
                        'Prenez en photo une plante médicinale. Notre intelligence artificielle '
                        '(PlantNet) identifie l\'espèce botanique en quelques secondes, puis notre '
                        'base de données vous indique les maladies que cette plante peut soigner, '
                        'selon la médecine traditionnelle camerounaise.',
                  ),

                  // Avertissement
                  _DisclaimerCard().animate(delay: 250.ms).fadeIn(),

                  // Technologies
                  _AboutCard(
                    index: 3,
                    icon: Icons.code_outlined,
                    iconColor: AppColors.softBrown,
                    title: 'Technologies utilisées',
                    content: '',
                    child: Column(
                      children: [
                        _TechRow(
                            icon: '🤖',
                            label: 'PlantNet API',
                            detail: 'Identification botanique par IA'),
                        _TechRow(
                            icon: '🐍',
                            label: 'Python Flask',
                            detail: 'Backend & API REST'),
                        _TechRow(
                            icon: '🗄️',
                            label: 'MySQL',
                            detail: 'Base de données médicinales'),
                        _TechRow(
                            icon: '📱',
                            label: 'Flutter',
                            detail: 'Application mobile'),
                      ],
                    ),
                  ),

                  // Version
                  _VersionCard().animate(delay: 400.ms).fadeIn(),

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

// ─── Carte section ─────────────────────────────────────────
class _AboutCard extends StatelessWidget {
  final int index;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String content;
  final Widget? child;

  const _AboutCard({
    required this.index,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.content,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: iconColor,
                    ),
              ),
            ],
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              content,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(height: 1.6),
            ),
          ],
          if (child != null) ...[
            const SizedBox(height: 14),
            child!,
          ],
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 100))
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.15, end: 0);
  }
}

// ─── Avertissement médical ────────────────────────────────
class _DisclaimerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.amber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.amber.withOpacity(0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.amber.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.warning_amber_outlined,
                color: AppColors.amber, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Avertissement médical',
                  style: TextStyle(
                    color: AppColors.softBrown,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Les informations fournies par PlantMed sont à titre informatif uniquement. '
                  'Elles ne remplacent pas un avis médical professionnel. '
                  'Consultez toujours un professionnel de santé avant tout traitement.',
                  style: TextStyle(
                      color: AppColors.softBrown,
                      fontSize: 13,
                      height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Ligne technologie ─────────────────────────────────────
class _TechRow extends StatelessWidget {
  final String icon;
  final String label;
  final String detail;

  const _TechRow({
    required this.icon,
    required this.label,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                        fontSize: 14)),
                Text(detail,
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textLight)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Version ───────────────────────────────────────────────
class _VersionCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.forestGreen, AppColors.leafGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text('🌿', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PlantMed',
                  style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Version 1.0.0 · Cameroun',
                  style: TextStyle(
                      color: AppColors.cream.withOpacity(0.7), fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fait avec ❤️ pour valoriser nos plantes',
                  style: TextStyle(
                      color: AppColors.warmAmber,
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
