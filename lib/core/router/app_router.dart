import 'package:go_router/go_router.dart';
import '../../features/attendance/presentation/pages/today_page.dart';
import '../../features/calendar/presentation/pages/calendar_page.dart';
import '../../features/subjects/presentation/pages/subjects_page.dart';
import '../../features/timetable/presentation/pages/timetable_page.dart';
import '../widgets/app_shell.dart';
import '../widgets/section_placeholder.dart';
import '../utils/day_utils.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/today',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/today',
              builder: (context, state) {
                final dateText = state.uri.queryParameters['date'];
                final parsed = dateText == null ? null : DateTime.tryParse(dateText);

                return TodayPage(
                  initialDate: parsed == null ? null : dateOnly(parsed),
                  jumpId: state.uri.queryParameters['jump'],
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/timetable',
              builder: (context, state) => const TimetablePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/calendar',
              builder: (context, state) => const CalendarPage(),
            ),
          ],
        ),StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/subjects',
              builder: (context, state) => const SubjectsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) =>
              const SectionPlaceholder(title: 'Settings'),
            ),
          ],
        ),
      ],
    ),
  ],
);