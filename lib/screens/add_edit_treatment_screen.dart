import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medicavie_patient_app/screens/models/medication.dart';
import 'package:medicavie_patient_app/services/medication_service.dart';
// import 'package:intl/intl.dart'; // For date formatting if needed

class AddEditTreatmentScreen extends StatefulWidget {
  final Medication? medication; // Pass medication for editing

  const AddEditTreatmentScreen({super.key, this.medication});

  @override
  State<AddEditTreatmentScreen> createState() => _AddEditTreatmentScreenState();
}

class _AddEditTreatmentScreenState extends State<AddEditTreatmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final MedicationService _medicationService = MedicationService();

  // Form fields
  late TextEditingController _nameController;
  String? _selectedUnit;
  String?
      _selectedFrequency; // 'once_daily', 'twice_daily', 'on_demand', 'custom_times'
  List<Intake> _intakes = [];
  bool _enableRefillReminders = false;
  late TextEditingController _inventoryController;
  late TextEditingController _thresholdController;
  DateTime? _startDate;
  DateTime? _endDate;

  int _currentStep = 0;
  final PageController _pageController = PageController();

  final List<String> _units = [
    "pill(s)",
    "capsule(s)",
    "mL",
    "mg",
    "g",
    "IU",
    "ampoule(s)",
    "application(s)",
    "drop(s)",
    "injection(s)",
    "packet(s)",
    "mm"
  ];
  final List<Map<String, String>> _frequencies = [
    {'value': 'once_daily', 'label': 'Une fois par jour'},
    {'value': 'twice_daily', 'label': 'Deux fois par jour'},
    // {'value': 'thrice_daily', 'label': 'Trois fois par jour'},
    {'value': 'custom_times', 'label': 'Horaires personnalisés'},
    {'value': 'on_demand', 'label': 'À la demande (pas de rappel)'},
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _inventoryController = TextEditingController();
    _thresholdController = TextEditingController();

    if (widget.medication != null) {
      final med = widget.medication!;
      _nameController.text = med.medicationName;
      _selectedUnit = med.unit;
      _selectedFrequency = med.frequencyType;
      _intakes =
          List.from(med.intakeInstructions); // Deep copy for modification
      _enableRefillReminders = med.isReminderEnabled;
      _inventoryController.text = med.currentInventory?.toString() ?? "";
      _thresholdController.text = med.refillThreshold?.toString() ?? "";
      _startDate = med.startDate;
      _endDate = med.endDate;

      // Adjust frequency based on intakes for custom_times
      if (_selectedFrequency == 'daily' && _intakes.length == 1)
        _selectedFrequency = 'once_daily';
      if (_selectedFrequency == 'daily' && _intakes.length == 2)
        _selectedFrequency = 'twice_daily';
      if (_selectedFrequency == 'daily' && _intakes.length > 2)
        _selectedFrequency = 'custom_times';
    } else {
      _selectedUnit = _units.first; // Default unit
      _selectedFrequency = _frequencies.first['value']; // Default frequency
      _updateIntakesBasedOnFrequency();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _inventoryController.dispose();
    _thresholdController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _updateIntakesBasedOnFrequency() {
    setState(() {
      _intakes.clear();
      if (_selectedFrequency == 'once_daily') {
        _intakes
            .add(Intake(time: const TimeOfDay(hour: 8, minute: 0), dose: 1.0));
      } else if (_selectedFrequency == 'twice_daily') {
        _intakes
            .add(Intake(time: const TimeOfDay(hour: 8, minute: 0), dose: 1.0));
        _intakes
            .add(Intake(time: const TimeOfDay(hour: 20, minute: 0), dose: 1.0));
      } else if (_selectedFrequency == 'custom_times') {
        // Add one default for custom, user can add more
        _intakes
            .add(Intake(time: const TimeOfDay(hour: 9, minute: 0), dose: 1.0));
      }
      // 'on_demand' has no predefined intakes
    });
  }

  void _addIntakeSlot() {
    if (_selectedFrequency == 'custom_times') {
      setState(() {
        _intakes
            .add(Intake(time: const TimeOfDay(hour: 12, minute: 0), dose: 1.0));
      });
    }
  }

  void _removeIntakeSlot(int index) {
    if (_intakes.length > 1 ||
        (_selectedFrequency != 'once_daily' &&
            _selectedFrequency != 'twice_daily')) {
      // Prevent removing all slots for fixed frequencies
      setState(() {
        _intakes.removeAt(index);
      });
    }
  }

  Future<void> _selectTime(BuildContext context, int index) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _intakes[index].time,
    );
    if (picked != null && picked != _intakes[index].time) {
      setState(() {
        _intakes[index].time = picked;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: (isStartDate ? _startDate : _endDate) ?? DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2101));
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _nextStep() {
    // Basic validation for current step before proceeding
    if (_currentStep == 0) {
      // Name and Unit
      if (_nameController.text.isEmpty || _selectedUnit == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Veuillez remplir le nom et sélectionner une unité.')));
        return;
      }
    } else if (_currentStep == 1) {
      // Frequency and Schedule
      if (_selectedFrequency == null ||
          (_selectedFrequency != 'on_demand' && _intakes.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Veuillez configurer la fréquence et les prises.')));
        return;
      }
      bool doseValid = _intakes.every((intake) => intake.dose > 0);
      if (!doseValid && _selectedFrequency != 'on_demand') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Toutes les doses doivent être supérieures à zéro.')));
        return;
      }
    }

    if (_currentStep < 2) {
      // 3 steps total (0, 1, 2)
      setState(() {
        _currentStep++;
      });
      _pageController.animateToPage(_currentStep,
          duration: const Duration(milliseconds: 300), curve: Curves.ease);
    } else {
      _saveTreatment();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.animateToPage(_currentStep,
          duration: const Duration(milliseconds: 300), curve: Curves.ease);
    }
  }

  void _saveTreatment() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Veuillez corriger les erreurs du formulaire.')),
      );
      // Try to navigate to the step with error if possible, or just show general message.
      return;
    }
    if (_selectedFrequency != 'on_demand' &&
        _intakes.any((intake) => intake.dose <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('La dose pour chaque prise doit être supérieure à 0.')));
      return;
    }

    // Determine times_per_day based on selectedFrequency or intake length
    int? timesPerDayValue;
    String finalFrequencyType = _selectedFrequency!;

    if (_selectedFrequency == 'once_daily') {
      timesPerDayValue = 1;
      finalFrequencyType = 'daily'; // map to backend type
    } else if (_selectedFrequency == 'twice_daily') {
      timesPerDayValue = 2;
      finalFrequencyType = 'daily'; // map to backend type
    } else if (_selectedFrequency == 'custom_times') {
      timesPerDayValue = _intakes.length;
      // finalFrequencyType stays 'custom_times' or maps to 'daily' if backend expects that
    } else if (_selectedFrequency == 'on_demand') {
      // timesPerDayValue remains null
    }

    final medication = Medication(
      id: widget.medication?.id,
      medicationName: _nameController.text,
      unit: _selectedUnit!,
      frequencyType: finalFrequencyType,
      timesPerDay: timesPerDayValue,
      intakeInstructions: _selectedFrequency == 'on_demand' ? [] : _intakes,
      isReminderEnabled: _enableRefillReminders,
      currentInventory: _inventoryController.text.isNotEmpty
          ? int.tryParse(_inventoryController.text)
          : null,
      refillThreshold: _thresholdController.text.isNotEmpty
          ? int.tryParse(_thresholdController.text)
          : null,
      startDate: _startDate,
      endDate: _endDate,
    );

    try {
      bool success;
      if (widget.medication == null) {
        success = await _medicationService.addMedication(medication);
      } else {
        success = await _medicationService.updateMedication(medication);
      }

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Traitement ${widget.medication == null ? "ajouté" : "mis à jour"} avec succès')),
        );
        Navigator.pop(
            context, true); // true to indicate success and trigger reload
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Échec de l\'enregistrement du traitement')),
        );
      }
    } catch (e) {
      print("Save error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Erreur: ${e.toString().substring(0, (e.toString().length > 100) ? 100 : e.toString().length)}...')),
      );
    }
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return "Quel médicament voulez-vous ajouter?";
      case 1:
        return "À quelle fréquence prenez-vous ce médicament?";
      case 2:
        return "Voulez-vous des rappels de recharge?";
      default:
        return "";
    }
  }

  Widget _buildTopImage() {
    String imagePath;
    switch (_currentStep) {
      case 0:
        imagePath = "assets/images/med_add_step1.png";
        break; // Placeholder
      case 1:
        imagePath = "assets/images/med_add_step2.png";
        break; // Placeholder
      case 2:
        imagePath = "assets/images/med_add_step3.png";
        break; // Placeholder
      default:
        imagePath = "assets/images/med_add_default.png";
        break; // Placeholder
    }
    // You'll need to add these images to your assets folder and pubspec.yaml
    // For now, using icons as placeholders
    IconData iconData;
    switch (_currentStep) {
      case 0:
        iconData = Icons.medication_liquid;
        break;
      case 1:
        iconData = Icons.access_time_filled;
        break;
      case 2:
        iconData = Icons.inventory_2_outlined;
        break;
      default:
        iconData = Icons.healing;
        break;
    }
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Icon(iconData,
          size: 80,
          color: Theme.of(context)
              .primaryColor), // Replace with Image.asset(imagePath)
    );
  }

  Widget _step0Content() {
    // Medication Name and Unit
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Nom du médicament'),
            validator: (value) =>
                value!.isEmpty ? 'Veuillez entrer un nom' : null,
          ),
          const SizedBox(height: 20),
          const Text("Unité", style: TextStyle(fontSize: 16)),
          DropdownButtonFormField<String>(
            value: _selectedUnit,
            items: _units.map((String unit) {
              return DropdownMenuItem<String>(value: unit, child: Text(unit));
            }).toList(),
            onChanged: (value) => setState(() => _selectedUnit = value),
            decoration: const InputDecoration(border: OutlineInputBorder()),
            validator: (value) =>
                value == null ? 'Veuillez sélectionner une unité' : null,
          ),
        ],
      ),
    );
  }

  Widget _step1Content() {
    // Frequency and Schedule
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Fréquence", style: TextStyle(fontSize: 16)),
          DropdownButtonFormField<String>(
            value: _selectedFrequency,
            items: _frequencies.map((Map<String, String> freq) {
              return DropdownMenuItem<String>(
                  value: freq['value'], child: Text(freq['label']!));
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedFrequency = value;
                _updateIntakesBasedOnFrequency();
              });
            },
            decoration: const InputDecoration(border: OutlineInputBorder()),
            validator: (value) =>
                value == null ? 'Veuillez sélectionner une fréquence' : null,
          ),
          const SizedBox(height: 20),
          if (_selectedFrequency != 'on_demand' && _intakes.isNotEmpty)
            const Text("Horaires des prises",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          if (_selectedFrequency != 'on_demand')
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _intakes.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: InkWell(
                            onTap: () => _selectTime(context, index),
                            child: InputDecorator(
                              decoration:
                                  const InputDecoration(labelText: "Heure"),
                              child: Text(_intakes[index].time.format(context)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            initialValue: _intakes[index].dose.toStringAsFixed(
                                0), // Assuming whole numbers for dose
                            decoration:
                                const InputDecoration(labelText: 'Dose'),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d*'))
                            ],
                            onChanged: (value) {
                              _intakes[index].dose =
                                  double.tryParse(value) ?? 1.0;
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty)
                                return 'Dose?';
                              if (double.tryParse(value) == null ||
                                  double.parse(value) <= 0) return 'Invalide';
                              return null;
                            },
                          ),
                        ),
                        if (_selectedFrequency == 'custom_times' &&
                            _intakes.length > 0)
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: Colors.red),
                            onPressed: () => _removeIntakeSlot(index),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          if (_selectedFrequency == 'custom_times')
            TextButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Ajouter une prise"),
              onPressed: _addIntakeSlot,
            ),
        ],
      ),
    );
  }

  Widget _step2Content() {
    // Inventory and Refill Reminders
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            title: const Text("Activer les rappels de recharge"),
            value: _enableRefillReminders,
            onChanged: (bool value) =>
                setState(() => _enableRefillReminders = value),
          ),
          if (_enableRefillReminders) ...[
            const SizedBox(height: 20),
            TextFormField(
                controller: _inventoryController,
                decoration: InputDecoration(
                    labelText:
                        'Inventaire actuel (${_selectedUnit ?? 'unités'})'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (_enableRefillReminders &&
                      (value == null || value.isEmpty)) {
                    return 'Requis si rappels activés';
                  }
                  if (value != null &&
                      value.isNotEmpty &&
                      int.tryParse(value) == null) {
                    return 'Nombre invalide';
                  }
                  return null;
                }),
            const SizedBox(height: 20),
            TextFormField(
                controller: _thresholdController,
                decoration: InputDecoration(
                    labelText:
                        'Seuil de rappel (${_selectedUnit ?? 'unités'})'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (_enableRefillReminders &&
                      (value == null || value.isEmpty)) {
                    return 'Requis si rappels activés';
                  }
                  if (value != null &&
                      value.isNotEmpty &&
                      int.tryParse(value) == null) {
                    return 'Nombre invalide';
                  }
                  if (_inventoryController.text.isNotEmpty &&
                      value != null &&
                      value.isNotEmpty &&
                      (int.tryParse(_inventoryController.text) ?? 0) <=
                          (int.tryParse(value) ?? 0)) {
                    return 'Le seuil doit être inférieur à l\'inventaire';
                  }
                  return null;
                }),
          ],
          const SizedBox(height: 20),
          ListTile(
            title: Text(
                "Date de début (optionnel): ${_startDate == null ? 'Non définie' : '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'}"),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _selectDate(context, true),
          ),
          ListTile(
            title: Text(
                "Date de fin (optionnel): ${_endDate == null ? 'Non définie' : '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'}"),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _selectDate(context, false),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.medication == null
            ? 'Ajouter Traitement'
            : 'Modifier Traitement'),
        leading: IconButton(
          icon: Icon(_currentStep == 0 ? Icons.close : Icons.arrow_back),
          onPressed:
              _currentStep == 0 ? () => Navigator.pop(context) : _previousStep,
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildTopImage(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(_getStepTitle(),
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: LinearProgressIndicator(
                value: (_currentStep + 1) / 3, // 3 steps total
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(), // Disable swipe
                onPageChanged: (index) {
                  setState(() {
                    _currentStep = index;
                  });
                },
                children: [
                  SingleChildScrollView(child: _step0Content()),
                  SingleChildScrollView(child: _step1Content()),
                  SingleChildScrollView(child: _step2Content()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50)),
                onPressed: _nextStep,
                child: Text(_currentStep == 2 ? 'Enregistrer' : 'Suivant'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
