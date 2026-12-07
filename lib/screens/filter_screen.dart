import 'package:material_ui/material_ui.dart';

import '../models/ride_filter.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../utils/spacing.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';

/// SCREEN 4 — filters (PRD §4.4).
///
/// StatefulWidget because it edits a LOCAL copy of the incoming [RideFilter]:
/// two controllers, two sliders, one checkbox and one radio group. Nothing
/// reaches the board until the user taps "Apply filters", which returns the
/// finished object with `Navigator.pop(context, filter)` — exactly the
/// contract HomeScreen awaits.
class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key, required this.current});

  /// Filter currently applied on the board; seeds every control.
  final RideFilter current;

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late final TextEditingController _origin;
  late final TextEditingController _destination;

  /// Slider-backed values. The price slider uses `0` to mean "any price"
  /// because [RideFilter.maxPrice] stores `null` while a slider needs a
  /// number (converted back in [_buildFilter]).
  late double _maxPrice;
  late int _minSeats;
  late bool _womenOnly;
  late RideSortBy _sortBy;

  @override
  void initState() {
    super.initState();
    final RideFilter seed = widget.current;
    _origin = TextEditingController(text: seed.origin ?? '');
    _destination = TextEditingController(text: seed.destination ?? '');
    _maxPrice = seed.maxPrice ?? 0;
    _minSeats = seed.minSeats;
    _womenOnly = seed.womenOnlyOnly;
    _sortBy = seed.sortBy;
  }

  @override
  void dispose() {
    _origin.dispose();
    _destination.dispose();
    super.dispose();
  }

  // =============================================================== actions =

  /// Builds the filter currently described by the form.
  ///
  /// The object is constructed field by field instead of with `copyWith`:
  /// the model documents that `copyWith(null)` KEEPS the old value, so a
  /// screen that wants to CLEAR a field must build a fresh [RideFilter].
  RideFilter _buildFilter() {
    final String origin = _origin.text.trim();
    final String destination = _destination.text.trim();
    return RideFilter(
      origin: origin.isEmpty ? null : origin,
      destination: destination.isEmpty ? null : destination,
      maxPrice: _maxPrice <= 0 ? null : _maxPrice,
      minSeats: _minSeats.round(),
      womenOnlyOnly: _womenOnly,
      sortBy: _sortBy,
    );
  }

  /// Returns every control to its default (empty) position.
  void _reset() {
    setState(() {
      _origin.clear();
      _destination.clear();
      _maxPrice = 0;
      _minSeats = 1;
      _womenOnly = false;
      _sortBy = RideSortBy.earliest;
    });
  }

  /// THE RETURN FLOW: HomeScreen receives this filter and re-filters the list.
  void _apply() => Navigator.pop(context, _buildFilter());

  // ================================================================ build ===

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.filterRides)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SectionCard(
                title: AppStrings.sectionRoute,
                children: <Widget>[
                  TextField(
                    controller: _origin,
                    // No onChanged: read only when Apply is tapped.
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: AppStrings.hintCity,
                      prefixIcon: Icon(Icons.trip_origin),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _destination,
                    // No onChanged either: same "read on Apply" contract.
                    decoration: const InputDecoration(
                      hintText: AppStrings.hintCity,
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                title: AppStrings.labelMaxPrice,
                children: <Widget>[
                  _valueRow(
                    context,
                    _maxPrice <= 0
                        ? AppStrings.anyValue
                        : Formatters.price(_maxPrice),
                  ),
                  Slider(
                    value: _maxPrice,
                    min: 0,
                    max: 50,
                    divisions: 10, // 0, 5, 10 ... 50 TND
                    label: _maxPrice <= 0
                        ? AppStrings.anyValue
                        : Formatters.price(_maxPrice),
                    // onChanged = drag feedback: the label follows the thumb.
                    onChanged: (double value) =>
                        setState(() => _maxPrice = value),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                title: AppStrings.labelMinSeats,
                children: <Widget>[
                  _valueRow(context, Formatters.seats(_minSeats)),
                  Slider(
                    value: _minSeats.toDouble(),
                    min: 1,
                    max: 4,
                    divisions: 3, // 1, 2, 3, 4 seats
                    label: Formatters.seats(_minSeats),
                    // onChanged = drag feedback on the seats requirement.
                    onChanged: (double value) =>
                        setState(() => _minSeats = value.round()),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                title: AppStrings.sectionPreferences,
                children: <Widget>[
                  CheckboxListTile(
                    value: _womenOnly,
                    title: const Text(AppStrings.womenOnlyFilter),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    // Checkbox flips the women-only constraint immediately.
                    onChanged: (bool? value) =>
                        setState(() => _womenOnly = value ?? false),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                title: AppStrings.labelSortBy,
                children: <Widget>[
                  // RadioGroup (not the deprecated `groupValue:` parameter).
                  RadioGroup<RideSortBy>(
                    groupValue: _sortBy,
                    // onChanged fires when either sort option is chosen.
                    onChanged: (RideSortBy? value) => setState(
                      () => _sortBy = value ?? RideSortBy.earliest,
                    ),
                    child: Column(
                      children: <Widget>[
                        RadioListTile<RideSortBy>(
                          value: RideSortBy.earliest,
                          title: const Text(AppStrings.sortEarliest),
                          contentPadding: EdgeInsets.zero,
                        ),
                        RadioListTile<RideSortBy>(
                          value: RideSortBy.cheapest,
                          title: const Text(AppStrings.sortCheapest),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: PrimaryButton(
                      label: AppStrings.apply,
                      icon: Icons.check,
                      onPressed: _apply, // pops the new filter back home
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  OutlinedButton(
                    onPressed: _reset, // clears every control
                    child: const Text(AppStrings.reset),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The current value of the slider right above it.
  ///
  /// Right-aligned bold tabular digits so the number is readable text — never
  /// colour or thumb position alone.
  Widget _valueRow(BuildContext context, String value) {
    final TextTheme text = Theme.of(context).textTheme;

    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          fontFeatures: AppTheme.tabularFigures,
        ),
      ),
    );
  }
}
