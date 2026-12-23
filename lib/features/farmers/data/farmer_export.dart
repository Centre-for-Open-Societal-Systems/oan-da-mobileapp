import '../../../core/l10n/app_localizations.dart';
import '../../da/data/da_services.dart';
import '../presentation/my_farmer_filters.dart';

const List<String> farmerExportHeaders = <String>[
  'Name',
  'Farmer ID',
  'Phone',
  'Kebele',
  'Woreda',
  'Zone',
  'Region',
  'Status',
  'Land',
  'Plots',
  'Approved date',
];

List<List<String>> farmerExportRows(
  List<RegistryFarmer> farmers,
  AppLocalizations l10n,
) {
  return <List<String>>[
    for (final RegistryFarmer farmer in farmers)
      farmerExportColumns(farmer, l10n),
  ];
}

List<String> farmerExportColumns(RegistryFarmer farmer, AppLocalizations l10n) {
  final String id = farmer.regId.isNotEmpty ? farmer.regId : farmer.farmerId;
  final String phone = displayFarmerPhone(farmer.phone);
  return <String>[
    farmer.name,
    id,
    phone,
    farmer.kebele.isEmpty ? l10n.farmerProfileDash : farmer.kebele,
    farmer.woreda,
    farmer.zone,
    farmer.region,
    myFarmerStatusLabel(farmer, l10n),
    _landLabel(farmer.landHectares),
    '${farmer.plotCount}',
    _approvedDate(farmer.registeredAt, l10n),
  ];
}

String _landLabel(double hectares) {
  if (hectares == hectares.roundToDouble()) {
    return '${hectares.toInt()} ha';
  }
  return '$hectares ha';
}

String _approvedDate(String raw, AppLocalizations l10n) {
  if (raw.isEmpty) {
    return l10n.farmerProfileDash;
  }
  final DateTime? parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  if (parsed == null) {
    return raw;
  }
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
  return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
}
