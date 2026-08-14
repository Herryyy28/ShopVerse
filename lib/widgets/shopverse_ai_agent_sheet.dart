import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_radius.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/screens/intelligence/smart_hub_screen.dart';
import 'package:shopverse/widgets/premium_icon_button.dart';

class ShopVerseAIAgentSheet extends StatefulWidget {
  const ShopVerseAIAgentSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ShopVerseAIAgentSheet(),
    );
  }

  @override
  State<ShopVerseAIAgentSheet> createState() => _ShopVerseAIAgentSheetState();
}

class _ShopVerseAIAgentSheetState extends State<ShopVerseAIAgentSheet> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      'text': 'Hi there! 👋 I am your ShopVerse AI assistant. Ask me anything, find product recommendations, generate bundle plans, or track price drops!',
      'isUser': false,
    },
  ];

  void _sendMessage([String? customQuery]) {
    final query = customQuery ?? _controller.text;
    if (query.trim().isEmpty) return;

    setState(() {
      _messages.add({'text': query, 'isUser': true});
    });

    _controller.clear();

    // Simulate AI typing and response
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'text': 'I found top-rated options for "$query". These match your preferences for verified purchases, fast delivery, and high user ratings.',
            'isUser': false,
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      child: Column(
        children: [
          // Header
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF5B61F4), Color(0xFF4338CA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.auto_awesome, color: Colors.amber, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ShopVerse Intelligence',
                                style: AppTypography.title3(true).copyWith(color: Colors.white, fontSize: 17),
                              ),
                              const Text(
                                'Your personal AI shopping & decision hub',
                                style: TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const SmartHubScreen()));
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF4338CA),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('OPEN HUB', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                        ),
                        const SizedBox(width: 8),
                        PremiumIconButton(
                          icon: CupertinoIcons.xmark,
                          variant: PremiumIconButtonVariant.glass,
                          onPressed: () => Navigator.pop(context),
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Quick Intelligence Feature Tools
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _buildFeatureChip(
                            icon: Icons.star_border_rounded,
                            label: 'Best for Me',
                            onTap: () => _sendMessage('Find the best product for me based on rating and reviews'),
                          ),
                          const SizedBox(width: 8),
                          _buildFeatureChip(
                            icon: Icons.check_circle_outline_rounded,
                            label: 'Complete My Need',
                            onTap: () => _sendMessage('Generate a complete shopping plan bundle for my needs'),
                          ),
                          const SizedBox(width: 8),
                          _buildFeatureChip(
                            icon: Icons.trending_down_rounded,
                            label: 'Track Prices',
                            onTap: () => _sendMessage('Show items with recent price drops and alerts'),
                          ),
                          const SizedBox(width: 8),
                          _buildFeatureChip(
                            icon: Icons.memory_rounded,
                            label: 'Shopping Memory',
                            onTap: () => _sendMessage('What are my saved shopping preferences and budget?'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Chat Body
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length + 1, // +1 for suggestions
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    children: [
                      _buildChatBubble(_messages[0]['text'], false, isDark),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.start,
                        children: [
                          _buildSuggestionChip('Find me a smartwatch under ₹2000'),
                          _buildSuggestionChip('Best products for oily skin'),
                          _buildSuggestionChip('Healthy snacks for diet'),
                          _buildSuggestionChip('Compare top selling earphones'),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  );
                }

                final msgIndex = index;
                if (msgIndex < _messages.length) {
                  final msg = _messages[msgIndex];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildChatBubble(msg['text'], msg['isUser'], isDark),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),

          // Input Area
          Container(
            padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceElevated : AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: CupertinoTextField(
                    controller: _controller,
                    placeholder: 'Ask AI anything (e.g. Best budget laptop)...',
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _sendMessage(),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFF4338CA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(CupertinoIcons.arrow_up, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureChip({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 14),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isUser, bool isDark) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xFF4338CA)
              : (isDark ? AppColors.darkSurface2 : Colors.grey[100]),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppRadius.lg),
            topRight: const Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(isUser ? AppRadius.lg : AppRadius.xs),
            bottomRight: Radius.circular(isUser ? AppRadius.xs : AppRadius.lg),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? Colors.white : (isDark ? Colors.white : AppColors.textPrimary),
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return ActionChip(
      label: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      backgroundColor: Colors.transparent,
      side: BorderSide(color: AppColors.primary.withValues(alpha: 0.25)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onPressed: () => _sendMessage(text),
    );
  }
}
