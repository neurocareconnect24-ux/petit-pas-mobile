import 'package:flutter/material.dart';

/// Illustration 16:9 affichée en en-tête d'une carte d'activité.
/// Se masque automatiquement si l'image n'existe pas encore ou si le téléphone est hors-ligne.
class ActivityBannerImage extends StatefulWidget {
  final String? imageUrl;
  final Color accentColor;

  const ActivityBannerImage({
    super.key,
    required this.imageUrl,
    this.accentColor = const Color(0xFF4693D4),
  });

  @override
  State<ActivityBannerImage> createState() => _ActivityBannerImageState();
}

class _ActivityBannerImageState extends State<ActivityBannerImage> {
  bool _failed = false;

  @override
  void didUpdateWidget(covariant ActivityBannerImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _failed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.imageUrl;
    if (url == null || url.isEmpty || _failed) {
      return const SizedBox.shrink();
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: widget.accentColor.withAlpha(20),
        ),
        child: Image.network(
          url,
          fit: BoxFit.cover,
          width: double.infinity,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: widget.accentColor,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && !_failed) {
                setState(() => _failed = true);
              }
            });
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

/// Miniature compacte (16:10) pour les activités suggérées sous un jalon.
class ActivityThumbnailImage extends StatefulWidget {
  final String? imageUrl;

  const ActivityThumbnailImage({super.key, required this.imageUrl});

  @override
  State<ActivityThumbnailImage> createState() => _ActivityThumbnailImageState();
}

class _ActivityThumbnailImageState extends State<ActivityThumbnailImage> {
  bool _failed = false;

  @override
  void didUpdateWidget(covariant ActivityThumbnailImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _failed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.imageUrl;
    if (url == null || url.isEmpty || _failed) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          url,
          width: 74,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && !_failed) {
                setState(() => _failed = true);
              }
            });
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
