import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/app_cards.dart';
import '../../widgets/buttons/app_buttons.dart';

const _kTelegram  = 'https://t.me/earnpalnet';
const _kWhatsApp  = 'https://wa.me/earnpal';
const _kWebsite   = 'https://earnpalsolutions.com';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Community',
                            style: AppTypography.h1()
                                .copyWith(fontWeight: FontWeight.w800)),
                        Text('Connect. Learn. Grow together.',
                            style: AppTypography.body()),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(Icons.people_outline,
                          color: AppColors.textSecondary, size: 22),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Telegram primary CTA
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: AppCard(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [
                    AppColors.telegramBlue.withOpacity(0.2),
                    AppColors.bgCard,
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.telegramBlue.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd),
                            border: Border.all(
                                color: AppColors.telegramBlue
                                    .withOpacity(0.4)),
                          ),
                          child: const Icon(Icons.send_rounded,
                              color: AppColors.telegramBlue, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Join our Telegram Community',
                                  style: AppTypography.h4()),
                              const SizedBox(height: 2),
                              Text(
                                'Connect with 500+ learners,\n'
                                'share knowledge and grow together.',
                                style: AppTypography.bodyMd(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PrimaryBtn(
                      label: 'Join Telegram',
                      icon: Icons.send_rounded,
                      onTap: () => _launch(_kTelegram),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // What you'll get
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What you\'ll get',
                      style: AppTypography.h3()),
                  const SizedBox(height: 12),
                  ..._benefits.map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: b.$3.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusSm),
                            ),
                            child: Icon(b.$1, color: b.$3, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.$2, style: AppTypography.label()),
                                Text(b.$4, style: AppTypography.bodyMd()),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ),

          // Other platforms
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Also connect on',
                      style: AppTypography.h3()),
                  const SizedBox(height: 12),
                  _PlatformTile(
                    icon: Icons.chat_rounded,
                    color: const Color(0xFF25D366),
                    title: 'WhatsApp',
                    onTap: () => _launch(_kWhatsApp),
                  ),
                  const SizedBox(height: 8),
                  _PlatformTile(
                    icon: Icons.language_rounded,
                    color: AppColors.purple500,
                    title: 'Website',
                    onTap: () => _launch(_kWebsite),
                  ),
                ],
              ),
            ),
          ),

          // Community guidelines note
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            sliver: SliverToBoxAdapter(
              child: AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined,
                        color: AppColors.purple400, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Community Guidelines',
                              style: AppTypography.h4()),
                          const SizedBox(height: 2),
                          Text(
                            'Be respectful, helpful and supportive to other members.',
                            style: AppTypography.bodyMd(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const _benefits = [
    (Icons.tips_and_updates_rounded, 'Daily tips & resources',
        AppColors.xpGold, 'Get daily digital skills tips'),
    (Icons.help_outline_rounded, 'Ask questions & get help',
        AppColors.purple400, 'Get answers from experienced learners'),
    (Icons.share_rounded, 'Share your progress',
        AppColors.successGreen, 'Celebrate wins with the community'),
    (Icons.people_rounded, 'Network with like-minded people',
        AppColors.telegramBlue, 'Build connections across Africa'),
  ];
}

class _PlatformTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;

  const _PlatformTile({required this.icon, required this.color,
      required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TapScaleWidget(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Text(title, style: AppTypography.h4()),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
