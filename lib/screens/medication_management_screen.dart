import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medication_model.dart';

class MedicationManagementScreen extends StatefulWidget {
  final Medication? existingMedication;

  const MedicationManagementScreen({super.key, this.existingMedication});

  @override
  State<MedicationManagementScreen> createState() =>
      _MedicationManagementScreenState();
}

class _MedicationManagementScreenState
    extends State<MedicationManagementScreen> {
  int _currentStep = 0;
  final TextEditingController _nameController = TextEditingController();
  String _selectedUnit = 'pill(s)';
  String _frequency = 'Twice daily';
  TimeOfDay _firstIntakeTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _secondIntakeTime = const TimeOfDay(hour: 20, minute: 0);
  int _firstIntakeDose = 1;
  int _secondIntakeDose = 1;
  int _currentInventory = 30;
  int _reminderThreshold = 10;
  bool _enableReminders = true;

  final List<Step> _steps = [];

  @override
  void initState() {
    super.initState();
    if (widget.existingMedication != null) {
      _initializeWithExistingMedication();
    }
    _steps.addAll([
      _buildAddMedicationStep(),
      _buildFrequencyStep(),
      _buildScheduleStep(),
      _buildInventoryStep(),
    ]);
  }

  void _initializeWithExistingMedication() {
    final med = widget.existingMedication!;
    _nameController.text = med.name;
    _selectedUnit = med.unit;
    _frequency = med.frequency;
    _firstIntakeTime = med.intakeTimes[0];
    _firstIntakeDose = med.doses[0];
    if (med.intakeTimes.length > 1) {
      _secondIntakeTime = med.intakeTimes[1];
      _secondIntakeDose = med.doses[1];
    }
    _currentInventory = med.currentInventory;
    _enableReminders = med.remindersEnabled;
    _reminderThreshold = med.reminderThreshold ?? 10;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingMedication == null
            ? 'Ajouter un médicament'
            : 'Modifier le médicament'),
        backgroundColor: Colors.blue[800],
      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Colors.blue),
        ),
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: () {
            if (_currentStep < _steps.length - 1) {
              setState(() => _currentStep += 1);
            } else {
              _saveMedication();
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() => _currentStep -= 1);
            } else {
              Navigator.pop(context);
            }
          },
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    OutlinedButton(
                      onPressed: details.onStepCancel,
                      child: const Text('Retour'),
                    ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: details.onStepContinue,
                    child: Text(_currentStep == _steps.length - 1
                        ? 'Enregistrer'
                        : 'Continuer'),
                  ),
                ],
              ),
            );
          },
          steps: _steps,
        ),
      ),
    );
  }

  Step _buildAddMedicationStep() {
    return Step(
      title: const Text('Médicament'),
      content: Column(
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nom du médicament',
              border: OutlineInputBorder(),
              hintText: 'Par exemple: Paracétamol',
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _selectedUnit,
            items: [
              'pill(s)',
              'capsule(s)',
              'drop(s)',
              'milligram(s)',
              'milliliter(s)',
              'injection(s)',
              'application(s)'
            ].map((unit) {
              return DropdownMenuItem(
                value: unit,
                child: Text(unit),
              );
            }).toList(),
            onChanged: (value) => setState(() => _selectedUnit = value!),
            decoration: const InputDecoration(
              labelText: 'Unité',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Step _buildFrequencyStep() {
    return Step(
      title: const Text('Fréquence'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('À quelle fréquence prenez-vous ce médicament?'),
          const SizedBox(height: 20),
          RadioListTile(
            title: const Text('Une fois par jour'),
            value: 'Once daily',
            groupValue: _frequency,
            onChanged: (value) => setState(() => _frequency = value!),
          ),
          RadioListTile(
            title: const Text('Deux fois par jour'),
            value: 'Twice daily',
            groupValue: _frequency,
            onChanged: (value) => setState(() => _frequency = value!),
          ),
          RadioListTile(
            title: const Text('Au besoin (pas de rappel)'),
            value: 'On demand',
            groupValue: _frequency,
            onChanged: (value) => setState(() => _frequency = value!),
          ),
        ],
      ),
    );
  }

  Step _buildScheduleStep() {
    return Step(
      title: const Text('Horaire'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quand souhaitez-vous être rappelé?'),
          const SizedBox(height: 20),
          ListTile(
            title: const Text('Première prise'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  child: Text(DateFormat.Hm().format(
                    DateTime(2023, 1, 1, _firstIntakeTime.hour,
                        _firstIntakeTime.minute),
                  )),
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _firstIntakeTime,
                    );
                    if (time != null) setState(() => _firstIntakeTime = time);
                  },
                ),
                const SizedBox(width: 10),
                DropdownButton<int>(
                  value: _firstIntakeDose,
                  items: List.generate(10, (i) => i + 1)
                      .map((dose) => DropdownMenuItem(
                            value: dose,
                            child: Text('$dose $_selectedUnit'),
                          ))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _firstIntakeDose = value!),
                ),
              ],
            ),
          ),
          if (_frequency == 'Twice daily')
            ListTile(
              title: const Text('Deuxième prise'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    child: Text(DateFormat.Hm().format(
                      DateTime(2023, 1, 1, _secondIntakeTime.hour,
                          _secondIntakeTime.minute),
                    )),
                    onPressed: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _secondIntakeTime,
                      );
                      if (time != null)
                        setState(() => _secondIntakeTime = time);
                    },
                  ),
                  const SizedBox(width: 10),
                  DropdownButton<int>(
                    value: _secondIntakeDose,
                    items: List.generate(10, (i) => i + 1)
                        .map((dose) => DropdownMenuItem(
                              value: dose,
                              child: Text('$dose $_selectedUnit'),
                            ))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _secondIntakeDose = value!),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Step _buildInventoryStep() {
    return Step(
      title: const Text('Inventaire'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            title: const Text('Activer les rappels de réapprovisionnement'),
            value: _enableReminders,
            onChanged: (value) => setState(() => _enableReminders = value),
          ),
          const SizedBox(height: 20),
          const Text('Stock actuel'),
          Text(
            '$_currentInventory $_selectedUnit',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          if (_enableReminders) ...[
            const Text('Me rappeler quand il reste:'),
            Slider(
              value: _reminderThreshold.toDouble(),
              min: 1,
              max: _currentInventory.toDouble(),
              divisions: _currentInventory - 1,
              label: '$_reminderThreshold $_selectedUnit',
              onChanged: (value) =>
                  setState(() => _reminderThreshold = value.round()),
            ),
          ],
        ],
      ),
    );
  }

  void _saveMedication() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Veuillez entrer un nom pour le médicament')),
      );
      return;
    }

    final newMed = Medication(
      id: widget.existingMedication?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      unit: _selectedUnit,
      frequency: _frequency,
      intakeTimes: _frequency == 'Twice daily'
          ? [_firstIntakeTime, _secondIntakeTime]
          : [_firstIntakeTime],
      doses: _frequency == 'Twice daily'
          ? [_firstIntakeDose, _secondIntakeDose]
          : [_firstIntakeDose],
      currentInventory: _currentInventory,
      reminderThreshold: _enableReminders ? _reminderThreshold : null,
      remindersEnabled: _enableReminders,
    );

    Navigator.pop(context, newMed);
  }
}
