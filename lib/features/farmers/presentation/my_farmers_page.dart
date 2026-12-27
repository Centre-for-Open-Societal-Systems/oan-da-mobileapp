import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/light_app_bar.dart';
import 'farmer_assignments_page.dart';
import 'farmer_visits_page.dart';
import 'farmers_widgets.dart';
import 'my_farmers_list_page.dart';

/// My farmers, Visits, and Assignments. Opened from the My farmers service.
class MyFarmersPage extends StatelessWidget {
  const MyFarmersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.myFarmers, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('my-farmers-menu'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                FarmerMenuTile(
                  icon: Icons.groups,
                  label: l10n.myFarmers,
                  onTap: () => _open(context, const MyFarmersListPage()),
                ),
                const SizedBox(height: 12),
                FarmerMenuTile(
                  icon: Icons.location_on,
                  label: l10n.visitVisits,
                  onTap: () => _open(context, const FarmerVisitsPage()),
                ),
                const SizedBox(height: 12),
                FarmerMenuTile(
                  icon: Icons.assignment,
                  label: l10n.farmersAssignments,
                  onTap: () => _open(context, const FarmerAssignmentsPage()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}
