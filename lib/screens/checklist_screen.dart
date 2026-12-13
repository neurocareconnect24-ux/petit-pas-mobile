import 'package:flutter/material.dart';
import '../models/child.dart';
import '../models/milestone.dart';
import '../models/red_flag.dart';
import '../services/content_service.dart';
import '../data/i18n_data.dart';
import '../services/audio_service.dart';
import '../widgets/activity_image.dart';

class ChecklistScreen extends StatefulWidget {
  final Child activeChild;
  final Map<String, MilestoneRecord> records;
  final Function(String milestoneId, MilestoneStatus status) onUpdateRecord;

  const ChecklistScreen({
    super.key,
    required this.activeChild,
    required this.records,
    required this.onUpdateRecord,
  });

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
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
  void didUpdateWidget(covariant ChecklistScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeChild.id != widget.activeChild.id) {
      _selectedBracket = AgeCalculation.fromChild(widget.activeChild).currentAgeBracket;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.activeChild.language;
    final t = UiTranslations.all[lang] ?? UiTranslations.all[Language.fr]!;

    var filteredMilestones = ContentService.milestones
        .where((m) => m.ageBracket == _selectedBracket)
        .toList();
    if (_selectedDomain != null) {
      filteredMilestones =
          filteredMilestones.where((m) => m.domain == _selectedDomain).toList();
    }

    final age = AgeCalculation.fromChild(widget.activeChild);
    final applicableRedFlags =
        ContentService.redFlags.where((rf) => rf.appliesAt(age.correctedMonths)).toList();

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

        // Liste des jalons
        Expanded(
          child: filteredMilestones.isEmpty
              ? const Center(child: Text('Aucun jalon répertorié pour ces filtres.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredMilestones.length,
                  itemBuilder: (context, index) {
                    final milestone = filteredMilestones[index];
                    final record = widget.records[milestone.id];
                    final status = record?.status ?? MilestoneStatus.unknown;
                    final text = milestone.text[lang] ?? milestone.text[Language.fr] ?? '';
                    final dColor = milestone.domain.color;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: milestone.isWatchItem
                              ? const Color(0xFFF59E0B)
                              : dColor.withAlpha(45),
                          width: milestone.isWatchItem ? 1.5 : 1.0,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // En-tête domaine + badge à surveiller
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3.5),
                                  decoration: BoxDecoration(
                                    color: milestone.domain.lightColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(milestone.domain.icon, size: 13, color: dColor),
                                      const SizedBox(width: 4),
                                      Text(
                                        milestone.domain.getTitle(lang),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: dColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (milestone.isWatchItem) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3.5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.warning_amber_rounded,
                                            color: Color(0xFFD97706), size: 13),
                                        SizedBox(width: 3),
                                        Text(
                                          'Repère clé',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFB45309),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                if (lang == Language.fr)
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEAF4FC),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: IconButton(
                                      constraints:
                                          const BoxConstraints(minWidth: 34, minHeight: 34),
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.volume_up_rounded,
                                          color: Color(0xFF2B7BB9), size: 19),
                                      onPressed: () {
                                        AudioService.speakText(
                                          text: text,
                                          language: lang,
                                          id: milestone.id,
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              text,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: Color(0xFF1A202C),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Boutons d'état (Acquis / Parfois / Pas encore)
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      backgroundColor: status == MilestoneStatus.achieved
                                          ? const Color(0xFF2DAA73)
                                          : const Color(0xFFF8FAFC),
                                      side: BorderSide(
                                        color: status == MilestoneStatus.achieved
                                            ? const Color(0xFF2DAA73)
                                            : Colors.grey.shade300,
                                      ),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: () => widget.onUpdateRecord(
                                        milestone.id, MilestoneStatus.achieved),
                                    child: Text(
                                      t.achieved,
                                      style: TextStyle(
                                        color: status == MilestoneStatus.achieved
                                            ? Colors.white
                                            : Colors.grey.shade700,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      backgroundColor: status == MilestoneStatus.emerging
                                          ? const Color(0xFFF59E0B)
                                          : const Color(0xFFF8FAFC),
                                      side: BorderSide(
                                        color: status == MilestoneStatus.emerging
                                            ? const Color(0xFFF59E0B)
                                            : Colors.grey.shade300,
                                      ),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: () => widget.onUpdateRecord(
                                        milestone.id, MilestoneStatus.emerging),
                                    child: Text(
                                      'Parfois',
                                      style: TextStyle(
                                        color: status == MilestoneStatus.emerging
                                            ? Colors.white
                                            : Colors.grey.shade700,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      backgroundColor: status == MilestoneStatus.notYet
                                          ? const Color(0xFFF08A38)
                                          : const Color(0xFFF8FAFC),
                                      side: BorderSide(
                                        color: status == MilestoneStatus.notYet
                                            ? const Color(0xFFF08A38)
                                            : Colors.grey.shade300,
                                      ),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: () => widget.onUpdateRecord(
                                        milestone.id, MilestoneStatus.notYet),
                                    child: Text(
                                      t.notYet,
                                      style: TextStyle(
                                        color: status == MilestoneStatus.notYet
                                            ? Colors.white
                                            : Colors.grey.shade700,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            if (isToFollow(status)) ...[
                              Builder(builder: (context) {
                                final activities = ContentService.activities
                                    .where((a) => a.milestoneIds.contains(milestone.id))
                                    .take(2)
                                    .toList();
                                if (activities.isEmpty) return const SizedBox();
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 12),
                                    const Row(
                                      children: [
                                        Icon(Icons.auto_awesome_rounded,
                                            size: 15, color: Color(0xFF2DAA73)),
                                        SizedBox(width: 5),
                                        Text(
                                          "Activités pour l'aider :",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: Color(0xFF1E7E53),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ...activities.map((a) {
                                      final aTitle =
                                          a.title[lang] ?? a.title[Language.fr] ?? '';
                                      final aDesc = a.description[lang] ??
                                          a.description[Language.fr] ??
                                          '';
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAF7F1),
                                          borderRadius: BorderRadius.circular(12),
                                          border:
                                              Border.all(color: const Color(0xFFC2E8D5)),
                                        ),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            ActivityThumbnailImage(imageUrl: a.imageUrl),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    aTitle,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 12,
                                                      color: Color(0xFF14532D),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    aDesc,
                                                    maxLines: 3,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      color: Color(0xFF1F2937),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (lang == Language.fr) ...[
                                              const SizedBox(width: 6),
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                                icon: const Icon(Icons.volume_up_rounded,
                                                    size: 18, color: Color(0xFF2DAA73)),
                                                onPressed: () => AudioService.speakText(
                                                  text: "$aTitle. $aDesc",
                                                  language: lang,
                                                  id: a.id,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                );
                              }),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Red Flags
        if (applicableRedFlags.isNotEmpty)
          Container(
            color: Colors.white,
            child: ExpansionTile(
              leading: const Icon(Icons.health_and_safety_rounded, color: Colors.red),
              title: const Text(
                "Signes d'alerte, quel que soit l'âge",
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.red, fontSize: 13.5),
              ),
              children: applicableRedFlags.map((rf) {
                final isUrgent = rf.urgency == RedFlagUrgency.urgent;
                final text = rf.text[lang] ?? rf.text[Language.fr] ?? '';
                return ListTile(
                  leading: Icon(Icons.warning_rounded,
                      color: isUrgent ? Colors.red : Colors.amber),
                  title: Text(text, style: const TextStyle(fontSize: 13)),
                  subtitle: Text(
                    isUrgent
                        ? 'Consulter sans attendre'
                        : 'En parler rapidement à un soignant',
                    style: TextStyle(
                      color: isUrgent ? Colors.red : Colors.amber.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
