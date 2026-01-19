import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diary_story/features/auth/presentation/providers/auth_provider.dart';
import 'package:diary_story/features/diary/presentation/screens/home_screen.dart';

/// Lock screen with PIN and biometric authentication
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final TextEditingController _pinController = TextEditingController();
  bool _isSetupMode = false;
  String _setupStep = 'initial';
  String _firstPin = '';
  bool _isDecoyMode = false;

  @override
  void initState() {
    super.initState();
    _checkPinStatus();
    _tryBiometricAuth();
  }

  Future<void> _checkPinStatus() async {
    final hasPIN = await ref.read(pinSetupProvider.future);
    setState(() {
      _isSetupMode = !hasPIN;
    });
  }

  Future<void> _tryBiometricAuth() async {
    final authNotifier = ref.read(authProvider.notifier);
    final isAuthenticated = await authNotifier.authenticateWithBiometrics();
    if (isAuthenticated) {
      authNotifier.unlock();
      _navigateToHome();
    }
  }

  Future<void> _handlePinEntry(String pin) async {
    if (pin.length != 4) return;

    final authNotifier = ref.read(authProvider.notifier);

    if (_isSetupMode) {
      _handlePinSetup(pin, authNotifier);
    } else {
      _handlePinAuthentication(pin, authNotifier);
    }
  }

  void _handlePinSetup(String pin, AuthNotifier authNotifier) {
    if (_setupStep == 'initial') {
      setState(() {
        _firstPin = pin;
        _setupStep = 'confirm';
        _pinController.clear();
      });
      _showMessage('Confirm your PIN');
    } else if (_setupStep == 'confirm') {
      if (pin == _firstPin) {
        authNotifier.setupPin(pin).then((success) {
          if (success) {
            authNotifier.unlock();
            _navigateToHome();
          } else {
            _showMessage('Error setting PIN. Try again.');
            _resetSetup();
          }
        });
      } else {
        _showMessage('PINs do not match. Try again.');
        _resetSetup();
      }
    }
  }

  void _handlePinAuthentication(String pin, AuthNotifier authNotifier) async {
    final isValid = await authNotifier.authenticateWithPin(pin);

    if (isValid) {
      authNotifier.unlock();
      _navigateToHome();
    } else {
      final attempts = ref.read(wrongPinAttemptsProvider);
      final newAttempts = attempts + 1;

      ref.read(wrongPinAttemptsProvider.notifier).state = newAttempts;

      if (newAttempts >= 3) {
        // Activate decoy mode
        setState(() {
          _isDecoyMode = true;
        });
        _showMessage('Decoy mode activated. Limited access granted.');
      } else {
        _showMessage('Incorrect PIN. Attempts remaining: ${3 - newAttempts}');
      }

      _pinController.clear();
    }
  }

  void _resetSetup() {
    setState(() {
      _setupStep = 'initial';
      _firstPin = '';
      _pinController.clear();
    });
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacementNamed(
      '/',
      arguments: const HomeScreen(),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text('📔', style: TextStyle(fontSize: 40)),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                _isSetupMode
                    ? 'Set Your PIN'
                    : _isDecoyMode
                        ? 'Access Granted (Limited)'
                        : 'Unlock DiaryStory',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _isSetupMode
                    ? _setupStep == 'initial'
                        ? 'Create a 4-digit PIN'
                        : 'Confirm your PIN'
                    : 'Enter your 4-digit PIN',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              // PIN input display
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        index < _pinController.text.length ? '●' : '',
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              // Number pad
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  ...[1, 2, 3, 4, 5, 6, 7, 8, 9].map(
                    (number) => _buildNumberButton(number.toString()),
                  ),
                  _buildNumberButton(''),
                  _buildNumberButton('0'),
                  _buildNumberButton('⌫'),
                ],
              ),
              const SizedBox(height: 32),
              // Biometric button
              if (!_isSetupMode)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _tryBiometricAuth,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Use Biometrics'),
                  ),
                ),
              if (!_isSetupMode) const SizedBox(height: 16),
              // Hidden input field
              Offstage(
                child: TextField(
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  onChanged: (value) {
                    if (value.length == 4) {
                      _handlePinEntry(value);
                    }
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    if (number.isEmpty) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        if (number == '⌫') {
          if (_pinController.text.isNotEmpty) {
            _pinController.text = _pinController.text.substring(0, _pinController.text.length - 1);
          }
        } else if (_pinController.text.length < 4) {
          _pinController.text += number;
          if (_pinController.text.length == 4) {
            _handlePinEntry(_pinController.text);
          }
        }
        setState(() {});
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            number,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }
}
