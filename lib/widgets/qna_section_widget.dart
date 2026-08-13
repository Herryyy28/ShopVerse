import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shopverse/core/theme/app_colors.dart';

class QnASectionWidget extends StatefulWidget {
  final String productId;
  const QnASectionWidget({super.key, required this.productId});

  @override
  State<QnASectionWidget> createState() => _QnASectionWidgetState();
}

class _QnASectionWidgetState extends State<QnASectionWidget> {
  final List<Map<String, dynamic>> _questions = [
    {
      'q': 'Is the size chart accurate?',
      'a': 'Yes, the size chart is true to size for 95% of our customers.',
      'date': 'Oct 12, 2023',
      'helpful': 12,
    },
    {
      'q': 'Does it shrink after washing?',
      'a': 'No, it is made of pre-shrunk cotton. Follow the care instructions on the label.',
      'date': 'Sep 28, 2023',
      'helpful': 8,
    },
    {
      'q': 'How long does delivery take?',
      'a': 'Standard delivery takes 3-5 business days depending on your location.',
      'date': 'Sep 15, 2023',
      'helpful': 3,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Customer Q&A', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const Spacer(),
            TextButton(
              onPressed: () {
                // Ask a question logic
              },
              child: const Text('Ask a Question', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Search Q&A
        CupertinoSearchTextField(
          placeholder: 'Search questions and answers...',
          style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimary),
        ),
        const SizedBox(height: 20),

        ..._questions.take(3).map((item) => _buildQnaCard(item, isDark)),

        if (_questions.length > 3)
          Center(
            child: TextButton(
              onPressed: () {
                // View all Q&A
              },
              child: Text(
                'View All ${_questions.length} Questions',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildQnaCard(Map<String, dynamic> item, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Q: ', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
              Expanded(child: Text(item['q'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('A: ', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textMuted, fontSize: 15)),
              Expanded(child: Text(item['a'], style: const TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(item['date'], style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              Row(
                children: [
                  const Text('Helpful?', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white10 : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(CupertinoIcons.hand_thumbsup, size: 12, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Text('${item['helpful']}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
