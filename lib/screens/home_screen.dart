import 'package:flutter/material.dart';
import '../models/child.dart';
import '../models/milestone.dart';
import '../models/growth.dart';
import '../services/storage_service.dart';
import '../services/alert_service.dart';
import '../services/analytics_service.dart';
import '../services/content_service.dart';
import '../widgets/header_bar.dart';
import '../widgets/child_modal.dart';
import '../widgets/alert_banner.dart';
import 'checklist_screen.dart';
import 'trajectory_screen.dart';
import 'growth_screen.dart';
import 'activities_screen.dart';
import 'assistant_screen.dart';
import 'consultation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Child> _children = [];
  Child? _activeChild;
  Map<String, MilestoneRecord> _records = {};
  List<GrowthMeasurement> _measurements = [];
  int _currentIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final children = await StorageService.getChildren();
    final activeId = await StorageService.getActiveChildId();
    final active = children.firstWhere((c) => c.id == activeId, orElse: () => children.first);
    final records = await StorageService.getMilestoneRecords(active.id);
    final measurements = await StorageService.getMeasurements(active.id);

    setState(() {
      _children = children;
      _activeChild = active;
      _records = records;
      _measurements = measurements;
      _isLoading = false;
    });
    AnalyticsService.syncAll(event: 'app_open');
  }

  void _onSelectChild(String id) async {
    await StorageService.setActiveChildId(id);
    final active = _children.firstWhere((c) => c.id == id);
    final records = await StorageService.getMilestoneRecords(id);
    final measurements = await StorageService.getMeasurements(id);

    setState(() {
      _activeChild = active;
      _records = records;
      _measurements = measurements;
    });
  }

  void _onSaveChild(Child child) async {
    final index = _children.indexWhere((c) => c.id == child.id);
    if (index >= 0) {
      _children[index] = child;
    } else {
      _children.add(child);
    }
    await StorageService.saveChildren(_children);
    _onSelectChild(child.id);
    AnalyticsService.syncAll(event: 'child_saved');
  }

  void _onUpdateRecord(String milestoneId, MilestoneStatus status) async {
    if (_activeChild == null) return;
    final updated = await StorageService.saveMilestoneStatus(
      childId: _activeChild!.id,
      milestoneId: milestoneId,
      status: status,
    );
    setState(() {
      _records[milestoneId] = updated;
    });
    AnalyticsService.syncAll(event: 'milestone_updated');
  }

  void _openChildModal({Child? child}) {
    showDialog(
      context: context,
      builder: (context) => ChildModal(
        initialChild: child,
        currentLanguage: _activeChild?.language ?? Language.fr,
        onSave: _onSaveChild,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _activeChild == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF2B7BB9))),
      );
    }

    return ValueListenableBuilder<int>(
      valueListenable: ContentService.revision,
      builder: (context, _, __) {
        final alertReport = AlertService.evaluate(
          _activeChild!,
          _records,
          measurements: _measurements,
        );

        final pages = [
          ChecklistScreen(
            activeChild: _activeChild!,
            records: _records,
            onUpdateRecord: _onUpdateRecord,
          ),
          TrajectoryScreen(
            activeChild: _activeChild!,
            records: _records,
          ),
          GrowthScreen(
            activeChild: _activeChild!,
            onMeasurementsChanged: (list) => setState(() => _measurements = list),
          ),
          ActivitiesScreen(
            activeChild: _activeChild!,
          ),
          AssistantScreen(
            activeChild: _activeChild!,
            records: _records,
          ),
          ConsultationScreen(
            activeChild: _activeChild!,
            records: _records,
          ),
        ];

        final navItems = [
          const _BottomTabSpec(Icons.fact_check_rounded, 'Jalons'),
          const _BottomTabSpec(Icons.insights_rounded, 'Trajectoire'),
          const _BottomTabSpec(Icons.monitor_weight_rounded, 'Croissance'),
          const _BottomTabSpec(Icons.toys_rounded, 'Activités'),
          const _BottomTabSpec(Icons.smart_toy_rounded, 'Assistant'),
          _BottomTabSpec(Icons.calendar_month_rounded, 'RDV', badgeCount: alertReport.highCount),
        ];

        return Scaffold(
          backgroundColor: const Color(0xFFF3F7FB),
          appBar: HeaderBar(
            childrenList: _children,
            activeChild: _activeChild!,
            onSelectChild: _onSelectChild,
            onOpenAddChild: () => _openChildModal(),
            onOpenEditChild: () => _openChildModal(child: _activeChild),
            onLanguageChange: (lang) {
              final updated = Child(
                id: _activeChild!.id,
                name: _activeChild!.name,
                birthDate: _activeChild!.birthDate,
                sex: _activeChild!.sex,
                isPremature: _activeChild!.isPremature,
                gestationalWeeks: _activeChild!.gestationalWeeks,
                language: lang,
              );
              _onSaveChild(updated);
            },
          ),
          body: Column(
            children: [
              if (_currentIndex != 5)
                AlertBanner(
                  report: alertReport,
                  language: _activeChild!.language,
                  onOpenConsultation: () => setState(() => _currentIndex = 5),
                ),
              Expanded(child: pages[_currentIndex]),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1B5B91), // Bleu Océan profond du logo
                  Color(0xFF2370AE), // Bleu lumineux du logo
                ],
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B5B91).withAlpha(65),
                  blurRadius: 14,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(navItems.length, (idx) {
                    final item = navItems[idx];
                    final isSelected = _currentIndex == idx;
                    return Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() => _currentIndex = idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white.withAlpha(42) : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            border: isSelected
                                ? Border.all(color: Colors.white.withAlpha(70), width: 1)
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _NavBadge(
                                count: item.badgeCount,
                                child: Icon(
                                  item.icon,
                                  size: isSelected ? 23 : 21,
                                  color: isSelected
                                      ? const Color(0xFFFFD166) // Jaune/Or étoile du logo
                                      : Colors.white.withAlpha(200),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                  color: isSelected ? Colors.white : Colors.white.withAlpha(200),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BottomTabSpec {
  final IconData icon;
  final String label;
  final int badgeCount;
  const _BottomTabSpec(this.icon, this.label, {this.badgeCount = 0});
}

class _NavBadge extends StatelessWidget {
  final int count;
  final Widget child;
  const _NavBadge({required this.count, required this.child});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: -7,
          top: -5,
          child: Container(
            padding: const EdgeInsets.all(3.5),
            decoration: BoxDecoration(
              color: const Color(0xFFE53935),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.3),
            ),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
