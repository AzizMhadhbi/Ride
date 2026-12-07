import 'package:material_ui/material_ui.dart';

import '../models/ride.dart';
import '../utils/app_strings.dart';
import '../utils/pickers.dart';
import '../utils/validators.dart';
import '../widgets/primary_button.dart';
import '../widgets/ride_form_fields.dart';
import '../widgets/ride_options.dart';
import '../widgets/ride_summary.dart';

/// SCREEN 3 — post a new ride (PRD §4.3).
///
/// StatefulWidget because the form OWNS its state: nine text controllers, the
/// women-only checkbox, the ride-type radio group and the validation key. All
/// of it is created in `initState`, disposed in `dispose` and read by the
/// event handlers — `build()` only ever renders it.
///
/// The screen mutates nothing shared: it builds a brand-new [Ride] and hands
/// it to HomeScreen with `Navigator.pop(context, ride)`.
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
        _origin,
        _destination,
        _date,
        _time,
        _seats,
        _price,
        _car,
        _phone,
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
    // Every keystroke rebuilds the live summary (it is text only -> cheap).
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

  /// Calendar icon / field tap -> Material date picker -> controller text.
  Future<void> _pickDate() async {
    final String? picked = await pickDate(context, _date.text);
    // `mounted` guard: we just awaited, the screen may have been popped.
    if (!mounted || picked == null) return;
    setState(() => _date.text = picked);
  }

  /// Clock icon / field tap -> Material time picker -> controller text.
  Future<void> _pickTime() async {
    final String? picked = await pickTime(context, _time.text);
    if (!mounted || picked == null) return; // cancelled or screen popped
    setState(() => _time.text = picked);
  }

  // =============================================================== actions =

  /// Binds [Validators.notEmpty] to a fixed message (origin, destination,
  /// car model) so each field line stays short.
  String? Function(String?) _required(String message) =>
      (String? value) => Validators.notEmpty(value, message);

  /// Validates every field, builds the new [Ride] and returns it to the board.
  ///
  /// This is where the remaining business logic lives (PRD: nothing but
  /// rendering inside `build()`): parsing, then [Ride.fromForm] for the
  /// object itself, then the pop HomeScreen awaits.
  void _submit() {
    // validate() marks the failing fields and shows their messages itself.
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
    // THE RETURN FLOW: HomeScreen receives this ride and inserts it at index 0.
    Navigator.pop(context, ride);
  }

  /// Empties every field, clears all validation messages and resets the
  /// checkbox / radio group to their defaults.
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
          padding: const EdgeInsets.all(16),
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
                const SizedBox(height: 16),
                TwoUpRow(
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
                ),
                const SizedBox(height: 12),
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
                const SizedBox(height: 12),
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
                const SizedBox(height: 12),
                RideTextField(
                  controller: _car,
                  label: AppStrings.labelCar,
                  hint: AppStrings.hintCar,
                  icon: Icons.directions_car,
                  validator: _required(AppStrings.errCar),
                ),
                const SizedBox(height: 12),
                RideTextField(
                  controller: _phone,
                  label: AppStrings.labelPhone,
                  hint: AppStrings.hintPhone,
                  icon: Icons.phone,
                  keyboard: TextInputType.phone,
                  validator: Validators.phone,
                ),
                const SizedBox(height: 12),
                RideTextField(
                  controller: _notes,
                  label: AppStrings.labelNotes,
                  hint: AppStrings.hintNotes,
                  icon: Icons.notes,
                  lines: 3,
                  // No validator: notes are optional by design.
                ),
                const SizedBox(height: 16),
                RideOptions(
                  isRecurring: _isRecurring,
                  womenOnly: _womenOnly,
                  // Both callbacks just flip one flag and rebuild the screen.
                  onRecurringChanged: (bool value) =>
                      setState(() => _isRecurring = value),
                  onWomenOnlyChanged: (bool value) =>
                      setState(() => _womenOnly = value),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: PrimaryButton(
                        label: AppStrings.publish,
                        icon: Icons.check_circle_outline,
                        onPressed: _submit, // validates, then pops the ride
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: _clear, // empties the whole form
                      child: const Text(AppStrings.reset),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
