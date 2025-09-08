import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';

class AnimatedAISuggestions extends StatefulWidget {
  final List<AISuggestion> suggestions;
  final VoidCallback? onSuggestionTap;
  final String greeting;

  const AnimatedAISuggestions({
    super.key,
    required this.suggestions,
    this.onSuggestionTap,
    this.greeting = 'Good morning!',
  });

  @override
  State<AnimatedAISuggestions> createState() => _AnimatedAISuggestionsState();
}

class _AnimatedAISuggestionsState extends State<AnimatedAISuggestions>
    with TickerProviderStateMixin {
  late AnimationController _greetingController;
  late AnimationController _suggestionsController;
  late AnimationController _pulseController;

  late Animation<double> _greetingAnimation;
  late Animation<double> _suggestionsAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isVisible = false;

  @override
  void initState() {
    super.initState();

    // Greeting animation controller
    _greetingController = AnimationController(
      duration: AppTheme.slow,
      vsync: this,
    );

    // Suggestions animation controller
    _suggestionsController = AnimationController(
      duration: AppTheme.verySlow,
      vsync: this,
    );

    // Pulse animation controller for AI icon
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Setup animations
    _greetingAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _greetingController,
      curve: AppTheme.easeOutCubic,
    ));

    _suggestionsAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _suggestionsController,
      curve: AppTheme.easeOutCubic,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _greetingController,
      curve: AppTheme.easeOutCubic,
    ));

    // Start animations
    _startAnimations();
  }

  @override
  void dispose() {
    _greetingController.dispose();
    _suggestionsController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _startAnimations() async {
    // Start greeting animation
    await _greetingController.forward();

    // Start pulse animation
    _pulseController.repeat(reverse: true);

    // Start suggestions animation with delay
    await Future.delayed(const Duration(milliseconds: 300));
    await _suggestionsController.forward();

    setState(() {
      _isVisible = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Greeting Section
          _buildGreetingSection(),
          const SizedBox(height: 20),

          // AI Suggestions Section
          _buildSuggestionsSection(),
        ],
      ),
    );
  }

  Widget _buildGreetingSection() {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _greetingAnimation,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primary.withOpacity(0.1),
                AppTheme.accent.withOpacity(0.1),
              ],
            ),
            border: Border.all(
              color: AppTheme.primary.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // Animated AI Icon
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.auto_awesome,
                        color: AppTheme.primary,
                        size: 24,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),

              // Greeting Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.greeting} ${_getTimeBasedGreeting()}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Here are your AI-powered suggestions:',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsSection() {
    return AnimatedBuilder(
      animation: _suggestionsAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _suggestionsAnimation.value,
          child: FadeTransition(
            opacity: _suggestionsAnimation,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: widget.suggestions.asMap().entries.map((entry) {
                final index = entry.key;
                final suggestion = entry.value;
                return _buildSuggestionChip(
                  suggestion,
                  index,
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuggestionChip(AISuggestion suggestion, int index) {
    return AnimatedContainer(
      duration: AppTheme.fast,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onSuggestionTap?.call();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: suggestion.color.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: suggestion.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    suggestion.icon,
                    size: 16,
                    color: suggestion.color,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  suggestion.label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getTimeBasedGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'morning';
    } else if (hour < 17) {
      return 'afternoon';
    } else {
      return 'evening';
    }
  }
}

class AISuggestion {
  final String label;
  final IconData icon;
  final Color color;
  final String? description;

  const AISuggestion({
    required this.label,
    required this.icon,
    required this.color,
    this.description,
  });
}

// Predefined AI suggestions
class AISuggestions {
  static const List<AISuggestion> defaultSuggestions = [
    AISuggestion(
      label: 'Meeting Notes',
      icon: Icons.meeting_room,
      color: AppTheme.primary,
      description: 'Quick meeting summary',
    ),
    AISuggestion(
      label: 'Shopping List',
      icon: Icons.shopping_cart,
      color: AppTheme.success,
      description: 'Organize your shopping',
    ),
    AISuggestion(
      label: 'Daily Goals',
      icon: Icons.flag,
      color: AppTheme.warning,
      description: 'Set your priorities',
    ),
    AISuggestion(
      label: 'Quick Thoughts',
      icon: Icons.psychology,
      color: AppTheme.accent,
      description: 'Capture ideas instantly',
    ),
    AISuggestion(
      label: 'Project Ideas',
      icon: Icons.lightbulb,
      color: AppTheme.primary,
      description: 'Brainstorm new projects',
    ),
    AISuggestion(
      label: 'Health Notes',
      icon: Icons.favorite,
      color: AppTheme.error,
      description: 'Track your wellness',
    ),
  ];
}
