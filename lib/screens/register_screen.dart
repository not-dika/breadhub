import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _bakeryNameController = TextEditingController();
  final _bakeryAddressController = TextEditingController();

  String _selectedRole = 'customer';
  bool _obscurePassword = true;
  bool _isRegistering = false;
  bool _isFetchingGps = false;
  double _bakeryLat = -7.7956;
  double _bakeryLng = 110.3695;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _bakeryNameController.dispose();
    _bakeryAddressController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isRegistering = true;
      _errorMessage = null;
    });

    final state = context.read<AppState>();
    final success = await state.register(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
      role: _selectedRole,
      phone: _phoneController.text.trim(),
      bakeryName: _bakeryNameController.text.trim(),
      bakeryAddress: _bakeryAddressController.text.trim(),
      bakeryLat: _bakeryLat,
      bakeryLng: _bakeryLng,
    );

    setState(() {
      _isRegistering = false;
    });

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Account created as ${_selectedRole == 'owner' ? 'Bakery Owner' : 'Customer'}! Welcome.',
          ),
          backgroundColor: Colors.green.shade700,
        ),
      );

      if (_selectedRole == 'owner') {
        Navigator.pushReplacementNamed(context, '/owner/dashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/customer/explore');
      }
    } else if (mounted) {
      setState(() {
        _errorMessage = 'Registration failed. Email may already be in use.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Join BreadHub'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Create Account',
                      style: textTheme.headlineMedium?.copyWith(
                        color: BreadHubTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Start your bakery artisan journey now.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: BreadHubTheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Role Selector Tabs
                    Text(
                      'Account Type:',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedRole = 'customer';
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: _selectedRole == 'customer'
                                    ? BreadHubTheme.primaryColor
                                    : BreadHubTheme.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedRole == 'customer'
                                      ? BreadHubTheme.primaryColor
                                      : BreadHubTheme.outlineVariant,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person,
                                    size: 18,
                                    color: _selectedRole == 'customer'
                                        ? Colors.white
                                        : BreadHubTheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Customer',
                                    style: TextStyle(
                                      color: _selectedRole == 'customer'
                                          ? Colors.white
                                          : BreadHubTheme.onSurfaceVariant,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedRole = 'owner';
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: _selectedRole == 'owner'
                                    ? BreadHubTheme.secondaryColor
                                    : BreadHubTheme.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedRole == 'owner'
                                      ? BreadHubTheme.secondaryColor
                                      : BreadHubTheme.outlineVariant,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.storefront,
                                    size: 18,
                                    color: _selectedRole == 'owner'
                                        ? Colors.white
                                        : BreadHubTheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Bakery Owner',
                                    style: TextStyle(
                                      color: _selectedRole == 'owner'
                                          ? Colors.white
                                          : BreadHubTheme.onSurfaceVariant,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: BreadHubTheme.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: BreadHubTheme.errorColor.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: BreadHubTheme.onErrorContainer,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Full Name
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Email Address
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        ).hasMatch(value.trim())) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Phone Number
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        hintText: 'e.g. +62 812 3456 7890',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Password
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Additional Fields for Bakery Owners
                    if (_selectedRole == 'owner') ...[
                      const Divider(height: 32),
                      Text(
                        'Bakery Profile Info:',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: BreadHubTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _bakeryNameController,
                        decoration: const InputDecoration(
                          labelText: 'Bakery Name',
                          prefixIcon: Icon(Icons.storefront_outlined),
                          hintText: 'e.g. Malioboro Hearth Bakery',
                        ),
                        validator: (value) {
                          if (_selectedRole == 'owner' &&
                              (value == null || value.trim().isEmpty)) {
                            return 'Please enter your bakery name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _bakeryAddressController,
                        decoration: InputDecoration(
                          labelText: 'Bakery Address',
                          prefixIcon: const Icon(Icons.place_outlined),
                          hintText: 'e.g. Jl. Malioboro No. 45, Yogyakarta',
                          suffixIcon: TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            icon: _isFetchingGps
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: BreadHubTheme.primaryColor,
                                    ),
                                  )
                                : const Icon(
                                    Icons.my_location,
                                    size: 18,
                                    color: BreadHubTheme.primaryColor,
                                  ),
                            label: Text(
                              _isFetchingGps ? 'Detecting...' : 'Auto-Fill GPS',
                              style: const TextStyle(
                                color: BreadHubTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                            onPressed: _isFetchingGps
                                ? null
                                : () async {
                                    setState(() {
                                      _isFetchingGps = true;
                                    });
                                    final messenger = ScaffoldMessenger.of(
                                      context,
                                    );
                                    final state = context.read<AppState>();
                                    await state.fetchUserLocation();
                                    final street = state.userAddress;
                                    setState(() {
                                      _bakeryLat = state.userLat;
                                      _bakeryLng = state.userLng;
                                      _bakeryAddressController.text = street;
                                      _isFetchingGps = false;
                                    });
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Auto-detected bakery location: $street (${_bakeryLat.toStringAsFixed(4)}, ${_bakeryLng.toStringAsFixed(4)})',
                                        ),
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                  },
                          ),
                        ),
                        validator: (value) {
                          if (_selectedRole == 'owner' &&
                              (value == null || value.trim().isEmpty)) {
                            return 'Please enter your bakery street address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    const SizedBox(height: 16),
                    // Submit Button
                    _isRegistering
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: BreadHubTheme.primaryColor,
                            ),
                          )
                        : ElevatedButton(
                            onPressed: _handleRegister,
                            child: Text(
                              _selectedRole == 'owner'
                                  ? 'Register Bakery'
                                  : 'Create Account',
                            ),
                          ),
                    const SizedBox(height: 24),

                    // Already have an account
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already have an account?"),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Sign In'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
