import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../grievances/presentation/da_raise_grievance_page.dart';

/// Family members from `GET /v1/da-services/profile/my_profile`.
class DaFamilyPage extends StatefulWidget {
  const DaFamilyPage({super.key, required this.members});

  final List<DaFamilyMember> members;

  @override
  State<DaFamilyPage> createState() => _DaFamilyPageState();
}

class _DaFamilyPageState extends State<DaFamilyPage> {
  late final List<DaFamilyMember> _members = List<DaFamilyMember>.of(
    widget.members,
  );

  Future<void> _add() async {
    final _AddedFamily? created = await Navigator.of(context).push(
      MaterialPageRoute<_AddedFamily>(builder: (_) => const DaAddMemberPage()),
    );
    if (created == null || !mounted) {
      return;
    }
    setState(() => _members.add(created.member));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(created.message)));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.profileMine,
                  backgroundColor: AppTone.card,
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
                const Divider(height: 1, color: AppColors.buttonBorder),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                _SectionCard(
                  icon: Icons.groups_outlined,
                  title: l10n.profileFamily,
                  body: l10n.profileFamilyBody,
                ),
                const SizedBox(height: 12),
                AppButton(label: '+ ${l10n.profileAddMember}', onPressed: _add),
                const SizedBox(height: 12),
                if (_members.isEmpty)
                  Text(
                    l10n.profileNoFamily,
                    style: AppText.listSubtitle.copyWith(fontSize: 13),
                  )
                else
                  for (
                    var index = 0;
                    index < _members.length;
                    index++
                  ) ...<Widget>[
                    _MemberCard(
                      number: index + 1,
                      member: _members[index],
                      l10n: l10n,
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddedFamily {
  const _AddedFamily({required this.member, required this.message});

  final DaFamilyMember member;
  final String message;
}

class DaAddMemberPage extends ConsumerStatefulWidget {
  const DaAddMemberPage({super.key});

  @override
  ConsumerState<DaAddMemberPage> createState() => _DaAddMemberPageState();
}

class _DaAddMemberPageState extends ConsumerState<DaAddMemberPage> {
  final TextEditingController _name = TextEditingController();
  String _relationship = '';
  DateTime? _birth;
  String _error = '';
  bool _saving = false;

  static const List<(String, String)> _relationships = <(String, String)>[
    ('Spouse', 'REL_SPOUSE'),
    ('Son', 'REL_SON'),
    ('Daughter', 'REL_DAUGHTER'),
    ('Brother', 'REL_BROTHER'),
    ('Sister', 'REL_SISTER'),
    ('Father', 'REL_FATHER'),
    ('Mother', 'REL_MOTHER'),
  ];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickRelationship() async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final (String label, String code) in _relationships)
                ListTile(
                  title: Text(label),
                  onTap: () => Navigator.of(context).pop(code),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _relationship = picked);
    }
  }

  Future<void> _pickBirth() async {
    final DateTime today = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(today.year - 20),
      firstDate: DateTime(today.year - 100),
      lastDate: today,
    );
    if (picked != null && mounted) {
      setState(() => _birth = picked);
    }
  }

  Future<void> _save(AppLocalizations l10n) async {
    if (_saving) {
      return;
    }
    final String name = _name.text.trim();
    if (name.isEmpty || _relationship.isEmpty || _birth == null) {
      setState(() => _error = l10n.cancelRequired);
      return;
    }
    final String birth =
        '${_birth!.year.toString().padLeft(4, '0')}-'
        '${_birth!.month.toString().padLeft(2, '0')}-'
        '${_birth!.day.toString().padLeft(2, '0')}';
    setState(() {
      _saving = true;
      _error = '';
    });
    final String? failure = await _submit(l10n, name, birth);
    if (!mounted) {
      return;
    }
    if (failure != null) {
      setState(() {
        _saving = false;
        _error = failure;
      });
      return;
    }
  }

  /// Posts the family addition. Returns an error, or pops the page on success.
  Future<String?> _submit(
    AppLocalizations l10n,
    String name,
    String birth,
  ) async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return '';
    }
    if (account == null || account.token.isEmpty) {
      return l10n.tryAgainMoment;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return l10n.tryAgainMoment;
    }
    final String userId = registryUserId(account.serverBody);
    if (userId.isEmpty) {
      return l10n.tryAgainMoment;
    }
    final String relationship = profileRelationshipCode(_relationship);
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .submitProfileChange(
            profileAddChangeBody(
              userId: userId,
              clientOpId: newClientOpId(),
              section: 'Family members',
              property: 'family:new',
              value: <String, Object?>{
                'name': name,
                'relationship': relationship,
                'date_of_birth': birth,
              },
            ),
          );
      if (!mounted) {
        return '';
      }
      if (!result.ok) {
        return result.message ?? l10n.tryAgainMoment;
      }
      Navigator.of(context).pop(
        _AddedFamily(
          member: DaFamilyMember(
            id: '',
            name: name,
            relationship: relationship,
            dateOfBirth: birth,
          ),
          message: profileResponseMessage(result.json),
        ),
      );
      return null;
    } on Object {
      return l10n.tryAgainMoment;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.profileAddMember,
                  backgroundColor: AppTone.card,
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
                const Divider(height: 1, color: AppColors.buttonBorder),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTone.card,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    border: Border.all(color: AppColors.buttonBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.profileNewDependentsNote,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          label: l10n.profileGivenName,
                          controller: _name,
                        ),
                        const SizedBox(height: 14),
                        _SelectField(
                          label: l10n.profileRelationship,
                          value: _relationship.isEmpty
                              ? l10n.profileSelect
                              : profileLabel(_relationship),
                          filled: _relationship.isNotEmpty,
                          onTap: _pickRelationship,
                        ),
                        const SizedBox(height: 14),
                        _SelectField(
                          label: l10n.profileDateOfBirth,
                          value: _birth == null
                              ? l10n.profileSelect
                              : _profileDate(_birth!),
                          filled: _birth != null,
                          onTap: _pickBirth,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.profileMembershipNote,
                          style: AppText.listSubtitle.copyWith(fontSize: 12),
                        ),
                        if (_error.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            _error,
                            style: AppText.listSubtitle.copyWith(
                              color: AppColors.priceDown,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        AppButton(
                          label: l10n.beneficiariesAddAction,
                          onPressed: _saving ? null : () => _save(l10n),
                        ),
                        const SizedBox(height: AppButton.gap),
                        AppButton.secondary(
                          label: l10n.cancel,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.number,
    required this.member,
    required this.l10n,
  });

  final int number;
  final DaFamilyMember member;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final String relationship = profileLabel(member.relationship);
    final String birth = member.dateOfBirth.isEmpty
        ? l10n.farmerProfileDash
        : _profileDateText(member.dateOfBirth);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('$number', style: AppText.listTitle.copyWith(fontSize: 16)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    member.name,
                    style: AppText.listTitle.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  _Chip(
                    text:
                        '${l10n.profileRelationship}: ${relationship.isEmpty ? l10n.farmerProfileDash : relationship}',
                  ),
                  const SizedBox(height: 6),
                  _Chip(text: '${l10n.profileDob}: $birth'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(text, style: AppText.listSubtitle.copyWith(fontSize: 12)),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.greenBackground,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: SizedBox.square(
                dimension: 42,
                child: Icon(icon, color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppText.listTitle.copyWith(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectField extends StatelessWidget {
  const _SelectField({
    required this.label,
    required this.value,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('${label.toUpperCase()}*', style: AppText.meta),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: filled ? AppColors.greenBackground : AppColors.surface,
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              border: Border.all(color: AppColors.homeCardBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      value,
                      style: AppText.listTitle.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: filled
                            ? AppColors.visitGreen
                            : AppColors.fieldPlaceholder,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: filled
                        ? AppColors.visitGreen
                        : AppColors.fieldPlaceholder,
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

String _profileDate(DateTime day) {
  const List<String> months = <String>[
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
  return '${day.day.toString().padLeft(2, '0')} ${months[day.month - 1]} ${day.year}';
}

String _profileDateText(String raw) {
  final DateTime? parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return raw;
  }
  return _profileDate(parsed);
}
