import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/flashcard.dart';

class Flashcard3DFlipCard extends StatefulWidget {
  final Flashcard flashcard;
  final bool isFlipped;
  final VoidCallback onToggleFlip;

  const Flashcard3DFlipCard({
    super.key,
    required this.flashcard,
    required this.isFlipped,
    required this.onToggleFlip,
  });

  @override
  State<Flashcard3DFlipCard> createState() => _Flashcard3DFlipCardState();
}

class _Flashcard3DFlipCardState extends State<Flashcard3DFlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );

    if (widget.isFlipped) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant Flashcard3DFlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlipped != oldWidget.isFlipped) {
      if (widget.isFlipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onToggleFlip,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * pi;
          final isBackVisible = angle >= pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // 3D Perspective angle
              ..rotateY(angle),
            child: Container(
              width: double.infinity,
              height: 380,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: isBackVisible
                    ? AppTheme.cardBackGradient
                    : AppTheme.cardFrontGradient,
                boxShadow: [
                  BoxShadow(
                    color: isBackVisible
                        ? AppTheme.secondaryColor.withValues(alpha: 0.25)
                        : AppTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
                border: Border.all(
                  color: isBackVisible
                      ? AppTheme.secondaryColor.withValues(alpha: 0.3)
                      : AppTheme.primaryLight.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: isBackVisible
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(pi), // Un-mirror text
                        child: _buildCardContent(
                          context,
                          label: 'ANSWER',
                          labelColor: AppTheme.secondaryColor,
                          icon: Icons.lightbulb_outline_rounded,
                          text: widget.flashcard.answer,
                          buttonLabel: 'Hide Answer',
                          buttonIcon: Icons.flip_to_front_rounded,
                          buttonColor: AppTheme.secondaryColor,
                        ),
                      )
                    : _buildCardContent(
                        context,
                        label: 'QUESTION',
                        labelColor: AppTheme.primaryLight,
                        icon: Icons.help_outline_rounded,
                        text: widget.flashcard.question,
                        buttonLabel: 'Show Answer',
                        buttonIcon: Icons.flip_to_back_rounded,
                        buttonColor: AppTheme.primaryColor,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardContent(
    BuildContext context, {
    required String label,
    required Color labelColor,
    required IconData icon,
    required String text,
    required String buttonLabel,
    required IconData buttonIcon,
    required Color buttonColor,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Top Card Badge
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: labelColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: labelColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 16, color: labelColor),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: labelColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.touch_app_outlined,
              size: 20,
              color: AppTheme.textSecondary,
            ),
          ],
        ),

        // Card Content Text
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        ),

        // Reveal/Hide Answer Button
        Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                buttonColor,
                buttonColor.withValues(alpha: 0.8),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: buttonColor.withValues(alpha: 0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            onPressed: widget.onToggleFlip,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: Icon(buttonIcon, color: Colors.white, size: 20),
            label: Text(
              buttonLabel,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
