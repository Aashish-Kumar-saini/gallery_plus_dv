import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/vault_bloc.dart';
import '../bloc/vault_event.dart';
import '../bloc/vault_state.dart';
import '../widgets/pin_keypad.dart';

/// Lock screen supporting PIN setup, PIN verification, and Android biometric
/// unlock (Fingerprint/Face). Can be used both for Hidden Vault and App Lock.
class VaultLockPage extends StatefulWidget {
  const VaultLockPage({
    super.key,
    this.title = 'Hidden Vault',
    this.onUnlocked,
    this.allowBack = true,
  });

  final String title;
  final VoidCallback? onUnlocked;
  final bool allowBack;

  @override
  State<VaultLockPage> createState() => _VaultLockPageState();
}

class _VaultLockPageState extends State<VaultLockPage> {
  static const int _pinLength = 4;
  String _enteredPin = '';
  String? _firstSetupPin;

  @override
  void initState() {
    super.initState();
    context.read<VaultBloc>().add(const CheckVaultStatusRequested());
  }

  void _onDigitPressed(String digit, VaultState state) {
    if (_enteredPin.length >= _pinLength) return;
    setState(() => _enteredPin += digit);

    if (_enteredPin.length == _pinLength) {
      final pin = _enteredPin;
      if (state.status == VaultStatus.needsSetup) {
        if (_firstSetupPin == null) {
          setState(() {
            _firstSetupPin = pin;
            _enteredPin = '';
          });
        } else if (_firstSetupPin == pin) {
          setState(() {
            _enteredPin = '';
            _firstSetupPin = null;
          });
          context.read<VaultBloc>().add(SetupVaultPinRequested(pin));
        } else {
          setState(() {
            _enteredPin = '';
            _firstSetupPin = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PINs did not match. Try again.')),
          );
        }
      } else {
        setState(() => _enteredPin = '');
        context.read<VaultBloc>().add(UnlockWithPinRequested(pin));
      }
    }
  }

  void _onBackspace() {
    if (_enteredPin.isEmpty) return;
    setState(() {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VaultBloc, VaultState>(
      listener: (context, state) {
        if (state.status == VaultStatus.unlocked) {
          widget.onUnlocked?.call();
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        final isSetup = state.status == VaultStatus.needsSetup;
        final subtitle = isSetup
            ? (_firstSetupPin == null
                ? 'Create a 4-digit PIN to protect your Vault'
                : 'Re-enter your 4-digit PIN to confirm')
            : 'Enter your 4-digit PIN or use biometrics';

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: widget.allowBack,
            title: Text(widget.title),
          ),
          body: state.status == VaultStatus.loading
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 56,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isSetup ? 'Set Up Vault PIN' : 'Vault Locked',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 32),
                        PinKeypad(
                          pinLength: _enteredPin.length,
                          maxLength: _pinLength,
                          onDigitPressed: (d) => _onDigitPressed(d, state),
                          onBackspace: _onBackspace,
                          showBiometricButton:
                              !isSetup && state.biometricsAvailable,
                          onBiometricPressed: () {
                            context
                                .read<VaultBloc>()
                                .add(const UnlockWithBiometricsRequested());
                          },
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
