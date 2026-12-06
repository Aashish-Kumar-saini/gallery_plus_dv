import 'package:flutter/material.dart';

class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.pinLength,
    required this.maxLength,
    required this.onDigitPressed,
    required this.onBackspace,
    this.onBiometricPressed,
    this.showBiometricButton = false,
  });

  final int pinLength;
  final int maxLength;
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspace;
  final VoidCallback? onBiometricPressed;
  final bool showBiometricButton;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 360 || size.height < 640;
    final buttonSize = isCompact ? 54.0 : 64.0;
    final horizontalGap = isCompact ? 7.0 : 10.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(maxLength, (index) {
            final filled = index < pinLength;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? colorScheme.primary : Colors.transparent,
                border: Border.all(
                  color: filled ? colorScheme.primary : colorScheme.outline,
                  width: 2,
                ),
              ),
            );
          }),
        ),
        SizedBox(height: isCompact ? 20 : 32),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: EdgeInsets.only(bottom: isCompact ? 8 : 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row
                  .map(
                    (digit) => _KeypadButton(
                      label: digit,
                      size: buttonSize,
                      horizontalGap: horizontalGap,
                      onTap: () => onDigitPressed(digit),
                    ),
                  )
                  .toList(),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showBiometricButton)
              _KeypadIconButton(
                icon: Icons.fingerprint,
                size: buttonSize,
                horizontalGap: horizontalGap,
                onTap: onBiometricPressed,
                tooltip: 'Unlock with Biometrics',
              )
            else
              SizedBox(
                width: buttonSize + horizontalGap * 2,
                height: buttonSize,
              ),
            _KeypadButton(
              label: '0',
              size: buttonSize,
              horizontalGap: horizontalGap,
              onTap: () => onDigitPressed('0'),
            ),
            _KeypadIconButton(
              icon: Icons.backspace_outlined,
              size: buttonSize,
              horizontalGap: horizontalGap,
              onTap: onBackspace,
              tooltip: 'Backspace',
            ),
          ],
        ),
      ],
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.label,
    required this.size,
    required this.horizontalGap,
    required this.onTap,
  });

  final String label;
  final double size;
  final double horizontalGap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalGap),
      child: Material(
        color: colorScheme.surfaceContainerHigh,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeypadIconButton extends StatelessWidget {
  const _KeypadIconButton({
    required this.icon,
    required this.size,
    required this.horizontalGap,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final double size;
  final double horizontalGap;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalGap),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        iconSize: 28,
        style: IconButton.styleFrom(
          minimumSize: Size(size, size),
        ),
        icon: Icon(icon),
      ),
    );
  }
}
