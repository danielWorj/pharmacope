import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../home/home_screen.dart';

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  final ApiService _api = ApiService();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  DetectionResult? _result;
  bool _loading = false;
  String? _error;

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source, imageQuality: 85, maxWidth: 1024,
    );
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
        _result = null;
        _error = null;
      });
    }
  }

  Future<void> _detecter() async {
    if (_selectedImage == null) return;
    setState(() { _loading = true; _error = null; _result = null; });
    try {
      final result = await _api.detecterPlante(_selectedImage!);
      setState(() { _result = result; _loading = false; });
    } catch (e) {
      setState(() { _error = 'Erreur : $e'; _loading = false; });
    }
  }

  void _reset() {
    setState(() {
      _selectedImage = null; _result = null; _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: const Text('Détecter une plante'),
        backgroundColor: AppColors.forestGreen,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_selectedImage != null)
            IconButton(icon: const Icon(Icons.refresh), onPressed: _reset),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ImageZone(
              image: _selectedImage,
              onCamera: () => _pickImage(ImageSource.camera),
              onGallery: () => _pickImage(ImageSource.gallery),
            ),
            const SizedBox(height: 20),

            if (_selectedImage != null && !_loading)
              ElevatedButton.icon(
                onPressed: _detecter,
                icon: const Icon(Icons.search, size: 20),
                label: const Text('Analyser la plante'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.forestGreen,
                  foregroundColor: AppColors.cream,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),

            if (_loading) _LoadingWidget(),
            if (_error != null) _ErrorCard(message: _error!),
            if (_result != null) _ResultCard(result: _result!),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─── Zone image ────────────────────────────────────────────
class _ImageZone extends StatelessWidget {
  final File? image;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  const _ImageZone({required this.image, required this.onCamera, required this.onGallery});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        color: image != null ? Colors.transparent : AppColors.paleGreen.withOpacity(0.4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: image != null ? AppColors.forestGreen : AppColors.mintGreen.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: image != null
            ? Stack(
          fit: StackFit.expand,
          children: [
            Image.file(image!, fit: BoxFit.cover),
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.all(10),
                color: AppColors.forestGreen.withOpacity(0.7),
                child: const Text(
                  '✓  Image sélectionnée',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.cream, fontSize: 13),
                ),
              ),
            ),
          ],
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.mintGreen.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.eco_outlined,
                  size: 52, color: AppColors.forestGreen),
            ),
            const SizedBox(height: 16),
            const Text('Photographiez une plante',
                style: TextStyle(color: AppColors.forestGreen,
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text('Cadrez bien les feuilles ou la fleur.',
                style: TextStyle(color: AppColors.textLight, fontSize: 13)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PickButton(icon: Icons.camera_alt_outlined,
                    label: 'Caméra', onTap: onCamera,
                    color: AppColors.forestGreen),
                const SizedBox(width: 16),
                _PickButton(icon: Icons.photo_library_outlined,
                    label: 'Galerie', onTap: onGallery,
                    color: AppColors.softBrown),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PickButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _PickButton({required this.icon, required this.label,
    required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3),
              blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.cream, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(color: AppColors.cream,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ─── Loader ────────────────────────────────────────────────
class _LoadingWidget extends StatefulWidget {
  @override
  State<_LoadingWidget> createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<_LoadingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000))
      ..repeat();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: AppColors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 12,
            offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          SizedBox(
            width: 44, height: 44,
            child: CircularProgressIndicator(
              color: AppColors.mintGreen,
              backgroundColor: AppColors.paleGreen,
              strokeWidth: 2,
            ),
          ),
          const SizedBox(height: 16),
          const Text('Analyse en cours…',
              style: TextStyle(color: AppColors.forestGreen,
                  fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 6),
          const Text('PlantNet identifie votre plante',
              style: TextStyle(color: AppColors.textLight, fontSize: 13)),
        ],
      ),
    );
  }
}

// ─── Erreur ────────────────────────────────────────────────
class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.terracotta.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.terracotta.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.terracotta),
          const SizedBox(width: 12),
          Expanded(child: Text(message,
              style: const TextStyle(color: AppColors.terracotta,
                  fontSize: 14, height: 1.4))),
        ],
      ),
    );
  }
}

// ─── Résultat ──────────────────────────────────────────────
class _ResultCard extends StatelessWidget {
  final DetectionResult result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final plante = result.planteBd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        // Identification
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white, borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 12,
                offset: const Offset(0, 4))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.paleGreen,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.biotech_outlined,
                      size: 18, color: AppColors.forestGreen),
                ),
                const SizedBox(width: 10),
                const Text('Identification botanique',
                    style: TextStyle(fontWeight: FontWeight.w600,
                        color: AppColors.forestGreen, fontSize: 15)),
              ]),
              const SizedBox(height: 14),
              _InfoRow(label: 'Nom scientifique',
                  value: result.nomScientifique, italic: true),
              _InfoRow(label: 'Confiance', value: result.scoreConfiance, badge: true),
              if (result.nomsCommuns.isNotEmpty)
                _InfoRow(label: 'Noms communs',
                    value: result.nomsCommuns.take(3).join(', ')),
            ],
          ),
        ),

        const SizedBox(height: 14),

        if (plante != null)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.forestGreen,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: AppColors.forestGreen.withOpacity(0.3),
                  blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.local_pharmacy_outlined,
                      color: AppColors.warmAmber, size: 20),
                  const SizedBox(width: 8),
                  Text(plante.nom,
                      style: const TextStyle(color: AppColors.cream,
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 10),
                Text(plante.description,
                    style: TextStyle(color: AppColors.cream.withOpacity(0.85),
                        fontSize: 13, height: 1.5),
                    maxLines: 3, overflow: TextOverflow.ellipsis),
                if (plante.maladies.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('✦  Soigne ${plante.maladies.length} maladie(s)',
                      style: const TextStyle(color: AppColors.warmAmber,
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: plante.maladies.map((m) => TagBadge(
                      label: m.nom,
                      color: AppColors.white.withOpacity(0.15),
                      textColor: AppColors.cream,
                    )).toList(),
                  ),
                ],
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => PlanteDetailScreen(plante: plante))),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(color: AppColors.amber,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Voir la fiche complète',
                            style: TextStyle(color: AppColors.darkBrown,
                                fontWeight: FontWeight.w700, fontSize: 13)),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward, size: 16,
                            color: AppColors.darkBrown),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.amber.withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline, color: AppColors.amber),
              const SizedBox(width: 12),
              Expanded(child: Text(result.message,
                  style: const TextStyle(color: AppColors.softBrown,
                      height: 1.4, fontSize: 14))),
            ]),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool italic;
  final bool badge;

  const _InfoRow({required this.label, required this.value,
    this.italic = false, this.badge = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(fontSize: 12,
                    color: AppColors.textLight, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: badge
                ? TagBadge(label: value,
                color: AppColors.mintGreen.withOpacity(0.2),
                textColor: AppColors.forestGreen)
                : Text(value,
                style: TextStyle(fontSize: 14, color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                    fontStyle: italic ? FontStyle.italic : FontStyle.normal)),
          ),
        ],
      ),
    );
  }
}