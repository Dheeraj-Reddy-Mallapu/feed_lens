import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  static const String developerName = 'Dheeraj Reddy Mallapu (Dheeru)';
  static const String supportEmail = 'dheerajreddy.tech@gmail.com';
  static const String websiteUrl =
      'https://dheeraj-reddy-mallapu.github.io/feed_lens/';
  static const String contactPageUrl =
      'https://dheeraj-reddy-mallapu.github.io/feed_lens/#contact';
  static const String privacyPolicyUrl =
      'https://dheeraj-reddy-mallapu.github.io/feed_lens/privacy.html';
  static const String issuesUrl =
      'https://github.com/Dheeraj-Reddy-Mallapu/feed_lens/issues';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.dheeru.feedlens';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Contact Us')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/branding/feedlens_logo.png',
                          width: 44,
                          height: 44,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'FeedLens',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Independent RSS News & Study Reader',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Have a question, publisher inquiry, RSS feed request, or bug report? Contact the developer directly using any of the channels below.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Contact Us',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.person_outline_rounded),
                  title: Text('Developer / Entity'),
                  subtitle: Text(developerName),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email Support'),
                  subtitle: const Text(supportEmail),
                  trailing: IconButton(
                    tooltip: 'Copy email',
                    icon: const Icon(Icons.copy_rounded, size: 19),
                    onPressed: () => _copyEmail(context),
                  ),
                  onTap: () => _openEmail(context),
                ),
                const Divider(height: 1),
                _ContactLinkTile(
                  icon: Icons.language_rounded,
                  title: 'Official Website',
                  subtitle: websiteUrl,
                  url: websiteUrl,
                ),
                const Divider(height: 1),
                _ContactLinkTile(
                  icon: Icons.bug_report_outlined,
                  title: 'Report Issue or Suggest Feed',
                  subtitle: 'github.com/Dheeraj-Reddy-Mallapu/feed_lens/issues',
                  url: issuesUrl,
                ),
                const Divider(height: 1),
                _ContactLinkTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  subtitle: 'View online privacy & data policy',
                  url: privacyPolicyUrl,
                ),
                const Divider(height: 1),
                _ContactLinkTile(
                  icon: Icons.shop_outlined,
                  title: 'Google Play Listing',
                  subtitle: 'Rate & review FeedLens on Google Play',
                  url: playStoreUrl,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'News & Source Attribution',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'FeedLens is an independent open-source RSS aggregator developed by $developerName. '
                    'All feeds and articles are fetched directly from public publisher RSS/Atom URLs onto your device. '
                    'FeedLens is not affiliated with UPSC, RBI, SSC, any government body, or any news publisher.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copyEmail(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: supportEmail));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied $supportEmail')),
    );
  }

  Future<void> _openEmail(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      queryParameters: {'subject': 'FeedLens Feedback / Inquiry'},
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      await _copyEmail(context);
    }
  }
}

class _ContactLinkTile extends StatelessWidget {
  const _ContactLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.url,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String url;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () {
        launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        );
      },
    );
  }
}
