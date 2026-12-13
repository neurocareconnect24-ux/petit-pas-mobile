import 'package:flutter/material.dart';
import '../models/child.dart';
import '../models/milestone.dart';
import '../services/content_service.dart';
import '../services/audio_service.dart';
import '../widgets/activity_image.dart';

class ActivitiesScreen extends StatefulWidget {
  final Child activeChild;

  const ActivitiesScreen({
    super.key,
    required this.activeChild,
  });

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  late String _selectedBracket;
  Domain? _selectedDomain;

  final List<String> _brackets = [
    '2m', '4m', '6m', '9m', '12m', '15m', '18m', '24m', '30m', '36m', '48m', '60m'
  ];

  @override
  void initState() {
    super.initState();
    _selectedBracket = AgeCalculation.fromChild(widget.activeChild).currentAgeBracket;
  }

  @override
  void didUpdateWidget(covariant ActivitiesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeChild.id != widget.activeChild.id) {
      _selectedBracket = AgeCalculation.fromChild(widget.activeChild).currentAgeBracket;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.activeChild.language;

    var filteredActivities = ContentService.activities
        .where((a) => a.ageBracket == _selectedBracket)
        .toList();
    if (_selectedDomain != null) {
      filteredActivities =
          filteredActivities.where((a) => a.domain == _selectedDomain).toList();
    }

    return Column(
      children: [
        // Bandeau de filtres (Tranches d'âge + Domaines colorés)
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B5B91).withAlpha(14),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Column(
            children: [
              // Filtre horizontal des tranches d'âge
              SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _brackets.length,
                  itemBuilder: (context, index) {
                    final bracket = _brackets[index];
                    final isSelected = bracket == _selectedBracket;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Text(
                          bracket,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                            color: isSelected ? Colors.white : const Color(0xFF2B7BB9),
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFF2B7BB9),
                        backgroundColor: const Color(0xFFEAF4FC),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFF2B7BB9)
                              : const Color(0xFFC7E1F7),
                        ),
                        onSelected: (_) => setState(() => _selectedBracket = bracket),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              // Filtre de domaine coloré
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        showCheckmark: false,
                        avatar: Icon(
                          Icons.apps_rounded,
                          size: 15,
                          color: _selectedDomain == null
                              ? Colors.white
                              : const Color(0xFF4A5568),
                        ),
                        label: Text(
                          'Tous les domaines',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _selectedDomain == null
                                ? Colors.white
                                : const Color(0xFF4A5568),
                          ),
                        ),
                        selected: _selectedDomain == null,
                        selectedColor: const Color(0xFF2DAA73),
                        backgroundColor: const Color(0xFFF1F5F9),
                        side: BorderSide.none,
                        onSelected: (_) => setState(() => _selectedDomain = null),
                      ),
                    ),
                    ...Domain.values.map((d) {
                      final isSel = _selectedDomain == d;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          showCheckmark: false,
                          avatar: Icon(
                            d.icon,
                            size: 15,
                            color: isSel ? Colors.white : d.color,
                          ),
                          label: Text(
                            d.getTitle(lang),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSel ? Colors.white : d.color,
                            ),
                          ),
                          selected: isSel,
                          selectedColor: d.color,
                          backgroundColor: d.lightColor,
                          side: BorderSide.none,
                          onSelected: (_) => setState(() => _selectedDomain = d),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: filteredActivities.isEmpty
              ? const Center(child: Text('Aucune activité répertoriée pour ces filtres.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredActivities.length,
                  itemBuilder: (context, index) {
                    final activity = filteredActivities[index];
                    final dColor = activity.domain.color;
                    final dLight = activity.domain.lightColor;
                    final title = activity.title[lang] ?? activity.title[Language.fr] ?? '';
                    final description =
                        activity.description[lang] ?? activity.description[Language.fr] ?? '';
                    final materials =
                        activity.materials[lang] ?? activity.materials[Language.fr] ?? [];
                    final tip =
                        activity.parentTip[lang] ?? activity.parentTip[Language.fr] ?? '';

                    final duration =
                        activity.duration?[lang] ?? activity.duration?[Language.fr];
                    final easier = activity.easier?[lang] ?? activity.easier?[Language.fr];
                    final harder = activity.harder?[lang] ?? activity.harder?[Language.fr];
                    final safety = activity.safety?[lang] ?? activity.safety?[Language.fr];

                    final relatedMilestones = ContentService.milestones
                        .where((m) => activity.milestoneIds.contains(m.id))
                        .map((m) => m.text[lang] ?? m.text[Language.fr] ?? '')
                        .toList();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 18),
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: dColor.withAlpha(45), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Illustration 16:9 générée (s'affiche automatiquement dès qu'elle existe sur le serveur)
                          ActivityBannerImage(
                            imageUrl: activity.imageUrl,
                            accentColor: dColor,
                          ),

                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: dLight,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(activity.domain.icon, size: 14, color: dColor),
                                          const SizedBox(width: 5),
                                          Text(
                                            activity.domain.getTitle(lang),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: dColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 9, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEAF4FC),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        'Âge : ${activity.ageBracket}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1B5B91),
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    if (lang == Language.fr)
                                      Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAF4FC),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: IconButton(
                                          constraints: const BoxConstraints(
                                              minWidth: 38, minHeight: 38),
                                          padding: EdgeInsets.zero,
                                          icon: const Icon(Icons.volume_up_rounded,
                                              color: Color(0xFF2B7BB9), size: 20),
                                          onPressed: () {
                                            final speechText =
                                                StringBuffer('$title. $description.');
                                            if (duration != null) {
                                              speechText.write(' Durée: $duration.');
                                            }
                                            if (easier != null) {
                                              speechText.write(' Plus simple: $easier.');
                                            }
                                            if (harder != null) {
                                              speechText
                                                  .write(' Pour aller plus loin: $harder.');
                                            }
                                            if (safety != null) {
                                              speechText.write(' Sécurité: $safety.');
                                            }
                                            if (relatedMilestones.isNotEmpty) {
                                              speechText.write(
                                                  ' Jalons travaillés: ${relatedMilestones.join(", ")}.');
                                            }
                                            AudioService.speakText(
                                              text: speechText.toString(),
                                              language: lang,
                                              id: activity.id,
                                            );
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1A202C),
                                  ),
                                ),
                                if (duration != null) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.schedule_rounded,
                                          size: 15, color: Color(0xFF2DAA73)),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          duration,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                            color: Color(0xFF2DAA73),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Text(
                                  description,
                                  style: const TextStyle(
                                    color: Color(0xFF374151),
                                    fontSize: 13.5,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                if (easier != null) ...[
                                  const Text('Plus simple :',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text(easier, style: const TextStyle(fontSize: 12)),
                                  const SizedBox(height: 8),
                                ],

                                if (harder != null) ...[
                                  const Text('Pour aller plus loin :',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text(harder, style: const TextStyle(fontSize: 12)),
                                  const SizedBox(height: 8),
                                ],

                                // Matériel nécessaire
                                if (materials.isNotEmpty) ...[
                                  const Text('Matériel du quotidien :',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 12)),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: materials
                                        .map(
                                          (m) => Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF3F7FB),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                  color: const Color(0xFFDCE7F3)),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.inventory_2_outlined,
                                                    size: 13, color: Color(0xFF2B7BB9)),
                                                const SizedBox(width: 5),
                                                Flexible(
                                                  child: Text(
                                                    m,
                                                    style: const TextStyle(
                                                        fontSize: 11.5,
                                                        fontWeight: FontWeight.w500),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                if (safety != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.red.shade200),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Row(
                                          children: [
                                            Icon(Icons.warning_amber_rounded,
                                                color: Colors.red, size: 18),
                                            SizedBox(width: 8),
                                            Text('Sécurité :',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                    color: Colors.red)),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(safety,
                                            style: TextStyle(
                                                fontSize: 12, color: Colors.red.shade900)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                // Conseil parent
                                if (tip.isNotEmpty) ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF8E7),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFFAD889)),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(Icons.lightbulb_rounded,
                                            color: Color(0xFFF08A38), size: 19),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            tip,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: Color(0xFF78350F),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                if (relatedMilestones.isNotEmpty) ...[
                                  const Text('Jalons travaillés :',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 12)),
                                  const SizedBox(height: 4),
                                  ...relatedMilestones.map((mText) => Padding(
                                        padding: const EdgeInsets.only(bottom: 2),
                                        child: Text('• $mText',
                                            style: const TextStyle(fontSize: 11.5)),
                                      )),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
