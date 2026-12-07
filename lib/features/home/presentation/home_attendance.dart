import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/providers.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';

/// Today's attendance on the home screen. Check-in and check-out post to
/// the registry, and the timesheet loads that month's punches.
class HomeAttendanceCard extends StatelessWidget {
  const HomeAttendanceCard({
    super.key,
    required this.checkedIn,
    required this.checkedOut,
    required this.onCheckIn,
    required this.onCheckOut,
    required this.onTimeSheet,
  });

  final DateTime? checkedIn;
  final DateTime? checkedOut;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  final VoidCallback onTimeSheet;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool started = checkedIn != null;
    final bool finished = checkedOut != null;
    return DecoratedBox(
      decoration: _attendanceCard(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                HomeGlyph(
                  finished || started
                      ? AppImages.homeClockCheck
                      : AppImages.homeCalendar,
                  size: 40,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        started ? l10n.homeWorkStarted : l10n.homeAttendance,
                        style: AppText.listTitle.copyWith(fontSize: 15),
                      ),
                      if (!started)
                        Text(
                          l10n.homeAttendanceEmpty,
                          style: AppText.listSubtitle.copyWith(
                            color: homeSubtitle(context),
                            fontSize: 12,
                          ),
                        ),
                      if (started)
                        Text(
                          homeClock(checkedIn!),
                          style: AppText.pageTitle.copyWith(
                            fontSize: 22,
                            color: AppColors.primary,
                            height: 1.1,
                          ),
                        ),
                    ],
                  ),
                ),
                _StatusPill(
                  label: finished
                      ? l10n.homeAttendanceRecorded
                      : started
                      ? l10n.homeCheckedIn
                      : l10n.homeNotStarted,
                  done: started,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (!started)
              _AttendanceButton(
                label: l10n.homeCheckIn,
                asset: AppImages.homeCheckIn,
                fill: AppColors.primary,
                foreground: AppColors.onFilled,
                onTap: onCheckIn,
              )
            else if (!finished)
              _AttendanceButton(
                label: l10n.homeCheckOut,
                asset: AppImages.homeClockOut,
                fill: AppColors.priceDown,
                foreground: AppColors.onFilled,
                onTap: onCheckOut,
              ),
            const SizedBox(height: 8),
            Text(
              started && !finished
                  ? l10n.homeCheckOutHint
                  : l10n.homeCheckInHint,
              textAlign: TextAlign.center,
              style: AppText.listSubtitle.copyWith(
                color: homeSubtitle(context),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            _TimeSheetRow(onTap: onTimeSheet),
          ],
        ),
      ),
    );
  }
}

/// Supporting text on the home screen. Dark mode keeps the theme muted color.
Color homeSubtitle(BuildContext context) {
  Theme.of(context);
  return AppTone.isDark ? AppTone.muted : AppColors.primary;
}

class HomeGlyph extends StatelessWidget {
  const HomeGlyph(this.asset, {super.key, this.size = 24, this.color});

  final String asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}

class AttendancePromptPage extends StatelessWidget {
  const AttendancePromptPage({super.key, required this.checkingIn});

  final bool checkingIn;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color page = pageBackground(context);
    final bool dark = AppTone.isDark;
    return Scaffold(
      backgroundColor: page,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Column(
            children: <Widget>[
              const Spacer(),
              HomeGlyph(
                checkingIn ? AppImages.checkIn : AppImages.checkOut,
                size: 80,
              ),
              const SizedBox(height: 20),
              Text(
                checkingIn ? l10n.homeCheckInTitle : l10n.homeCheckOutTitle,
                textAlign: TextAlign.center,
                style: AppText.pageTitle.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                checkingIn ? l10n.homeCheckInBody : l10n.homeCheckOutBody,
                textAlign: TextAlign.center,
                style: AppText.listSubtitle.copyWith(
                  color: dark ? AppTone.muted : AppColors.outlinedLabel,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              _AttendanceButton(
                label: checkingIn ? l10n.homeCheckIn : l10n.homeCheckOut,
                fill: AppColors.confirmFill,
                foreground: AppColors.onFilled,
                onTap: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 12),
              _AttendanceButton(
                label: l10n.planCancel,
                fill: page,
                foreground: dark ? AppTone.muted : AppColors.outlinedLabel,
                border: AppColors.homeCardBorder,
                onTap: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AttendanceRecordedPage extends StatelessWidget {
  const AttendanceRecordedPage({
    super.key,
    required this.checkedIn,
    required this.checkedOut,
  });

  final DateTime checkedIn;
  final DateTime checkedOut;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Duration span = checkedOut.difference(checkedIn);
    final String worked = '${span.inHours}h ${span.inMinutes.remainder(60)}m';
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Column(
            children: <Widget>[
              const Spacer(),
              const HomeGlyph(AppImages.attendanceCheck, size: 80),
              const SizedBox(height: 16),
              Text(
                l10n.homeAttendanceRecorded,
                style: AppText.pageTitle.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.homeWorkedFor,
                style: AppText.listSubtitle.copyWith(
                  color: AppTone.isDark
                      ? AppTone.muted
                      : AppColors.outlinedLabel,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Text(worked, style: AppText.pageTitle.copyWith(fontSize: 24)),
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTone.card,
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                  border: Border.all(color: AppColors.homeCardBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _Stamp(
                        asset: AppImages.checkIn,
                        label: l10n.homeCheckInLabel,
                        value: homeClock(checkedIn, tight: true),
                      ),
                      const SizedBox(height: 10),
                      _Stamp(
                        asset: AppImages.checkOut,
                        label: l10n.homeCheckOutLabel,
                        value: homeClock(checkedOut, tight: true),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              _AttendanceButton(
                label: l10n.doneAction,
                fill: AppColors.confirmFill,
                foreground: AppColors.onFilled,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _monthShort = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _weekdayLetter = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// Monday–Friday count for the month containing [day].
int monthWeekdays(DateTime day) {
  final DateTime start = DateTime(day.year, day.month, 1);
  final DateTime end = DateTime(day.year, day.month + 1, 0);
  var count = 0;
  for (
    DateTime date = start;
    !date.isAfter(end);
    date = date.add(const Duration(days: 1))
  ) {
    if (date.weekday != DateTime.saturday && date.weekday != DateTime.sunday) {
      count++;
    }
  }
  return count;
}

String punchClockLabel(String raw) {
  final RegExpMatch? match = RegExp(r'^(\d{1,2}):(\d{2})')
      .firstMatch(raw.trim());
  if (match == null) {
    return raw.trim();
  }
  var hour = int.parse(match.group(1)!);
  final String minute = match.group(2)!;
  final String suffix = hour >= 12 ? 'PM' : 'AM';
  hour = hour % 12;
  if (hour == 0) {
    hour = 12;
  }
  return '${hour.toString().padLeft(2, '0')}:$minute $suffix';
}

class AttendanceHistoryPage extends ConsumerStatefulWidget {
  const AttendanceHistoryPage({super.key});

  @override
  ConsumerState<AttendanceHistoryPage> createState() =>
      _AttendanceHistoryPageState();
}

class _AttendanceHistoryPageState extends ConsumerState<AttendanceHistoryPage> {
  late DateTime _month;
  late DateTime _selected;
  List<AttendancePunch> _punches = <AttendancePunch>[];
  bool _loading = true;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selected = DateTime(now.year, now.month, now.day);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final int generation = ++_request;
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || generation != _request) {
      return;
    }
    final String saved = account == null
        ? ''
        : registryUserId(account.serverBody);
    final String user = saved.isNotEmpty ? saved : (account?.email ?? '');
    if (user.isEmpty) {
      setState(() {
        _loading = false;
        _punches = <AttendancePunch>[];
        _error = null;
      });
      return;
    }
    final String kebele = account?.kebele.trim() ?? '';
    final bool coded = RegExp(r'^ET\d').hasMatch(kebele);
    final DateTime from = DateTime(_month.year, _month.month, 1);
    final DateTime to = DateTime(_month.year, _month.month + 1, 0);
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final List<AttendancePunch> rows = <AttendancePunch>[];
    String? error;
    var start = 0;
    while (start < 300) {
      final ApiResult result = await api.attendancePunches(
        user: user,
        fromDate: formatIsoDate(from),
        toDate: formatIsoDate(to),
        kebele: coded ? kebele : '',
        limit: 50,
        start: start,
      );
      if (!mounted || generation != _request) {
        return;
      }
      if (!result.ok) {
        error = result.message;
        break;
      }
      final List<AttendancePunch> batch = attendancePunchesFromResponse(
        result.json,
      );
      rows.addAll(batch);
      final int total = attendancePunchTotal(result.json);
      start += 50;
      if (batch.isEmpty || rows.length >= total) {
        break;
      }
    }
    rows.sort((AttendancePunch a, AttendancePunch b) {
      final int byDate = a.punchedDate.compareTo(b.punchedDate);
      return byDate != 0 ? byDate : a.checkIn.compareTo(b.checkIn);
    });
    if (!mounted || generation != _request) {
      return;
    }
    setState(() {
      _loading = false;
      _punches = rows;
      _error = rows.isEmpty ? error : null;
    });
  }

  void _shiftMonth(int delta) {
    final DateTime next = DateTime(_month.year, _month.month + delta);
    final DateTime today = DateTime.now();
    final DateTime selected =
        today.year == next.year && today.month == next.month
        ? DateTime(today.year, today.month, today.day)
        : DateTime(next.year, next.month, 1);
    setState(() {
      _month = next;
      _selected = selected;
      _punches = <AttendancePunch>[];
      _error = null;
      _loading = true;
    });
    _load();
  }

  void _select(DateTime day) {
    final DateTime date = DateTime(day.year, day.month, day.day);
    if (date.year != _month.year || date.month != _month.month) {
      setState(() {
        _month = DateTime(date.year, date.month);
        _selected = date;
        _punches = <AttendancePunch>[];
        _error = null;
        _loading = true;
      });
      _load();
      return;
    }
    setState(() => _selected = date);
  }

  int _attended() {
    final Set<String> days = <String>{};
    for (final AttendancePunch row in _punches) {
      if (row.checkIn.isEmpty) {
        continue;
      }
      final DateTime? date = row.punchedOn;
      if (date == null ||
          date.year != _month.year ||
          date.month != _month.month) {
        continue;
      }
      days.add(row.punchedDate);
    }
    return days.length;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Theme.of(context);
    final bool dark = AppTone.isDark;
    return Scaffold(
      backgroundColor: dark ? AppColors.darkPage : AppColors.homeBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: <Widget>[
                  const AppBackButton(),
                  Text(
                    l10n.homeTimeSheet,
                    style: AppText.pageTitle.copyWith(fontSize: 20),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: <Widget>[
                _TimesheetSummary(
                  attended: _attended(),
                  workingDays: monthWeekdays(_month),
                ),
                const SizedBox(height: 12),
                _TimesheetWeek(
                  month: _month,
                  selected: _selected,
                  punched: <String>{
                    for (final AttendancePunch row in _punches) row.punchedDate,
                  },
                  onPrevious: () => _shiftMonth(-1),
                  onNext: () => _shiftMonth(1),
                  onSelect: _select,
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.timesheetRecent,
                  style: AppText.listSubtitle.copyWith(
                    color: AppTone.muted,
                    fontSize: 12,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 10),
                if (_punches.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      _loading ? '' : (_error ?? l10n.homeAttendanceEmpty),
                      textAlign: TextAlign.center,
                      style: AppText.listSubtitle.copyWith(
                        color: homeSubtitle(context),
                      ),
                    ),
                  )
                else
                  for (final AttendancePunch punch in _punches)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _TimesheetRecord(punch: punch),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimesheetSummary extends StatelessWidget {
  const _TimesheetSummary({required this.attended, required this.workingDays});

  final int attended;
  final int workingDays;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: _attendanceCard(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: <Widget>[
            const HomeGlyph(AppImages.homeCalendar, size: 40),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.timesheetThisMonth,
                  style: AppText.listSubtitle.copyWith(
                    color: homeSubtitle(context),
                    fontSize: 14,
                  ),
                ),
                Text(
                  '$attended/$workingDays',
                  style: AppText.listTitle.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.timesheetWorkingDays,
                  style: AppText.listSubtitle.copyWith(
                    color: homeSubtitle(context),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimesheetWeek extends StatelessWidget {
  const _TimesheetWeek({
    required this.month,
    required this.selected,
    required this.punched,
    required this.onPrevious,
    required this.onNext,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selected;
  final Set<String> punched;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final DateTime start = selected.subtract(
      Duration(days: selected.weekday % 7),
    );
    return DecoratedBox(
      decoration: _attendanceCard(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Row(
                children: <Widget>[
                  _MonthArrow(onTap: onPrevious),
                  const SizedBox(width: 8),
                  Text(
                    '${_monthNames[month.month - 1]} ${month.year}',
                    style: AppText.listTitle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _MonthArrow(forward: true, onTap: onNext),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE4DFCF)),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                for (var index = 0; index < 7; index++)
                  Expanded(child: _day(start.add(Duration(days: index)))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _day(DateTime day) {
    final bool selected =
        day.year == this.selected.year &&
        day.month == this.selected.month &&
        day.day == this.selected.day;
    final bool inMonth = day.year == month.year && day.month == month.month;
    final bool marked = punched.contains(formatIsoDate(day));
    final Color ink = selected
        ? Colors.white
        : (inMonth ? AppTone.ink : AppTone.muted);
    return InkWell(
      onTap: () => onSelect(day),
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: const BorderRadius.all(Radius.circular(14)),
          ),
          child: SizedBox(
            width: 36,
            height: 52,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  _weekdayLetter[day.weekday - 1],
                  style: AppText.listSubtitle.copyWith(
                    color: selected ? Colors.white : AppTone.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${day.day}',
                  style: AppText.listTitle.copyWith(
                    color: marked && !selected ? AppColors.primary : ink,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthArrow extends StatelessWidget {
  const _MonthArrow({required this.onTap, this.forward = false});

  final VoidCallback onTap;
  final bool forward;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            border: Border.all(color: const Color(0xFFE4DFCF)),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(7)),
            child: SizedBox(
              width: 28,
              height: 28,
              child: Center(
                child: Transform.flip(
                  flipX: forward,
                  child: Transform.scale(
                    scale: 1.15,
                    child: SvgPicture.asset(
                      AppImages.btnBack,
                      width: 28,
                      height: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimesheetRecord extends StatelessWidget {
  const _TimesheetRecord({required this.punch});

  final AttendancePunch punch;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? date = punch.punchedOn;
    final String weekday = date == null ? '' : _weekdayShort[date.weekday - 1];
    final String day = date == null ? '' : '${date.day}';
    final String month = date == null ? '' : _monthShort[date.month - 1];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 52,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                weekday,
                style: AppText.listSubtitle.copyWith(color: AppTone.muted),
              ),
              Text(day, style: AppText.listTitle.copyWith(fontSize: 20)),
              Text(
                month,
                style: AppText.listSubtitle.copyWith(color: AppTone.muted),
              ),
            ],
          ),
        ),
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (punch.checkIn.isNotEmpty)
                          Text(
                            l10n.timesheetCheckInAt(
                              punchClockLabel(punch.checkIn),
                            ),
                            style: AppText.listSubtitle.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        if (punch.checkOut.isNotEmpty)
                          Text(
                            l10n.timesheetCheckOutAt(
                              punchClockLabel(punch.checkOut),
                            ),
                            style: AppText.listSubtitle.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        if (punch.checkIn.isEmpty && punch.checkOut.isEmpty)
                          Text(
                            punch.status,
                            style: AppText.listSubtitle.copyWith(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (punch.hoursLogged.isNotEmpty)
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.greenBackground,
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Text(
                          punch.hoursLogged,
                          style: AppText.listSubtitle.copyWith(
                            color: const Color(0xFF1F5E3B),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String homeClock(DateTime time, {bool tight = false}) {
  final int hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final String hh = hour.toString().padLeft(2, '0');
  final String mm = time.minute.toString().padLeft(2, '0');
  final String suffix = time.hour >= 12 ? 'PM' : 'AM';
  return tight ? '$hh:$mm$suffix' : '$hh:$mm $suffix';
}

BoxDecoration _attendanceCard() {
  return BoxDecoration(
    color: AppTone.card,
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    border: Border.all(color: AppColors.homeCardBorder),
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final Color tone = done ? AppColors.primary : const Color(0xFF7A4E00);
    final Color fill = done ? AppColors.greenBackground : const Color(0xFFFBEFD5);
    final Color border = done ? AppColors.primary : const Color(0xFFF2B54A);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: AppText.listSubtitle.copyWith(
            color: tone,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _TimeSheetRow extends StatelessWidget {
  const _TimeSheetRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkPage
              : AppColors.greenBackground,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(l10n.homeTimeSheet, style: AppText.listTitle),
                    Text(
                      l10n.homeTimeSheetHint,
                      style: AppText.listSubtitle.copyWith(
                        color: homeSubtitle(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppTone.link),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.asset, required this.label, required this.value});

  final String asset;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final Color labelColor = AppTone.isDark
        ? AppTone.muted
        : const Color(0xFF6E7A70);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ClipRect(
          child: SizedBox(
            width: 20,
            height: 20,
            child: OverflowBox(
              alignment: Alignment.center,
              minWidth: 46,
              maxWidth: 46,
              minHeight: 46,
              maxHeight: 46,
              child: HomeGlyph(asset, size: 46),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 108,
          child: Text(
            label,
            style: AppText.listSubtitle.copyWith(
              color: labelColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ),
        Text(
          value,
          style: AppText.listTitle.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _AttendanceButton extends StatelessWidget {
  const _AttendanceButton({
    required this.label,
    required this.fill,
    required this.foreground,
    required this.onTap,
    this.asset,
    this.border,
  });

  final String label;
  final String? asset;
  final Color fill;
  final Color foreground;
  final Color? border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(color: border ?? fill),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (asset != null) ...<Widget>[
                HomeGlyph(asset!, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: AppText.listTitle.copyWith(
                  color: foreground,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
