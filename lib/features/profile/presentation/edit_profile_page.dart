import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../weather/presentation/weather_scaffold.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/status_screen.dart';
import '../../../core/widgets/app_choice_chip.dart';
import '../../../core/widgets/app_text_field.dart';
import '../application/farmer_profile.dart';

class EditProfilePage extends ConsumerWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<FarmerProfile> profile = ref.watch(farmerProfileProvider);
    return WeatherScaffold(
      title: l10n.editProfile,
      body: profile.when(
        loading: () => const SizedBox.shrink(),
        error: (Object _, StackTrace _) => const SizedBox.shrink(),
        data: (FarmerProfile value) {
          return _EditForm(initial: value.resolved(l10n));
        },
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({required this.initial});

  final FarmerProfile initial;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late final TextEditingController _name;
  late final TextEditingController _fayda;
  late final TextEditingController _location;
  late final TextEditingController _land;
  late final List<String> _crops;
  late final List<String> _livestock;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final FarmerProfile profile = widget.initial;
    _name = TextEditingController(text: profile.name);
    _fayda = TextEditingController(text: profile.faydaId);
    _location = TextEditingController(text: profile.location);
    _land = TextEditingController(text: profile.landHectares);
    _crops = List<String>.of(profile.cropIds);
    _livestock = List<String>.of(profile.livestockIds);
  }

  @override
  void dispose() {
    _name.dispose();
    _fayda.dispose();
    _location.dispose();
    _land.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = AppLocalizations.of(context).nameRequired);
      return;
    }
    await ref
        .read(farmerProfileProvider.notifier)
        .save(
          FarmerProfile(
            name: name,
            faydaId: _fayda.text.trim(),
            location: _location.text.trim(),
            landHectares: _land.text.trim(),
            cropIds: List<String>.of(_crops),
            livestockIds: List<String>.of(_livestock),
            saved: true,
          ),
        );
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatusScreen(
          icon: Icons.check,
          title: l10n.profileUpdated,
          message: l10n.profileUpdatedMessage,
          primaryLabel: l10n.viewProfile,
          onPrimary: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
          secondaryLabel: l10n.makeMoreChanges,
          onSecondary: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _toggle(List<String> selected, String id) {
    setState(() {
      if (selected.contains(id)) {
        selected.remove(id);
      } else {
        selected.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: <Widget>[
        const Center(child: _Photo()),
        const SizedBox(height: 8),
        Text(
          l10n.tapToChangePhoto,
          textAlign: TextAlign.center,
          style: AppText.listSubtitle.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 20),
        AppTextField(
          label: l10n.fullName,
          controller: _name,
          icon: Icons.person_outline,
          textInputAction: TextInputAction.next,
          errorText: _nameError,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: l10n.faydaId,
          controller: _fayda,
          icon: Icons.badge_outlined,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: l10n.profileLocation,
          controller: _location,
          icon: Icons.location_on_outlined,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: l10n.landSizeHa,
          controller: _land,
          icon: Icons.straighten,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 20),
        Text(l10n.crops.toUpperCase(), style: AppText.meta),
        const SizedBox(height: 8),
        _Chips(
          catalog: cropCatalog,
          selected: _crops,
          label: (String id) => cropLabel(l10n, id),
          onTap: (String id) => _toggle(_crops, id),
        ),
        const SizedBox(height: 16),
        Text(l10n.livestock.toUpperCase(), style: AppText.meta),
        const SizedBox(height: 8),
        _Chips(
          catalog: livestockCatalog,
          selected: _livestock,
          label: (String id) => livestockLabel(l10n, id),
          onTap: (String id) => _toggle(_livestock, id),
        ),
        const SizedBox(height: 24),
        AppButton(label: l10n.saveChanges, onPressed: _save),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.greenBackground,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 80,
        child: Icon(Icons.person, color: AppColors.toggleOnEnd, size: 36),
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({
    required this.catalog,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final List<String> catalog;
  final List<String> selected;
  final String Function(String id) label;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final String id in catalog)
          AppChoiceChip(
            label: label(id),
            selected: selected.contains(id),
            showCheck: true,
            onTap: () => onTap(id),
          ),
      ],
    );
  }
}
