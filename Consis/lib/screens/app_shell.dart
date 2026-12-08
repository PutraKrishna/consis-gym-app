import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/dimens.dart';
import '../state/exercise_controller.dart';
import '../state/home_controller.dart';
import 'exercise_list_screen.dart';
import 'home_screen.dart';
import 'rest_timer_screen.dart';

/// Three destinations, no FAB: Beranda, Gerakan, Timer.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index = widget.initialIndex;

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    if (index == 0) {
      context.read<HomeController>().load();
    } else if (index == 1) {
      context.read<ExerciseController>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: context.colors.bg,
            systemNavigationBarIconBrightness: dark
                ? Brightness.light
                : Brightness.dark,
          ),
      child: Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          HomeScreen(
            onOpenExercises: () => _select(1),
            onOpenTimer: () => _select(2),
          ),
          const ExerciseListScreen(),
          const RestTimerScreen(),
        ],
      ),
      bottomNavigationBar: _ConsisNavBar(index: _index, onSelect: _select),
      ),
    );
  }
}

class _ConsisNavBar extends StatelessWidget {
  const _ConsisNavBar({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const List<({IconData icon, String label})> _tabs =
      <({IconData icon, String label})>[
        (icon: Icons.home_outlined, label: 'Beranda'),
        (icon: Icons.fitness_center, label: 'Gerakan'),
        (icon: Icons.timer_outlined, label: 'Timer'),
      ];

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.border, width: AppSize.border),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSize.navbarHeight,
          child: Row(
            children: <Widget>[
              for (int i = 0; i < _tabs.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: _tabs[i].icon,
                    label: _tabs[i].label,
                    selected: i == index,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final Color foreground = selected ? colors.accent : colors.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkResponse(
        onTap: onTap,
        highlightShape: BoxShape.rectangle,
        containedInkWell: true,
        child: SizedBox(
          height: AppSize.navbarHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 22, color: foreground),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                label,
                style: context.type.caption.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Container(
                width: 24,
                height: 2,
                decoration: BoxDecoration(
                  color: selected ? colors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
