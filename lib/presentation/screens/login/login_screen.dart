import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../widgets/widgets.dart';
import '../registration/mobile_registration_screen.dart';

/// Login screen — phone/email + password + captcha.
/// Navigates to [MobileRegistrationScreen] on success or "Create Account".
class LoginScreen extends StatefulWidget {
  static const routeName = '/login';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _credentialController = TextEditingController();
  final _passwordController = TextEditingController();
  final _captchaController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  String _captchaValue = '042589'; // In production, fetch from API

  @override
  void dispose() {
    _credentialController.dispose();
    _passwordController.dispose();
    _captchaController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      LoginRequested(
        credential: _credentialController.text.trim(),
        password: _passwordController.text,
        captcha: _captchaController.text.trim(),
      ),
    );
  }

  void _refreshCaptcha() {
    setState(
      () => _captchaValue =
          '${DateTime.now().millisecondsSinceEpoch % 900000 + 100000}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          Navigator.of(
            context,
          ).pushReplacementNamed(MobileRegistrationScreen.routeName);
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
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.loginTitle,
                            style: AppTextStyles.heading1,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppStrings.loginSubtitle,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SectionCard(
                            child: Column(
                              children: [
                                AppTextField(
                                  label: AppStrings.phoneOrEmail,
                                  controller: _credentialController,
                                  hintText: 'Full Name',
                                  required: true,
                                  prefixWidget: const Icon(
                                    Icons.person_outline,
                                    color: AppColors.textHint,
                                    size: 20,
                                  ),
                                  validator: (v) => v!.isEmpty
                                      ? AppStrings.requiredField
                                      : null,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                AppTextField(
                                  label: AppStrings.password,
                                  controller: _passwordController,
                                  hintText: 'Password',
                                  required: true,
                                  obscureText: _obscurePassword,
                                  prefixWidget: const Icon(
                                    Icons.lock_outline,
                                    color: AppColors.textHint,
                                    size: 20,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: AppColors.textSecondary,
                                      size: 20,
                                    ),
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                  validator: (v) => v!.isEmpty
                                      ? AppStrings.requiredField
                                      : null,
                                ),
                                const SizedBox(height: AppSpacing.md),

                                // Captcha
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _FieldLabelText(
                                      label: AppStrings.captcha,
                                      required: true,
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            height: 52,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE8E8E8),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadius.sm,
                                                  ),
                                              border: Border.all(
                                                color: AppColors.border,
                                              ),
                                            ),
                                            child: Center(
                                              child: Text(
                                                _captchaValue,
                                                style: const TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 4,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Container(
                                          height: 52,
                                          width: 52,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.sm,
                                            ),
                                          ),
                                          child: IconButton(
                                            icon: const Icon(
                                              Icons.refresh,
                                              color: Colors.white,
                                            ),
                                            onPressed: _refreshCaptcha,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    TextFormField(
                                      controller: _captchaController,
                                      // hintText: AppStrings.captcha,
                                      style: AppTextStyles.body,
                                      validator: (v) {
                                        if (v!.isEmpty) {
                                          return AppStrings.requiredField;
                                        }
                                        if (v != _captchaValue) {
                                          return 'Captcha does not match';
                                        }
                                        return null;
                                      },
                                      decoration: InputDecoration(
                                        hintStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.textHint,
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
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
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: AppSpacing.sm),

                                // Remember me + Forgot password
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _rememberMe,
                                      onChanged: (v) => setState(
                                        () => _rememberMe = v ?? false,
                                      ),
                                      activeColor: AppColors.primary,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    const Text(
                                      AppStrings.rememberMe,
                                      style: AppTextStyles.caption,
                                    ),
                                    const Spacer(),
                                    GestureDetector(
                                      onTap: () {},
                                      child: const Text(
                                        AppStrings.forgotPassword,
                                        style: AppTextStyles.link,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),
                                AppButton(
                                  label: AppStrings.loginButton,
                                  onPressed: isLoading ? null : _onLoginPressed,
                                  isLoading: isLoading,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      AppStrings.noAccount,
                                      style: AppTextStyles.caption,
                                    ),
                                    GestureDetector(
                                      onTap: () =>
                                          Navigator.of(context).pushNamed(
                                            MobileRegistrationScreen.routeName,
                                          ),
                                      child: const Text(
                                        AppStrings.createAccount,
                                        style: AppTextStyles.link,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Center(
                            child: Text(
                              'By continuing you agree to our Terms &\nConditions and Privacy Policy',
                              style: AppTextStyles.caption,
                              textAlign: TextAlign.center,
                            ),
                          ),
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

class _FieldLabelText extends StatelessWidget {
  final String label;
  final bool required;
  const _FieldLabelText({required this.label, this.required = false});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(text: label, style: AppTextStyles.label),
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
