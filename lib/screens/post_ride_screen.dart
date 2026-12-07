import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../utils/app_strings.dart';
import '../utils/pickers.dart';
import '../utils/spacing.dart';
import '../utils/validators.dart';
import '../widgets/primary_button.dart';
import '../widgets/ride_form_fields.dart';
import '../widgets/ride_options.dart';
import '../widgets/ride_summary.dart';
import '../widgets/section_card.dart';

/// SCREEN 3 — post a new ride (PRD §4.3).
///
/// StatefulWidget because the form owns all mutable state (controllers,
/// options, validation). `build()` only renders it; publishing hands a new
/// [Ride] back to HomeScreen with `Navigator.pop(context, ride)`.
class PostRideScreen extends StatefulWidget {
  const PostRideScreen({super.key});

  @override
  State<PostRideScreen> createState() => _PostRideScreenState();
}

class _PostRideScreenState extends State<PostRideScreen> {
  /// Single validation gate for the whole form.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _origin;
  late final TextEditingController _destination;
  late final TextEditingController _date;
  late final TextEditingController _time;
  late final TextEditingController _seats;
  late final TextEditingController _price;
  late final TextEditingController _car;
  late final TextEditingController _phone;
  late final TextEditingController _notes;

  /// Options offered by the form (checkbox + radio group).
  bool _womenOnly = false;
  bool _isRecurring = false;

  /// All controllers, so listeners and disposal stay in one loop.
  List<TextEditingController> get _controllers => <TextEditingController>[
        _origin, _destination, _date, _time, _seats, _price, _car, _phone,
        _notes,
      ];

  @override
  void initState() {
    super.initState();
    _origin = TextEditingController();
    _destination = TextEditingController();
    _date = TextEditingController();
    _time = TextEditingController();
    _seats = TextEditingController(text: '3');
    _price = TextEditingController(text: '5');
    _car = TextEditingController();
    _phone = TextEditingController(text: '+21620111222');
    _notes = TextEditingController();
    // Every keystroke rebuilds the live summary (text only -> cheap).
    for (final TextEditingController controller in _controllers) {
      controller.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _controllers) {
      controller.removeListener(_refresh);
      controller.dispose();
    }
    super.dispose();
  }

  /// Rebuilds so [RideSummary] follows the typing.
  void _refresh() => setState(() {});

  // =============================================================== pickers =

  Future<void> _pickDate() async {
    final String? picked = await pickDate(context, _date.text);
    if (!mounted || picked == null) return; // cancelled or screen popped
    setState(() => _date.text = picked);
  }

  Future<void> _pickTime() async {
    final String? picked = await pickTime(context, _time.text);
    if (!mounted || picked == null) return;
    setState(() => _time.text = picked);
  }

  // =============================================================== actions =

  /// Binds [Validators.notEmpty] to a fixed message.
  String? Function(String?) _required(String message) =>
      (String? value) => Validators.notEmpty(value, message);

  /// Validates, builds the new [Ride] and returns it to the board.
  ///
  /// The parsing lives here, never in `build()` (PRD): [Ride.fromForm] then
  /// the pop HomeScreen awaits.
  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final DateTime date = DateTime.parse(_date.text.trim());
    final DateTime clock = Validators.parseTime(_time.text.trim())!;
    final Ride ride = Ride.fromForm(
      origin: _origin.text.trim(),
      destination: _destination.text.trim(),
      departure:
          DateTime(date.year, date.month, date.day, clock.hour, clock.minute),
      seats: int.parse(_seats.text.trim()),
      price: double.parse(_price.text.trim()),
      car: _car.text.trim(),
      driverPhone: _phone.text.trim(),
      notes: _notes.text.trim(),
      womenOnly: _womenOnly,
      recurring: _isRecurring,
    );
    // THE RETURN FLOW: HomeScreen inserts this ride at index 0.
    Navigator.pop(context, ride);
  }

  /// Empties every field and resets the options to their defaults.
  void _clear() {
    _formKey.currentState?.reset();
    setState(() {
      for (final TextEditingController controller in _controllers) {
        controller.clear();
      }
      _seats.text = '3';
      _price.text = '5';
      _phone.text = '+21620111222';
      _womenOnly = false;
      _isRecurring = false;
    });
  }

  // ================================================================ build ===

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.postRide)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                RideSummary(
                  origin: _origin.text,
                  destination: _destination.text,
                  departure: '${_date.text} ${_time.text}'.trim(),
                  seats: _seats.text,
                  price: _price.text,
                  womenOnly: _womenOnly,
                ),
                _section(AppStrings.sectionRoute, <Widget>[_routeFields()]),
                _section(AppStrings.departureLabel, <Widget>[
                  TwoUpRow(
                    first: RidePickerField(
                      controller: _date,
                      label: AppStrings.labelDate,
                      hint: AppStrings.hintDeparture,
                      icon: Icons.calendar_today,
                      onPick: _pickDate,
                      validator: Validators.date,
                    ),
                    second: RideTextField(
                      controller: _seats,
                      label: AppStrings.labelSeats,
                      hint: AppStrings.hintSeats,
                      icon: Icons.event_seat,
                      keyboard: TextInputType.number,
                      validator: Validators.seats,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TwoUpRow(
                    first: RidePickerField(
                      controller: _time,
                      label: AppStrings.labelTime,
                      hint: 'HH:mm',
                      icon: Icons.schedule,
                      onPick: _pickTime,
                      // Needs the date text as well: see Validators.time.
                      validator: (String? v) => Validators.time(v, _date.text),
                    ),
                    second: RideTextField(
                      controller: _price,
                      label: AppStrings.labelPrice,
                      hint: AppStrings.hintPrice,
                      icon: Icons.payments_outlined,
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: Validators.price,
                    ),
                  ),
                ]),
                _section(AppStrings.sectionVehicle, <Widget>[
                  RideTextField(
                    controller: _car,
                    label: AppStrings.labelCar,
                    hint: AppStrings.hintCar,
                    icon: Icons.directions_car,
                    validator: _required(AppStrings.errCar),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  RideTextField(
                    controller: _phone,
                    label: AppStrings.labelPhone,
                    hint: AppStrings.hintPhone,
                    icon: Icons.phone,
                    keyboard: TextInputType.phone,
                    validator: Validators.phone,
                  ),
                ]),
                _section(AppStrings.labelNotes, <Widget>[
                  RideTextField(
                    controller: _notes,
                    label: AppStrings.labelNotes,
                    hint: AppStrings.hintNotes,
                    icon: Icons.notes,
                    lines: 3,
                  ),
                ]),
                _section(AppStrings.labelOptions, <Widget>[
                  RideOptions(
                    isRecurring: _isRecurring,
                    womenOnly: _womenOnly,
                    onRecurringChanged: (bool value) =>
                        setState(() => _isRecurring = value),
                    onWomenOnlyChanged: (bool value) =>
                        setState(() => _womenOnly = value),
                  ),
                ]),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: PrimaryButton(
                        label: AppStrings.publish,
                        icon: Icons.check_circle_outline,
                        onPressed: _submit, // validates, then pops the ride
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    OutlinedButton(
                      onPressed: _clear, // empties the whole form
                      child: const Text(AppStrings.reset),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Origin + destination, side by side on wide screens, stacked on phones.
  Widget _routeFields() {
    return TwoUpRow(
      first: RideTextField(
        controller: _origin,
        label: AppStrings.labelOrigin,
        hint: AppStrings.hintCity,
        icon: Icons.trip_origin,
        validator: _required(AppStrings.errOrigin),
      ),
      second: RideTextField(
        controller: _destination,
        label: AppStrings.labelDestination,
        hint: AppStrings.hintCity,
        icon: Icons.location_on,
        validator: _required(AppStrings.errDestination),
      ),
    );
  }

  /// One form section, preceded by the standard gap between groups.
  Widget _section(String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: SectionCard(title: title, children: children),
      );
}
