import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../utils/formatters.dart';

class ProfileCluster extends StatelessWidget {
  const ProfileCluster({
    super.key,
    required this.size,
    this.imagePath,
    this.avatarScale = 0.44,
    this.editable = false,
    this.onTap,
  });

  final double size;
  final String? imagePath;
  final double avatarScale;
  final bool editable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final orbSize = size * avatarScale;
    final cluster = SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _BackgroundRings(size: size),
          _ProfileOrb(size: orbSize, imagePath: imagePath),
          if (editable)
            Positioned(
              right: size * 0.28,
              bottom: size * 0.28,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 3),
                ),
                child: const Icon(
                  Icons.photo_camera_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
        ],
      ),
    );

    if (onTap == null) {
      return cluster;
    }

    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: cluster,
    );
  }
}

class _ProfileOrb extends StatelessWidget {
  const _ProfileOrb({required this.size, this.imagePath});

  final double size;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final imageBytes = decodeProfileImage(imagePath);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: ClipOval(
        child: imageBytes != null
            ? Image.memory(imageBytes, fit: BoxFit.cover)
            : Container(
                color: const Color(0xFF11121A),
                padding: EdgeInsets.all(size * 0.16),
                child: Image.asset('assets/logo_w.png', fit: BoxFit.contain),
              ),
      ),
    );
  }
}

class _BackgroundRings extends StatelessWidget {
  const _BackgroundRings({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _RingPainter()),
    );
  }
}

class _RingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double baseRadius = size.width * 0.16;
    final List<double> ringOffsets = [0, 0.11, 0.26, 0.45, 0.68, 0.95];
    final List<double> alphas = [0.34, 0.26, 0.19, 0.13, 0.08, 0.035];

    for (int i = 0; i < ringOffsets.length; i++) {
      final radius = baseRadius + (size.width * ringOffsets[i] / 2);
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: alphas[i])
        ..style = PaintingStyle.stroke
        ..strokeWidth = i < 2 ? 1.15 : 1;
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
