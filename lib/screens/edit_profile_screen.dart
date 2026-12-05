import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/theme_toggle_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  DateTime? _birthday;

  @override
  void initState() {
    super.initState();

    final auth = context.read<AuthProvider>();

    _nameController = TextEditingController(text: auth.fullName);

    _birthday = DateTime.tryParse(auth.birthday ?? '');
  }

  Future<void> _selectBirthday() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Select your birthday',
    );

    if (!mounted || selected == null) return;

    setState(() {
      _birthday = selected;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth = context.read<AuthProvider>();

    final success = await auth.updateProfile(
      name: _nameController.text,
      birthday: _birthday == null
          ? null
          : DateFormat('yyyy-MM-dd').format(_birthday!),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );

      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        actions: const [ThemeToggleButton()],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),

          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Image.asset(
                  'assets/images/branding/app_icon.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 24),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      enabled: !auth.isLoading,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if ((value?.trim().length ?? 0) < 2) {
                          return 'Enter your name';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      child: Text(auth.email),
                    ),

                    const SizedBox(height: 20),

                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: auth.isLoading ? null : _selectBirthday,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Birthday',
                          prefixIcon: const Icon(Icons.cake_outlined),
                          suffixIcon: _birthday == null
                              ? const Icon(Icons.calendar_month_outlined)
                              : IconButton(
                                  tooltip: 'Remove birthday',
                                  onPressed: auth.isLoading
                                      ? null
                                      : () {
                                          setState(() {
                                            _birthday = null;
                                          });
                                        },
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                        child: Text(
                          _birthday == null
                              ? 'Select your birthday'
                              : DateFormat('dd MMMM yyyy').format(_birthday!),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Add your birthday to receive '
                      'special birthday perks.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              if (auth.error != null) ...[
                const SizedBox(height: 20),

                Text(
                  auth.error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],

              const SizedBox(height: 28),

              FilledButton.icon(
                onPressed: auth.isLoading ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(auth.isLoading ? 'Saving...' : 'Save changes'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.honey,
                  foregroundColor: AppColors.plum,
                  minimumSize: const Size(double.infinity, 54),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
