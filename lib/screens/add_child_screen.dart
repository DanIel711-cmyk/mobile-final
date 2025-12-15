import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/child_provider.dart';
import '../providers/auth_provider.dart';

class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key});

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _placeOfBirthController = TextEditingController();
  final _birthWeightController = TextEditingController();
  final _birthHeightController = TextEditingController();

  String _selectedGender = 'male';
  DateTime? _selectedDate;

  @override
  void dispose() {
    _nameController.dispose();
    _placeOfBirthController.dispose();
    _birthWeightController.dispose();
    _birthHeightController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveChild() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select birthdate')),
        );
        return;
      }

      final childProvider = context.read<ChildProvider>();
      final authProvider = context.read<AuthProvider>();
      
 
      final zone = authProvider.user?.zone;
      
      if (zone == null || zone.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Zone information is missing. Please contact your administrator.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }


      final Map<String, dynamic> data = {
        'name': _nameController.text.trim(),
        'gender': _selectedGender,
        'birthdate': _selectedDate!.toIso8601String().split('T')[0],
        'zone': zone,
      };

      if (_placeOfBirthController.text.trim().isNotEmpty) {
        data['place_of_birth'] = _placeOfBirthController.text.trim();
      }

      if (_birthWeightController.text.trim().isNotEmpty) {
        try {
          data['birth_weight'] = double.parse(_birthWeightController.text.trim());
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid birth weight value'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      if (_birthHeightController.text.trim().isNotEmpty) {
        try {
          data['birth_height'] = double.parse(_birthHeightController.text.trim());
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid birth height value'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      print('Sending child data: $data'); // Debug print

      final success = await childProvider.addChild(data);

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Child added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(childProvider.error ?? 'Failed to add child'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Child'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              Consumer<AuthProvider>(
                builder: (context, auth, _) {
                  return Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            'Zone: ${auth.user?.zone ?? "Not Set"}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                  hintText: 'Enter child\'s full name',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter child\'s name';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  prefixIcon: Icon(Icons.wc),
                ),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Birthdate',
                    prefixIcon: const Icon(Icons.calendar_today),
                    errorText: _selectedDate == null && _formKey.currentState?.validate() == false
                        ? 'Please select birthdate'
                        : null,
                  ),
                  child: Text(
                    _selectedDate != null
                        ? DateFormat('MMMM dd, yyyy').format(_selectedDate!)
                        : 'Select birthdate',
                    style: TextStyle(
                      color: _selectedDate != null ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _placeOfBirthController,
                decoration: const InputDecoration(
                  labelText: 'Place of Birth (Optional)',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  hintText: 'e.g., Manila Doctors Hospital',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _birthWeightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Birth Weight (kg) (Optional)',
                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                  hintText: 'e.g., 3.2',
                ),
                validator: (value) {
                  if (value != null && value.trim().isNotEmpty) {
                    final weight = double.tryParse(value.trim());
                    if (weight == null) {
                      return 'Please enter a valid number';
                    }
                    if (weight < 1 || weight > 10) {
                      return 'Weight must be between 1-10 kg';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _birthHeightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Birth Height (cm) (Optional)',
                  prefixIcon: Icon(Icons.height),
                  hintText: 'e.g., 50.5',
                ),
                validator: (value) {
                  if (value != null && value.trim().isNotEmpty) {
                    final height = double.tryParse(value.trim());
                    if (height == null) {
                      return 'Please enter a valid number';
                    }
                    if (height < 30 || height > 100) {
                      return 'Height must be between 30-100 cm';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              Consumer<ChildProvider>(
                builder: (context, provider, _) {
                  return ElevatedButton(
                    onPressed: provider.isLoading ? null : _saveChild,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: provider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            'Save Child',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}