import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kot_tok/app/routes.dart';
import 'package:kot_tok/app/theme/app_colors.dart';
import 'package:kot_tok/app/theme/text_styles.dart';
import 'package:kot_tok/core/constants/logo.dart';
import 'package:kot_tok/features/auth/providers/auth_provider.dart';
import 'package:kot_tok/features/auth/widgets/auth_bottom_prompt.dart';
import 'package:kot_tok/features/auth/widgets/button.dart';
import 'package:kot_tok/features/auth/widgets/text_field.dart';
import 'package:provider/provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _emailFocusNode = FocusNode();

  bool _submitted = false;
  String _submittedEmail = '';
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  void _showSnackBar(String message, {required Color backgroundColor}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  void _goBackToLogin() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();

    final authProvider = context.read<AuthProvider>();
    if (authProvider.isLoading) return;

    if (!_formKey.currentState!.validate()) {
      if (_autovalidateMode != AutovalidateMode.onUserInteraction) {
        setState(() {
          _autovalidateMode = AutovalidateMode.onUserInteraction;
        });
      }
      return;
    }

    final email = _emailController.text.trim();
    final success = await authProvider.resetPassword(email);

    if (!mounted) return;

    if (success) {
      TextInput.finishAutofillContext();
      setState(() {
        _submittedEmail = email;
        _submitted = true;
      });
    } else if (authProvider.errorMessage != null) {
      _showSnackBar(
        authProvider.errorMessage!,
        backgroundColor: AppColors.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    final screenSize = MediaQuery.sizeOf(context);
    final isTabletOrDesktop = screenSize.width >= 600;
    final isCompactHeight = screenSize.height < 720;

    final content = _submitted
        ? _buildSuccessView(isCompactHeight)
        : _buildFormView(isLoading, isCompactHeight);

    return Scaffold(
      backgroundColor:
          isTabletOrDesktop ? const Color(0xFFF7F8FC) : AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: isLoading ? null : _goBackToLogin,
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTabletOrDesktop ? 24 : 20,
                        vertical: isCompactHeight ? 16 : 24,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: isTabletOrDesktop
                            ? Container(
                                padding: const EdgeInsets.all(32),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 24,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: content,
                              )
                            : content,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFormView(bool isLoading, bool isCompactHeight) {
    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Center(child: Logo()),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Reset password',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: AppColors.textTitleColor,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'Enter your email to receive a password reset link.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySecondary.copyWith(height: 1.4),
              ),
            ),
            SizedBox(height: isCompactHeight ? 22 : 28),
            const _FieldLabel(text: 'Email'),
            const SizedBox(height: 6),
            _buildEmailField(isLoading),
            const SizedBox(height: 24),
            Button(
              onPressed: isLoading ? null : _submitForm,
              title: 'Send reset link',
              isLoading: isLoading,
            ),
            const SizedBox(height: 24),
            IgnorePointer(
              ignoring: isLoading,
              child: Opacity(
                opacity: isLoading ? 0.6 : 1,
                child: AuthBottomPrompt(
                  promptText: 'Remember your password? ',
                  actionText: 'Log in',
                  onTap: _goBackToLogin,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessView(bool isCompactHeight) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_outlined,
            size: 36,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Check your email',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.textTitleColor,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We have sent password reset instructions to $_submittedEmail.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySecondary.copyWith(height: 1.4),
        ),
        SizedBox(height: isCompactHeight ? 24 : 32),
        Button(
          onPressed: _goBackToLogin,
          title: 'Back to log in',
        ),
        const SizedBox(height: 24),
        AuthBottomPrompt(
          promptText: "Didn't receive the email? ",
          actionText: 'Try again',
          onTap: () {
            setState(() {
              _submitted = false;
            });
          },
        ),
      ],
    );
  }

  Widget _buildEmailField(bool isLoading) {
    return MyTextField(
      controller: _emailController,
      focusNode: _emailFocusNode,
      enabled: !isLoading,
      hintText: 'Enter your email',
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      prefixIcon: const Icon(
        Icons.mail_outline_rounded,
        color: AppColors.textHint,
        size: 20,
      ),
      onFieldSubmitted: (_) => _submitForm(),
      validator: _validateEmail,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}
