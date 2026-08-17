import 'package:flutter/material.dart';

class SmartHubScreen extends StatelessWidget {
  const SmartHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Off-white base
      appBar: AppBar(
        title: const Text(
          'ShopVerse Intelligence',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF212529),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF212529)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildHubCard(
            context,
            icon: Icons.chat_bubble_outline,
            title: 'Ask ShopVerse',
            subtitle: 'Your personal AI shopping assistant',
            onTap: () {
              // Navigate to Chat
            },
          ),
          const SizedBox(height: 16),
          _buildHubCard(
            context,
            icon: Icons.star_border,
            title: 'Best for Me',
            subtitle: 'Visual scoring based on your priorities',
            onTap: () {
              // Navigate to Decision Mode
            },
          ),
          const SizedBox(height: 16),
          _buildHubCard(
            context,
            icon: Icons.check_circle_outline,
            title: 'Complete My Need',
            subtitle: 'Generate a full shopping plan',
            onTap: () {
              // Navigate to Complete My Need
            },
          ),
          const SizedBox(height: 16),
          _buildHubCard(
            context,
            icon: Icons.trending_down,
            title: 'Track Prices',
            subtitle: 'Monitor your price targets and trends',
            onTap: () {
              // Navigate to Price Tracking
            },
          ),
          const SizedBox(height: 16),
          _buildHubCard(
            context,
            icon: Icons.memory,
            title: 'My Shopping Memory',
            subtitle: 'Manage your preferences and budget',
            onTap: () {
              // Navigate to Shopping Memory Settings
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHubCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(
                  0xFF4338CA,
                ).withValues(alpha: 0.1), // Indigo accent
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF4338CA), size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF212529),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }
}
