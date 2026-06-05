import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glow_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../scanner/presentation/pages/scanner_page.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/circular_completion_gauge.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/extension_progress_card.dart';
import '../widgets/portfolio_value_card.dart';
import '../widgets/quick_actions.dart';
import '../widgets/recent_activity_carousel.dart';
import '../widgets/top_masterpieces.dart';

/// Page d'accueil — hub dynamique Neo-Dark.
///
/// Architecture : `CustomScrollView` + slivers pour un défilement performant.
/// Chaque section est un widget autonome ; les données proviennent de
/// [dashboardSummaryProvider].
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: summary.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Text(
                'Erreur : $e',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            data: (data) => _DashboardBody(data: data),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.data});

  final DashboardSummary data;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.surfaceElevated,
      onRefresh: () async {/* TODO: ref.invalidate(dashboardSummaryProvider) */},
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverList.list(
              children: [
                DashboardHeader(
                  userName: data.userName,
                  avatarUrl: data.avatarUrl,
                ),
                const SizedBox(height: 22),
                PortfolioValueCard(portfolio: data.portfolio)
                    .animate()
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.08, curve: Curves.easeOut),
                const SizedBox(height: 22),
                _CompletionSection(data: data),
                const SizedBox(height: 22),
                QuickActionsRow(actions: _actions(context)),
                const SizedBox(height: 26),
              ],
            ),
          ),

          // --- Dernières activités (carrousel pleine largeur) ---
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader(
                title: 'Dernières activités',
                actionLabel: 'Voir tout',
                onAction: () {},
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(
            child: RecentActivityCarousel(cards: data.recentlyAdded),
          ),

          // --- Top Masterpieces ---
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
            sliver: SliverList.list(
              children: [
                const SectionHeader(title: '🏆 Top Masterpieces'),
                const SizedBox(height: 14),
                TopMasterpieces(cards: data.topMasterpieces),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<QuickAction> _actions(BuildContext context) => [
        QuickAction(
          icon: Icons.qr_code_scanner_rounded,
          label: 'Scanner',
          color: AppColors.accentSecondary,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ScannerPage()),
          ),
        ),
        QuickAction(
          icon: Icons.search_rounded,
          label: 'Recherche',
          color: AppColors.accent,
          onTap: () {/* TODO: ouvrir la recherche */},
        ),
        QuickAction(
          icon: Icons.add_rounded,
          label: 'Ajout manuel',
          color: AppColors.success,
          onTap: () {/* TODO: ajout manuel */},
        ),
      ];
}

/// Section complétion : jauge globale + extensions récentes.
class _CompletionSection extends StatelessWidget {
  const _CompletionSection({required this.data});

  final DashboardSummary data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlowCard(
          child: Row(
            children: [
              CircularCompletionGauge(
                progress: data.globalCompletion,
                size: 110,
                centerSubLabel: 'complété',
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Progression globale',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${data.uniqueCards} cartes uniques\n'
                      '${data.totalCards} au total',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'Extensions à suivre'),
        const SizedBox(height: 12),
        SizedBox(
          height: 188,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            itemCount: data.recentExtensions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) =>
                ExtensionProgressCard(extension: data.recentExtensions[i]),
          ),
        ),
      ],
    );
  }
}
