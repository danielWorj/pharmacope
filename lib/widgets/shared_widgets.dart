import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

// ─── Helper image asset ────────────────────────────────────
Widget buildAssetImage(
    String? imageName, {
      double? width,
      double? height,
      BoxFit fit = BoxFit.cover,
      String folder = 'plants',
    }) {
  if (imageName == null || imageName.isEmpty) {
    return _PlaceholderImage(width: width, height: height, folder: folder);
  }
  return Image.asset(
    'assets/$folder/$imageName',
    width: width, height: height, fit: fit,
    errorBuilder: (_, __, ___) =>
        _PlaceholderImage(width: width, height: height, folder: folder),
  );
}

class _PlaceholderImage extends StatelessWidget {
  final double? width;
  final double? height;
  final String folder;
  const _PlaceholderImage({this.width, this.height, required this.folder});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width, height: height,
      color: AppColors.paleGreen,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(folder == 'plants' ? Icons.eco : Icons.healing,
              size: 40, color: AppColors.mintGreen),
          const SizedBox(height: 6),
          Text(folder == 'plants' ? 'Plante' : 'Maladie',
              style: const TextStyle(color: AppColors.mintGreen, fontSize: 11)),
        ],
      ),
    );
  }
}

// ─── Carte plante ──────────────────────────────────────────
class PlanteCard extends StatelessWidget {
  final Plante plante;
  final VoidCallback onTap;
  final int index;

  const PlanteCard({
    super.key,
    required this.plante,
    required this.onTap,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: 1.0,
        duration: Duration(milliseconds: 300 + index * 80),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                child: buildAssetImage(plante.image,
                    width: 110, height: 110, folder: 'plants'),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plante.nom,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.forestGreen,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        plante.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      if (plante.maladies.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          children: plante.maladies.take(2).map((m) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.paleGreen,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(m.nom,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.forestGreen,
                                      fontWeight: FontWeight.w600)),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Icon(Icons.chevron_right, color: AppColors.mintGreen),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Carte maladie ─────────────────────────────────────────
class MaladieCard extends StatelessWidget {
  final Maladie maladie;
  final VoidCallback onTap;
  final int index;

  const MaladieCard({
    super.key,
    required this.maladie,
    required this.onTap,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 16,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
              child: buildAssetImage(maladie.image,
                  width: 110, height: 110, folder: 'diseases'),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      maladie.nom,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.terracotta,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(maladie.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right, color: AppColors.terracotta),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Section header ────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const SectionHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
            ),
        ],
      ),
    );
  }
}

// ─── Loading card (sans shimmer) ───────────────────────────
class LoadingCard extends StatefulWidget {
  const LoadingCard({super.key});
  @override
  State<LoadingCard> createState() => _LoadingCardState();
}

class _LoadingCardState extends State<LoadingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 0.7).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        height: 110,
        decoration: BoxDecoration(
          color: AppColors.paleGreen.withOpacity(_anim.value),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

// ─── Tag badge ─────────────────────────────────────────────
class TagBadge extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? textColor;

  const TagBadge({super.key, required this.label, this.color, this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color ?? AppColors.paleGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 12,
              color: textColor ?? AppColors.forestGreen,
              fontWeight: FontWeight.w600)),
    );
  }
}