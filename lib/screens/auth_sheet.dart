import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/user_session.dart';
import '../theme/cupangin_theme.dart';
import '../widgets/cupangin_popups.dart';
import '../widgets/cupangin_widgets.dart';
import 'onboarding_steps_screen.dart';

Future<void> showCupanginAuthSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.36),
    builder: (_) => const CupanginAuthSheet(),
  );
}

enum _AuthStep { email, verify, signingIn }

class CupanginAuthSheet extends StatefulWidget {
  final VoidCallback? onAuthenticated;

  const CupanginAuthSheet({super.key, this.onAuthenticated});

  @override
  State<CupanginAuthSheet> createState() => _CupanginAuthSheetState();
}

class _CupanginAuthSheetState extends State<CupanginAuthSheet> {
  _AuthStep _step = _AuthStep.email;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _otpFocus = FocusNode();

  bool _otpVerifiedHighlight = false;
  double _signInProgress = 0.15;
  Timer? _verifyTimer;
  Timer? _signInTimer;
  String? _emailError;

  @override
  void dispose() {
    _verifyTimer?.cancel();
    _signInTimer?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    _emailFocus.dispose();
    _otpFocus.dispose();
    super.dispose();
  }

  void _submitEmail() {
    final raw = _emailController.text.trim();
    final email = raw.isEmpty ? 'andi.setiawan@cupangin.id' : raw;
    if (raw.isNotEmpty && !raw.contains('@')) {
      setState(() => _emailError = 'Please enter a valid email address');
      return;
    }
    UserSession().setEmail(email);
    setState(() {
      _emailError = null;
      _emailController.text = email;
      _otpController.clear();
      _otpVerifiedHighlight = false;
      _step = _AuthStep.verify;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocus.requestFocus();
    });
  }

  void _onOtpChanged(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits != value) {
      _otpController.value = TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }
    setState(() {});

    if (digits.length == 6 && !_otpVerifiedHighlight) {
      _otpFocus.unfocus();
      _verifyTimer?.cancel();
      _verifyTimer = Timer(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        setState(() => _otpVerifiedHighlight = true);
        _verifyTimer = Timer(const Duration(milliseconds: 520), () {
          if (!mounted) return;
          _startSigningIn();
        });
      });
    }
  }

  void _autofillDemoCode() {
    _otpController.text = '530547';
    _onOtpChanged('530547');
  }

  void _startSigningIn() {
    setState(() {
      _step = _AuthStep.signingIn;
      _signInProgress = 0.25;
    });
    _signInTimer?.cancel();
    _signInTimer = Timer(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _signInProgress = 0.78);
    });
    _verifyTimer?.cancel();
    _verifyTimer = Timer(const Duration(milliseconds: 820), () {
      if (!mounted) return;
      if (widget.onAuthenticated != null) {
        widget.onAuthenticated!();
        return;
      }
      final navigator = Navigator.of(context, rootNavigator: true);
      navigator.pop();
      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) => const OnboardingStepsScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final sheetHeight = MediaQuery.of(context).size.height * 0.90;

    return Container(
      height: sheetHeight,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
                Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                CupanginCircleIconButton(
                  icon: Icons.close_rounded,
                  size: 42,
                  iconSize: 21,
                  semanticLabel: 'Close sign in',
                  onTap: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'cupangin.app',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: CupanginColors.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (_step == _AuthStep.signingIn) ...[
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 72,
                          height: 3.5,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              CupanginRadius.pill,
                            ),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                begin: 0.1,
                                end: _signInProgress,
                              ),
                              duration: const Duration(milliseconds: 450),
                              builder: (_, value, _) => LinearProgressIndicator(
                                value: value,
                                backgroundColor: CupanginColors.surfaceSoft,
                                valueColor: const AlwaysStoppedAnimation(
                                  CupanginColors.brandBlue,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                CupanginCircleIconButton(
                  icon: Icons.subject_rounded,
                  size: 42,
                  iconSize: 20,
                  semanticLabel: 'Sign in options',
                  onTap: () {
                    showCupanginPopup<void>(
                      context: context,
                      icon: Icons.verified_user_rounded,
                      title: 'Cupangin Security',
                      message:
                          'Passwordless sign-in uses one-time 6-digit email verification to keep your orders and collections protected.',
                      primaryLabel: 'Got it',
                    );
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: switch (_step) {
                _AuthStep.email => _buildEmailStep(),
                _AuthStep.verify => _buildVerifyStep(),
                _AuthStep.signingIn => _buildSigningInStep(),
              },
            ),
          ),

          if (_step != _AuthStep.email)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'English',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: CupanginColors.textSecondary,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: CupanginColors.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CupanginCircleIconButton(
                          icon: Icons.chevron_left_rounded,
                          size: 44,
                          iconSize: 24,
                          iconColor: _step == _AuthStep.verify
                              ? CupanginColors.textPrimary
                              : CupanginColors.textMuted,
                          semanticLabel: 'Back to email entry',
                          onTap: () {
                            if (_step == _AuthStep.verify) {
                              setState(() => _step = _AuthStep.email);
                            }
                          },
                        ),
                        Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              CupanginRadius.pill,
                            ),
                            border: Border.all(color: CupanginColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Share',
                                icon: const Icon(
                                  Icons.ios_share_rounded,
                                  size: 19,
                                  color: CupanginColors.textPrimary,
                                ),
                                onPressed: () {
                                  showCupanginToastPopup(
                                    context,
                                    message: 'cupangin.app link copied',
                                    icon: Icons.link_rounded,
                                  );
                                },
                              ),
                              IconButton(
                                tooltip: _step == _AuthStep.signingIn
                                    ? 'Cancel'
                                    : 'Resend code',
                                icon: Icon(
                                  _step == _AuthStep.signingIn
                                      ? Icons.close_rounded
                                      : Icons.refresh_rounded,
                                  size: 20,
                                  color: CupanginColors.textPrimary,
                                ),
                                onPressed: () {
                                  if (_step == _AuthStep.verify) {
                                    showCupanginToastPopup(
                                      context,
                                      message: 'New code sent (530547)',
                                      icon: Icons.mail_outline_rounded,
                                    );
                                  } else {
                                    Navigator.of(context).pop();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmailStep() {
    return SingleChildScrollView(
      key: const ValueKey('email_step'),
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          const Center(child: CupanginSymbolMark(size: 34)),
          const SizedBox(height: 18),
          const Text(
            'Sign in to Cupangin',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: CupanginTheme.displayFontFamily,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: CupanginColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Or create an account',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: CupanginColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          TextField(
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _submitEmail(),
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: CupanginColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Enter your email',
              errorText: _emailError,
              filled: true,
              fillColor: CupanginColors.surfaceSubtle,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 17,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(CupanginRadius.pill),
                borderSide: const BorderSide(
                  color: CupanginColors.obsidian,
                  width: 1.2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(CupanginRadius.pill),
                borderSide: const BorderSide(
                  color: CupanginColors.obsidian,
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(CupanginRadius.pill),
                borderSide: const BorderSide(
                  color: CupanginColors.brandBlue,
                  width: 1.8,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _submitEmail,
              child: const Text('Continue'),
            ),
          ),
          const SizedBox(height: 16),

          const Text.rich(
            TextSpan(
              text: 'By continuing, you agree to the ',
              style: TextStyle(
                fontSize: 12.5,
                color: CupanginColors.textSecondary,
                height: 1.45,
              ),
              children: [
                TextSpan(
                  text: 'terms',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
                TextSpan(text: ' and acknowledge the '),
                TextSpan(
                  text: 'privacy policy',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
                TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyStep() {
    final code = _otpController.text;
    final email = UserSession().email;

    return SingleChildScrollView(
      key: const ValueKey('verify_step'),
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        children: [
          _PhoneMailGraphic(),
          const SizedBox(height: 22),
          const Text(
            'Verify your email',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: CupanginTheme.displayFontFamily,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: CupanginColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter code sent to',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              color: CupanginColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            email,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: CupanginColors.textPrimary,
            ),
          ),
          const SizedBox(height: 26),

          GestureDetector(
            onTap: () => _otpFocus.requestFocus(),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 58,
                  child: Opacity(
                    opacity: 0.0,
                    child: TextField(
                      controller: _otpController,
                      focusNode: _otpFocus,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: _onOtpChanged,
                      decoration: const InputDecoration(counterText: ''),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final boxWidth =
                        ((constraints.maxWidth - 62) / 6).clamp(38.0, 52.0);
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 0; i < 6; i++) ...[
                          if (i == 3)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: CupanginColors.border,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                          else if (i > 0)
                            const SizedBox(width: 7),
                          _OtpDigitBox(
                            width: boxWidth,
                            digit: i < code.length ? code[i] : '',
                            isActive: i == code.length && !_otpVerifiedHighlight,
                            isVerified: _otpVerifiedHighlight,
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          TextButton(
            onPressed: () {
              setState(() {
                _otpController.clear();
                _otpVerifiedHighlight = false;
                _step = _AuthStep.email;
              });
            },
            style: TextButton.styleFrom(
              foregroundColor: CupanginColors.textPrimary,
            ),
            child: const Text(
              'Change email address',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),

          TextButton.icon(
            onPressed: _otpVerifiedHighlight ? null : _autofillDemoCode,
            style: TextButton.styleFrom(
              foregroundColor: CupanginColors.brandBlue,
              backgroundColor: CupanginColors.brandBlueTint,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            icon: const Icon(Icons.bolt_rounded, size: 17),
            label: const Text(
              'Use demo code 530547',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSigningInStep() {
    final session = UserSession();
    return Center(
      key: const ValueKey('signing_in_step'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: CupanginColors.surfaceSubtle,
                shape: BoxShape.circle,
                border: Border.all(color: CupanginColors.border, width: 1),
              ),
              child: Center(
                child: Text(
                  session.initial,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: CupanginColors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Signing you in...',
              style: TextStyle(
                fontFamily: CupanginTheme.displayFontFamily,
                fontSize: 23,
                fontWeight: FontWeight.w700,
                color: CupanginColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              session.email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14.5,
                color: CupanginColors.textSecondary,
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _PhoneMailGraphic extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 70,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [CupanginColors.brandBlue, CupanginColors.brandNavy],
        ),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: CupanginColors.obsidian, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: CupanginColors.brandBlue.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 24,
              height: 17,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.mail_rounded,
                size: 13,
                color: CupanginColors.brandBlue,
              ),
            ),
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: CupanginColors.badgeRed,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpDigitBox extends StatelessWidget {
  final double width;
  final String digit;
  final bool isActive;
  final bool isVerified;

  const _OtpDigitBox({
    required this.width,
    required this.digit,
    required this.isActive,
    required this.isVerified,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isVerified
        ? CupanginColors.brandBlue
        : isActive
            ? CupanginColors.obsidian
            : CupanginColors.border;

    final bgColor = isVerified
        ? CupanginColors.brandBlueTint
        : CupanginColors.surfaceSubtle;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: width,
      height: 54,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: isVerified || isActive ? 1.8 : 1.0,
        ),
      ),
      child: Center(
        child: Text(
          digit,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: isVerified
                ? CupanginColors.brandBlue
                : CupanginColors.textSecondary,
          ),
        ),
      ),
    );
  }
}