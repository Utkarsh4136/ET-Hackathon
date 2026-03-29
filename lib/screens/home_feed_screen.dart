import 'package:ai_et_concierge/core/app_theme.dart';
import 'package:ai_et_concierge/widgets/market_card.dart';
import 'package:ai_et_concierge/widgets/section_header.dart';
import 'package:flutter/material.dart';

class HomeFeedScreen extends StatelessWidget {
  const HomeFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Economic Times'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.etRed.withOpacity(0.95),
                  const Color(0xFFB91C1C),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ask ET AI anything',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontSize: 30,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Markets, business, policy, finance, and ET products — all in one place.',
                        style: TextStyle(color: Colors.white, height: 1.4),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.etRed,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, '/chat');
                        },
                        child: const Text('Open AI Concierge'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.auto_awesome, color: Colors.white, size: 54),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Top Stories',
            subtitle: 'Business and market highlights for today',
          ),
          const SizedBox(height: 12),
          const MarketCard(
            title: 'Sensex rises on banking strength',
            subtitle: 'Markets opened higher on strong financial sector buying.',
            tag: 'Markets',
          ),
          const MarketCard(
            title: 'ET Prime: What investors are watching',
            subtitle: 'Premium analysis on sectors showing momentum.',
            tag: 'ET Prime',
          ),
          const MarketCard(
            title: 'Masterclass registrations are live',
            subtitle: 'Explore finance and investing sessions by experts.',
            tag: 'Learning',
          ),
        ],
      ),
    );
  }
}