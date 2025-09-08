import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';

class AnimatedFab extends StatefulWidget {
  final VoidCallback? onVoiceNote;
  final VoidCallback? onScanText;
  final VoidCallback? onAIGenerate;
  final VoidCallback? onQuickAdd;

  const AnimatedFab({
    super.key,
    this.onVoiceNote,
    this.onScanText,
    this.onAIGenerate,
    this.onQuickAdd,
  });

  @override
  State<AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<AnimatedFab>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _rotationController;
  late AnimationController _scaleController;
  late AnimationController _expansionController;

  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _expansionAnimation;
  late Animation<double> _fadeAnimation;

  bool _isExpanded = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();

    // Main controller for expansion
    _mainController = AnimationController(
      duration: AppTheme.normal,
      vsync: this,
    );

    // Rotation controller for main button
    _rotationController = AnimationController(
      duration: AppTheme.normal,
      vsync: this,
    );

    // Scale controller for press feedback
    _scaleController = AnimationController(
      duration: AppTheme.fast,
      vsync: this,
    );

    // Expansion controller for action buttons
    _expansionController = AnimationController(
      duration: AppTheme.slow,
      vsync: this,
    );

    // Setup animations
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.125,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: AppTheme.easeInOutCubic,
    ));

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: AppTheme.easeOutCubic,
    ));

    _expansionAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _expansionController,
      curve: AppTheme.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _expansionController,
      curve: AppTheme.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _mainController.dispose();
    _rotationController.dispose();
    _scaleController.dispose();
    _expansionController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
    });

    if (_isExpanded) {
      _mainController.forward();
      _rotationController.forward();
      _expansionController.forward();
    } else {
      _mainController.reverse();
      _rotationController.reverse();
      _expansionController.reverse();
    }

    // Add haptic feedback
    HapticFeedback.lightImpact();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _scaleController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _scaleController.reverse();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _scaleController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Action buttons (appear when expanded)
        if (_isExpanded) ...[
          _buildActionButton(
            icon: Icons.mic,
            label: 'Voice Note',
            onTap: widget.onVoiceNote,
            delay: 0,
          ),
          _buildActionButton(
            icon: Icons.camera_alt,
            label: 'Scan Text',
            onTap: widget.onScanText,
            delay: 1,
          ),
          _buildActionButton(
            icon: Icons.auto_awesome,
            label: 'AI Generate',
            onTap: widget.onAIGenerate,
            delay: 2,
          ),
        ],

        // Main FAB
        AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: _buildMainFab(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMainFab() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Material(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _toggleExpansion,
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primary,
                  AppTheme.primary.withOpacity(0.8),
                ],
              ),
            ),
            child: AnimatedBuilder(
              animation: _rotationAnimation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _rotationAnimation.value,
                  child: Icon(
                    _isExpanded ? Icons.close : Icons.add,
                    color: Colors.white,
                    size: 28,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    required int delay,
  }) {
    return AnimatedBuilder(
      animation: _expansionAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _expansionAnimation.value,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Label
                  AnimatedContainer(
                    duration: AppTheme.fast,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Icon button
                  Material(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: onTap,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.primary,
                              AppTheme.primary.withOpacity(0.8),
                            ],
                          ),
                        ),
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
