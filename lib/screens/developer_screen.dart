import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// صفحة تعريف المطور وروابط التواصل والقنوات.
class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  // الروابط محفوظة داخل التطبيق ولا يتم عرضها للمستخدم.
  static final Uri _developer = Uri.parse('https://t.me/TKRjdhdh');
  static final Uri _channelOne = Uri.parse('https://t.me/YJ_AP');
  static final Uri _channelTwo = Uri.parse('https://t.me/TKRjdhdh854');

  Future<void> _openTelegram(BuildContext context, Uri destination) async {
    try {
      final opened = await launchUrl(
        destination,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح تيليجرام، حاول مرة أخرى.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدث خطأ أثناء فتح تيليجرام.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFE2BD63);
    const paleGold = Color(0xFFFFE9B0);
    const background = Color(0xFF0B0D12);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('هوية المطور'),
        centerTitle: true,
        backgroundColor: background,
        foregroundColor: paleGold,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF171820), background],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(22, 30, 22, 26),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF3A301C), Color(0xFF1A1B21), Color(0xFF111217)],
                ),
                border: Border.all(color: gold.withValues(alpha: .65), width: 1.2),
                boxShadow: [
                  BoxShadow(color: gold.withValues(alpha: .12), blurRadius: 30, spreadRadius: 1),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF0C5), gold, Color(0xFF936B25)],
                      ),
                      boxShadow: [BoxShadow(color: gold.withValues(alpha: .28), blurRadius: 24)],
                    ),
                    child: const Icon(Icons.workspace_premium_rounded, size: 62, color: Color(0xFF17140D)),
                  ),
                  const SizedBox(height: 19),
                  const Text(
                    'المطور',
                    style: TextStyle(color: paleGold, fontSize: 29, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: gold.withValues(alpha: .35)),
                    ),
                    child: const Text(
                      'تطوير • ابتكار • حلول رقمية',
                      style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 17),
                  Container(height: 1, width: 115, color: gold.withValues(alpha: .5)),
                  const SizedBox(height: 15),
                  Text(
                    'نسعى لتقديم تجربة سهلة وأنيقة\nتخدم الطلاب وتسهل إدارة شؤونهم.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: .78), height: 1.8, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'نظام شؤون الطلاب | جول مسحة',
                    style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: .62), fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 27),
            const Padding(
              padding: EdgeInsets.only(right: 5, bottom: 12),
              child: Text('تواصل وتابع', style: TextStyle(color: paleGold, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            _actionTile(
              icon: Icons.person_outline_rounded,
              title: 'التواصل مع المطور',
              subtitle: 'للاستفسارات والملاحظات والتواصل المباشر',
              onTap: () => _openTelegram(context, _developer),
            ),
            const SizedBox(height: 12),
            _actionTile(
              icon: Icons.send_rounded,
              title: 'قناتي على تيليجرام',
              subtitle: 'تابع القناة للاطلاع على جديدنا',
              onTap: () => _openTelegram(context, _channelOne),
            ),
            const SizedBox(height: 12),
            _actionTile(
              icon: Icons.campaign_outlined,
              title: 'قناتي الثانية',
              subtitle: 'المزيد من المنشورات والتحديثات',
              onTap: () => _openTelegram(context, _channelTwo),
            ),
            const SizedBox(height: 25),
            const Center(
              child: Text('صُنع بكل عناية', style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    const gold = Color(0xFFE2BD63);
    return Material(
      color: const Color(0xFF1B1D24),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: gold.withValues(alpha: .28)),
          ),
          child: Row(
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.send_rounded, color: gold, size: 27),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Color(0xFFFFE9B0), fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 11.5)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_back_ios_new_rounded, color: gold, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
