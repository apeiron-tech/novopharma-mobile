import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:novopharma/design/design.dart';

/// The optional details of the customer a basket is sold to
/// ("Coordonnées client"). Every field may be empty.
class ClientDetails {
  final String nom;
  final String prenom;
  final String phone;
  final DateTime? birthDate;

  const ClientDetails({
    this.nom = '',
    this.prenom = '',
    this.phone = '',
    this.birthDate,
  });

  bool get isEmpty =>
      nom.isEmpty && prenom.isEmpty && phone.isEmpty && birthDate == null;

  String get fullName => [prenom, nom].where((s) => s.isNotEmpty).join(' ');

  /// The date of birth as stored on the basket: `yyyy-MM-dd`.
  String? get birthDateIso =>
      birthDate == null ? null : DateFormat('yyyy-MM-dd').format(birthDate!);

  /// The date of birth as shown to the user: `dd/MM/yyyy`.
  String? get birthDateLabel =>
      birthDate == null ? null : DateFormat('dd/MM/yyyy').format(birthDate!);
}

/// Opens the "Coordonnées client" form. Returns the entered details, or null
/// when the sheet is dismissed without saving.
Future<ClientDetails?> showClientDetailsSheet(
  BuildContext context, {
  ClientDetails initial = const ClientDetails(),
}) {
  return showModalBottomSheet<ClientDetails>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (ctx) => Padding(
      // Keep the form above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: GlassSheet(child: _ClientDetailsForm(initial: initial)),
    ),
  );
}

class _ClientDetailsForm extends StatefulWidget {
  final ClientDetails initial;
  const _ClientDetailsForm({required this.initial});

  @override
  State<_ClientDetailsForm> createState() => _ClientDetailsFormState();
}

class _ClientDetailsFormState extends State<_ClientDetailsForm> {
  late final TextEditingController _nom;
  late final TextEditingController _prenom;
  late final TextEditingController _phone;
  late final TextEditingController _birth;
  DateTime? _birthDate;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.initial.nom);
    _prenom = TextEditingController(text: widget.initial.prenom);
    _phone = TextEditingController(text: widget.initial.phone);
    _birthDate = widget.initial.birthDate;
    _birth = TextEditingController(text: widget.initial.birthDateLabel ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    _phone.dispose();
    _birth.dispose();
    super.dispose();
  }

  ClientDetails get _value => ClientDetails(
        nom: _nom.text.trim(),
        prenom: _prenom.text.trim(),
        phone: _phone.text.trim(),
        birthDate: _birthDate,
      );

  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
      // A birth date is found fastest by year first, then month and day.
      initialDatePickerMode:
          _birthDate == null ? DatePickerMode.year : DatePickerMode.day,
      initialEntryMode: DatePickerEntryMode.calendar,
      helpText: "Date de naissance",
      cancelText: "Annuler",
      confirmText: "Valider",
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = picked;
      _birth.text = DateFormat('dd/MM/yyyy').format(picked);
    });
  }

  void _clearBirthDate() {
    setState(() {
      _birthDate = null;
      _birth.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const TintIcon(icon: Icons.person_rounded, tone: Tone.indigo),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Coordonnées client", style: AppText.display(size: 20)),
                    const SizedBox(height: 2),
                    Text(
                      "Facultatif — renseignez ce que vous souhaitez.",
                      style: AppText.body(
                        size: 13.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _nom,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.familyName],
            decoration: const InputDecoration(labelText: "Nom"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _prenom,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.givenName],
            decoration: const InputDecoration(labelText: "Prénom"),
          ),
          const SizedBox(height: 12),
          // Read-only: the date is chosen in the calendar, never typed.
          TextField(
            controller: _birth,
            readOnly: true,
            onTap: _pickBirthDate,
            decoration: InputDecoration(
              labelText: "Date de naissance",
              hintText: "JJ/MM/AAAA",
              prefixIcon: const Icon(Icons.cake_outlined),
              suffixIcon: _birthDate == null
                  ? const Icon(Icons.calendar_month_rounded)
                  : IconButton(
                      tooltip: "Effacer la date",
                      icon: const Icon(Icons.close_rounded),
                      onPressed: _clearBirthDate,
                    ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumber],
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
              LengthLimitingTextInputFormatter(20),
            ],
            decoration: const InputDecoration(
              labelText: "Numéro de téléphone",
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: "Enregistrer",
            icon: Icons.check_rounded,
            height: 52,
            onPressed: () => Navigator.pop(context, _value),
          ),
          const SizedBox(height: 8),
          SecondaryButton(
            label: "Annuler",
            height: 48,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
