import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/common.dart';

class HealthProfilePageWrapper extends StatelessWidget {
  const HealthProfilePageWrapper({super.key});
  @override
  Widget build(BuildContext context) => const HealthProfilePage();
}

class HealthProfilePage extends StatefulWidget {
  const HealthProfilePage({super.key});

  @override
  State<HealthProfilePage> createState() => _HealthProfilePageState();
}

class _HealthProfilePageState extends State<HealthProfilePage> {
  final TextEditingController _ageCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _heightCtrl = TextEditingController();

  final FocusNode _ageFocus = FocusNode();
  final FocusNode _weightFocus = FocusNode();
  final FocusNode _heightFocus = FocusNode();

  String _selectedGender = 'Male';
  bool _isLoading = false;

  // Bad Habits
  bool _smoking = false;
  bool _drinking = false;

  // Common Allergies
  final Map<String, bool> _allergies = {
    'Pollen': false,
    'Dust': false,
    'Pet Dander': false,
    'Food (Nuts)': false,
    'Dairy': false,
    'Shellfish': false,
    'Gluten': false,
    'Medication': false,
  };

  // Chronic Diseases
  final Map<String, bool> _chronicDiseases = {
    'Diabetes': false,
    'Hypertension': false,
    'Asthma': false,
    'Heart Disease': false,
    'Arthritis': false,
    'Thyroid Disorder': false,
    'COPD': false,
    'Cancer': false,
  };

  @override
  void initState() {
    super.initState();
    _loadHealthData();
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _ageFocus.dispose();
    _weightFocus.dispose();
    _heightFocus.dispose();
    super.dispose();
  }

  Future<void> _loadHealthData() async {
    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('saved_email');

    if (email != null) {
      // Load basic health data
      final age = prefs.getString('health_age_$email');
      final gender = prefs.getString('health_gender_$email');
      final weight = prefs.getString('health_weight_$email');
      final height = prefs.getString('health_height_$email');

      // Load bad habits
      final smoking = prefs.getBool('health_smoking_$email') ?? false;
      final drinking = prefs.getBool('health_drinking_$email') ?? false;

      // Load allergies
      final allergiesStr = prefs.getString('health_allergies_$email') ?? '';
      final allergiesList = allergiesStr
          .split(',')
          .where((e) => e.isNotEmpty)
          .toList();

      // Load chronic diseases
      final diseasesStr = prefs.getString('health_diseases_$email') ?? '';
      final diseasesList = diseasesStr
          .split(',')
          .where((e) => e.isNotEmpty)
          .toList();

      setState(() {
        if (age != null) _ageCtrl.text = age;
        if (gender != null) _selectedGender = gender;
        if (weight != null) _weightCtrl.text = weight;
        if (height != null) _heightCtrl.text = height;

        _smoking = smoking;
        _drinking = drinking;

        // Set allergies checkboxes
        for (var allergy in allergiesList) {
          if (_allergies.containsKey(allergy)) {
            _allergies[allergy] = true;
          }
        }

        // Set diseases checkboxes
        for (var disease in diseasesList) {
          if (_chronicDiseases.containsKey(disease)) {
            _chronicDiseases[disease] = true;
          }
        }

        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveHealthData() async {
    final age = _ageCtrl.text.trim();
    final weight = _weightCtrl.text.trim();
    final height = _heightCtrl.text.trim();

    // Validation
    if (age.isEmpty || weight.isEmpty || height.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    // Validate age is a number
    if (int.tryParse(age) == null ||
        int.parse(age) < 1 ||
        int.parse(age) > 150) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid age (1-150)')),
      );
      return;
    }

    // Validate weight is a number
    if (double.tryParse(weight) == null || double.parse(weight) < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid weight')),
      );
      return;
    }

    // Validate height is a number
    if (double.tryParse(height) == null || double.parse(height) < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid height')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('saved_email');

    if (email != null) {
      // Save basic health data
      await prefs.setString('health_age_$email', age);
      await prefs.setString('health_gender_$email', _selectedGender);
      await prefs.setString('health_weight_$email', weight);
      await prefs.setString('health_height_$email', height);

      // Save bad habits
      await prefs.setBool('health_smoking_$email', _smoking);
      await prefs.setBool('health_drinking_$email', _drinking);

      // Save allergies (comma-separated string)
      final selectedAllergies = _allergies.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .join(',');
      await prefs.setString('health_allergies_$email', selectedAllergies);

      // Save chronic diseases (comma-separated string)
      final selectedDiseases = _chronicDiseases.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .join(',');
      await prefs.setString('health_diseases_$email', selectedDiseases);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Health profile saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double maxWidth = MediaQuery.of(context).size.width > 700
        ? 700
        : MediaQuery.of(context).size.width * 0.92;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      const Text(
                        'Your Health Information',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'This information will be used to provide personalized health advice',
                        style: TextStyle(color: kHintColor, fontSize: 14),
                      ),
                      const SizedBox(height: 32),

                      // Age Field
                      const Text(
                        'Age',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedInput(
                        controller: _ageCtrl,
                        focusNode: _ageFocus,
                        hint: 'Enter your age',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 24),

                      // Gender Selection
                      const Text(
                        'Gender',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade800),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: DropdownButton<String>(
                          value: _selectedGender,
                          isExpanded: true,
                          underline: const SizedBox(),
                          dropdownColor: const Color(0xFF2A2A2A),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                          items: ['Male', 'Female', 'Other'].map((
                            String value,
                          ) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() => _selectedGender = newValue);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Weight Field
                      const Text(
                        'Weight (kg)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedInput(
                        controller: _weightCtrl,
                        focusNode: _weightFocus,
                        hint: 'Enter your weight in kg',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Height Field
                      const Text(
                        'Height (cm)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedInput(
                        controller: _heightCtrl,
                        focusNode: _heightFocus,
                        hint: 'Enter your height in cm',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Divider
                      const Divider(color: Colors.grey),
                      const SizedBox(height: 24),

                      // Bad Habits Section
                      const Text(
                        'Bad Habits',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CheckboxListTile(
                        title: const Text(
                          'Smoking',
                          style: TextStyle(color: Colors.white),
                        ),
                        value: _smoking,
                        onChanged: (bool? value) {
                          setState(() => _smoking = value ?? false);
                        },
                        activeColor: Colors.deepPurple,
                        checkColor: Colors.white,
                        tileColor: const Color(0xFF2A2A2A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        title: const Text(
                          'Drinking Alcohol',
                          style: TextStyle(color: Colors.white),
                        ),
                        value: _drinking,
                        onChanged: (bool? value) {
                          setState(() => _drinking = value ?? false);
                        },
                        activeColor: Colors.deepPurple,
                        checkColor: Colors.white,
                        tileColor: const Color(0xFF2A2A2A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Allergies Section
                      const Text(
                        'Allergies',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Select any allergies you have',
                        style: TextStyle(color: kHintColor, fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ..._allergies.keys.map((allergy) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: CheckboxListTile(
                            title: Text(
                              allergy,
                              style: const TextStyle(color: Colors.white),
                            ),
                            value: _allergies[allergy],
                            onChanged: (bool? value) {
                              setState(() {
                                _allergies[allergy] = value ?? false;
                              });
                            },
                            activeColor: Colors.deepPurple,
                            checkColor: Colors.white,
                            tileColor: const Color(0xFF2A2A2A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 32),

                      // Chronic Diseases Section
                      const Text(
                        'Pre-existing Chronic Diseases',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Select any chronic conditions you have',
                        style: TextStyle(color: kHintColor, fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ..._chronicDiseases.keys.map((disease) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: CheckboxListTile(
                            title: Text(
                              disease,
                              style: const TextStyle(color: Colors.white),
                            ),
                            value: _chronicDiseases[disease],
                            onChanged: (bool? value) {
                              setState(() {
                                _chronicDiseases[disease] = value ?? false;
                              });
                            },
                            activeColor: Colors.deepPurple,
                            checkColor: Colors.white,
                            tileColor: const Color(0xFF2A2A2A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 32),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _saveHealthData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Save Health Profile',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
