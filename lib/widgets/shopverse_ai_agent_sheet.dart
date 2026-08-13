import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_radius.dart';
import 'package:shopverse/core/theme/app_typography.dart';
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
      'text': 'Hi there! 👋 I am your ShopVerse AI assistant. What are you looking for today?',
      'isUser': false,
    },
  ];

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _messages.add({'text': _controller.text, 'isUser': true});
    });

    final query = _controller.text;
    _controller.clear();

    // Simulate AI typing and response
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'text': 'I found some excellent options for "$query". These match your preferences for premium quality and high ratings.',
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
      height: MediaQuery.of(context).size.height * 0.85,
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
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient.scale(0.8),
                ),
                child: Row(
                  children: [
                    const Icon(CupertinoIcons.sparkles, color: Colors.amber, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ShopVerse AI',
                            style: AppTypography.title3(true).copyWith(color: Colors.white),
                          ),
                          const Text(
                            'Your personal shopping assistant',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    PremiumIconButton(
                      icon: CupertinoIcons.xmark,
                      variant: PremiumIconButtonVariant.glass,
                      onPressed: () => Navigator.pop(context),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Chat Body
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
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
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                }

                final msgIndex = index;
                if (msgIndex < _messages.length) {
                  final msg = _messages[msgIndex];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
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
                  color: Colors.black.withOpacity(0.05),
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
                    placeholder: 'Ask anything...',
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 12),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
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

  Widget _buildChatBubble(String text, bool isUser, bool isDark) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          left: isUser ? 40 : 0, 
          right: isUser ? 0 : 40,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser 
              ? AppColors.primary 
              : (isDark ? AppColors.darkSurface2 : AppColors.surface2),
          borderRadius: BorderRadius.circular(AppRadius.l).copyWith(
            bottomLeft: isUser ? const Radius.circular(AppRadius.l) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(AppRadius.l),
          ),
        ),
        child: Text(
          text,
          style: AppTypography.body(isDark).copyWith(
            color: isUser 
                ? Colors.white 
                : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return GestureDetector(
      onTap: () {
        _controller.text = text;
        _sendMessage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
