import 'package:flutter/material.dart';
import '../models/child.dart';
import '../data/i18n_data.dart';
import '../services/analytics_service.dart';
import 'package:url_launcher/url_launcher.dart';

class HeaderBar extends StatelessWidget implements PreferredSizeWidget {
  final List<Child> childrenList;
  final Child activeChild;
  final Function(String) onSelectChild;
  final VoidCallback onOpenAddChild;
  final VoidCallback onOpenEditChild;
  final Function(Language) onLanguageChange;

  const HeaderBar({
    super.key,
    required this.childrenList,
    required this.activeChild,
    required this.onSelectChild,
    required this.onOpenAddChild,
    required this.onOpenEditChild,
    required this.onLanguageChange,
  });

  @override
  Size get preferredSize => const Size.fromHeight(76.0);

  @override
  Widget build(BuildContext context) {
    final t = UiTranslations.all[activeChild.language] ?? UiTranslations.all[Language.fr]!;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 72,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(4),
        child: Container(
          height: 3.5,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF2B7BB9), // Bleu "PETIT"
                Color(0xFF2DAA73), // Vert "PAS"
                Color(0xFFF08A38), // Orange constellation
                Color(0xFFF7B948), // Or étoile
              ],
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFC8E2F8)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/logo_icon.jpg', width: 30, height: 30, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  t.appTitle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1B5B91),
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                Text(
                  t.subtitle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF2DAA73),
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Bouton Communauté WhatsApp
        Container(
          margin: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F7EF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.groups_rounded, color: Color(0xFF2DAA73), size: 20),
            tooltip: 'Rejoindre la communauté',
            onPressed: () async {
              AnalyticsService.trackEvent('whatsapp_click');
              final url = Uri.parse('https://chat.whatsapp.com/LfrEYRQXuhO10XwGtT7fQx');
              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              }
            },
          ),
        ),
        const SizedBox(width: 8),

        // Sélecteur d'enfant actif
        PopupMenuButton<String>(
          onSelected: (id) {
            if (id == 'add_new') {
              onOpenAddChild();
            } else if (id == 'edit_current') {
              onOpenEditChild();
            } else {
              onSelectChild(id);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FC),
              border: Border.all(color: const Color(0xFFB7D8F4)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.child_care_rounded, color: Color(0xFF2B7BB9), size: 18),
                const SizedBox(width: 6),
                Text(
                  activeChild.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B5B91),
                    fontSize: 13,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Color(0xFF2B7BB9), size: 20),
              ],
            ),
          ),
          itemBuilder: (context) => [
            ...childrenList.map(
              (c) => PopupMenuItem(
                value: c.id,
                child: Row(
                  children: [
                    Icon(
                      Icons.check,
                      color: c.id == activeChild.id ? const Color(0xFF2DAA73) : Colors.transparent,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(c.name),
                  ],
                ),
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem(
              value: 'edit_current',
              child: Row(
                children: [
                  const Icon(Icons.edit_outlined, color: Color(0xFF2B7BB9), size: 18),
                  const SizedBox(width: 8),
                  Text(t.editChild),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'add_new',
              child: Row(
                children: [
                  const Icon(Icons.add_circle_outline, color: Color(0xFF2DAA73), size: 18),
                  const SizedBox(width: 8),
                  Text(t.addChild),
                ],
              ),
            ),
          ],
        ),

        // Sélecteur de langue (FR, Fon, Yoruba)
        PopupMenuButton<Language>(
          onSelected: onLanguageChange,
          icon: const Icon(Icons.translate_rounded, color: Color(0xFFF08A38), size: 21),
          itemBuilder: (context) => Language.values
              .map(
                (lang) => PopupMenuItem(
                  value: lang,
                  child: Row(
                    children: [
                      Icon(
                        Icons.check,
                        size: 16,
                        color: lang == activeChild.language
                            ? const Color(0xFFF08A38)
                            : Colors.transparent,
                      ),
                      const SizedBox(width: 8),
                      Text(lang.displayName),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(width: 6),
      ],
    );
  }
}
