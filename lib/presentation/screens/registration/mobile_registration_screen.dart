import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';
import '../../../core/constants/app_constants.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../widgets/widgets.dart';
import '../membership/membership_enrollment_screen.dart';

/// Screen 1: User enters their 10-digit mobile number.
/// On Submit → OTP is sent → navigates to [OtpVerificationScreen].
class MobileRegistrationScreen extends StatefulWidget {
  static const routeName = '/mobile-registration';
  const MobileRegistrationScreen({super.key});

  @override
  State<MobileRegistrationScreen> createState() =>
      _MobileRegistrationScreenState();
}

class _MobileRegistrationScreenState extends State<MobileRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      SendOtpRequested(mobile: _mobileController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is OtpSent) {
          showSuccessDialog(
            context,
            title: AppStrings.otpSentSuccess,
            subtitle: '+91 xxxxxxx${state.mobile.substring(7)}',
            autoDismiss: const Duration(seconds: 2),
          );
          Future.delayed(const Duration(seconds: 2), () {
            if (context.mounted) {
              Navigator.of(context).pushNamed(
                OtpVerificationScreen.routeName,
                arguments: state.mobile,
              );
            }
          });
        } else if (state is AuthFailureState) {
          showErrorSnackBar(context, state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final isLoading = state is AuthLoading;
              return Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            AppStrings.mobileRegistrationTitle,
                            style: AppTextStyles.heading1,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppStrings.mobileSubtitle,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          SectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Mobile number field
                                RichText(
                                  text: const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: AppStrings.enterMobile,
                                        style: AppTextStyles.label,
                                      ),
                                      TextSpan(
                                        text: ' *',
                                        style: TextStyle(
                                          color: AppColors.error,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _mobileController,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  style: AppTextStyles.body,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return AppStrings.validMobileError;
                                    }
                                    if (v.length != 10) {
                                      return AppStrings.validMobileError;
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    hintText: '0000000000',
                                    hintStyle: AppTextStyles.body.copyWith(
                                      color: AppColors.textHint,
                                    ),
                                    prefixIcon: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 14,
                                      ),
                                      child: Text(
                                        '+91',
                                        style: AppTextStyles.bodyMedium,
                                      ),
                                    ),
                                    prefixIconConstraints: const BoxConstraints(
                                      minWidth: 0,
                                    ),
                                    filled: true,
                                    fillColor: AppColors.surface,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                      borderSide: const BorderSide(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                      borderSide: const BorderSide(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                      borderSide: const BorderSide(
                                        color: AppColors.borderFocus,
                                        width: 1.5,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                      borderSide: const BorderSide(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                AppButton(
                                  label: AppStrings.submit,
                                  onPressed: isLoading ? null : _onSubmit,
                                  isLoading: isLoading,
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Center(
                            child: Text(
                              'By continuing you agree to our Terms &\nConditions and Privacy Policy',
                              style: AppTextStyles.caption,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ),
                    ),
                  ),
                  if (isLoading) const LoadingOverlay(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// OTP VERIFICATION SCREEN
// ─────────────────────────────────────────

/// Screen 2: 4-digit OTP input + verify.
/// Receives [mobile] as route argument.
class OtpVerificationScreen extends StatefulWidget {
  static const routeName = '/otp-verification';
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  late String _mobile;
  int _resendSeconds = 29;
  bool _canResend = false;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mobile = ModalRoute.of(context)!.settings.arguments as String? ?? '';
    _startResendTimer();
  }

  void _startResendTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_resendSeconds > 0) {
        setState(() {
          _resendSeconds--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel(); // stop timer
      }
    });
  }

  void _onVerify() {
    final otp = _otpController.text.trim();
    if (otp.length < 4) {
      showErrorSnackBar(context, AppStrings.otpError);
      return;
    }
    context.read<AuthBloc>().add(VerifyOtpRequested(mobile: _mobile, otp: otp));
  }

  void _onResend() {
    if (!_canResend) return;

    setState(() {
      _resendSeconds = 29;
      _canResend = false;
    });

    context.read<AuthBloc>().add(ResendOtpRequested(mobile: _mobile));

    _startResendTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          showSuccessDialog(
            context,
            title: AppStrings.otpVerified,
            subtitle: AppStrings.otpVerifiedSuccess,
          );
          Future.delayed(const Duration(seconds: 2), () {
            if (context.mounted) {
              Navigator.of(
                context,
              ).pushReplacementNamed(MembershipEnrollmentScreen.routeName);
            }
          });
        } else if (state is AuthFailureState) {
          showErrorSnackBar(context, state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final isLoading = state is AuthLoading;
              return Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // const SizedBox(height: AppSpacing.xl),
                        Text(
                          AppStrings.checkMobile,
                          style: AppTextStyles.heading1,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        RichText(
                          text: TextSpan(
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            children: [
                              const TextSpan(text: 'Reset link sent to '),
                              TextSpan(
                                text: '+91 $_mobile',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const TextSpan(
                                text: '. Enter 4-digit code from mobile no.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.enterOtp,
                                style: AppTextStyles.label,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              // OTP PIN input
                              Pinput(
                                controller: _otpController,
                                length: 6,
                                keyboardType: TextInputType.number,
                                defaultPinTheme: PinTheme(
                                  width: 64,
                                  height: 56,
                                  textStyle: AppTextStyles.heading2,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.border),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                    color: AppColors.surface,
                                  ),
                                ),
                                focusedPinTheme: PinTheme(
                                  width: 64,
                                  height: 56,
                                  textStyle: AppTextStyles.heading2,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.primary,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                    color: AppColors.surface,
                                  ),
                                ),
                                errorPinTheme: PinTheme(
                                  width: 64,
                                  height: 56,
                                  textStyle: AppTextStyles.heading2,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.error),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.sm,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                AppStrings.otpError,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppButton(
                                label: AppStrings.otpVerify,
                                onPressed: isLoading ? null : _onVerify,
                                isLoading: isLoading,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              // Resend
                              Center(
                                child: _canResend
                                    ? GestureDetector(
                                        onTap: _onResend,
                                        child: const Text(
                                          AppStrings.resend,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      )
                                    : Text(
                                        '00:${_resendSeconds.toString().padLeft(2, '0')}s  Resend conformation code',
                                        style: AppTextStyles.caption,
                                      ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Center(
                          child: Text(
                            'By continuing you agree to our Terms &\nConditions and Privacy Policy',
                            style: AppTextStyles.caption,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),
                  if (isLoading) const LoadingOverlay(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
