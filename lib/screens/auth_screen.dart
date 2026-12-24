
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;
  bool isResetting = false;
  bool hidePassword = true;

  static const Color purple = Color(0xFF9B8CFF);
  static const Color background = Color(0xFF080B18);

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> resetPassword() async {
    final email = _emailController.text.trim();

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email)) {
      showMessage('ابتدا ایمیل معتبر خود را وارد کنید.');
      return;
    }

    setState(() => isResetting = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      showMessage(
        'اگر این ایمیل حسابی داشته باشد، لینک بازیابی رمز برایش ارسال می‌شود. ایمیل خود را بررسی کنید.',
      );
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'invalid-email':
          message = 'ایمیل معتبر نیست.';
          break;
        case 'network-request-failed':
          message = 'اتصال اینترنت را بررسی کنید.';
          break;
        case 'too-many-requests':
          message = 'درخواست‌های زیاد انجام شده است. بعداً امتحان کنید.';
          break;
        default:
          message = 'ارسال ایمیل بازیابی موفق نشد.';
      }

      showMessage(message);
    } catch (_) {
      showMessage('خطا در ارسال ایمیل بازیابی.');
    } finally {
      if (mounted) {
        setState(() => isResetting = false);
      }
    }
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    User? newlyCreatedUser;

    try {
      final auth = FirebaseAuth.instance;

      if (isLogin) {
        await auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        final fullName = _nameController.text.trim();
        final username =
            _usernameController.text.trim().toLowerCase();

        final credential =
            await auth.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        final user = credential.user;

        if (user == null) {
          throw Exception('USER_CREATION_FAILED');
        }

        newlyCreatedUser = user;

        await user.updateDisplayName(fullName);

        final firestore = FirebaseFirestore.instance;

        final usernameRef =
            firestore.collection('usernames').doc(username);

        final userRef =
            firestore.collection('users').doc(user.uid);

        await firestore.runTransaction((transaction) async {
          final existingUsername =
              await transaction.get(usernameRef);

          if (existingUsername.exists) {
            throw Exception('USERNAME_TAKEN');
          }

          transaction.set(usernameRef, {
            'uid': user.uid,
            'username': username,
          });

          transaction.set(userRef, {
            'id': user.uid,
            'username': username,
            'fullName': fullName,
            'bio': '',
            'profileImage': '',
            'coverImage': '',
            'country': 'Afghanistan',
            'language': 'fa',
            'followersCount': 0,
            'followingCount': 0,
            'postsCount': 0,
            'isVerified': false,
            'isPrivate': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        });

        newlyCreatedUser = null;
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'این ایمیل قبلاً ثبت شده است.';
          break;
        case 'invalid-email':
          message = 'ایمیل معتبر نیست.';
          break;
        case 'weak-password':
          message = 'رمز عبور ضعیف است.';
          break;
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'ایمیل یا رمز عبور اشتباه است.';
          break;
        case 'network-request-failed':
          message = 'اتصال اینترنت را بررسی کنید.';
          break;
        case 'too-many-requests':
          message = 'تلاش‌های زیاد انجام شده است. بعداً امتحان کنید.';
          break;
        default:
          message = 'خطا: ${e.message ?? e.code}';
      }

      showMessage(message);
    } catch (e) {
      if (newlyCreatedUser != null) {
        try {
          await newlyCreatedUser.delete();
        } catch (_) {}
      }

      if (!mounted) return;

      final errorText = e.toString();

      if (errorText.contains('USERNAME_TAKEN')) {
        showMessage('این نام کاربری قبلاً گرفته شده است.');
      } else {
        showMessage(
          'ثبت‌نام کامل نشد. اتصال اینترنت و قوانین Firestore را بررسی کنید.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool password = false,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      obscureText: password && hidePassword,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60),
        prefixIcon: Icon(icon, color: purple),
        suffixIcon: password
            ? IconButton(
                onPressed: () {
                  setState(() => hidePassword = !hidePassword);
                },
                icon: Icon(
                  hidePassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.white54,
                ),
              )
            : null,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: purple),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 30),

                  const Icon(
                    Icons.public,
                    size: 70,
                    color: purple,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'LIVORA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    isLogin
                        ? 'خوش آمدید! وارد حساب خود شوید'
                        : 'به خانواده جهانی LIVORA بپیوندید',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 35),

                  if (!isLogin) ...[
                    buildField(
                      controller: _nameController,
                      label: 'نام کامل',
                      icon: Icons.person_outline,
                      validator: (value) {
                        if (value == null ||
                            value.trim().length < 2) {
                          return 'نام خود را درست وارد کنید.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    buildField(
                      controller: _usernameController,
                      label: 'نام کاربری',
                      icon: Icons.alternate_email,
                      validator: (value) {
                        final username = value?.trim() ?? '';

                        if (!RegExp(
                          r'^[a-zA-Z0-9_]{3,20}$',
                        ).hasMatch(username)) {
                          return '۳ تا ۲۰ حرف انگلیسی، عدد یا زیرخط وارد کنید.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),
                  ],

                  buildField(
                    controller: _emailController,
                    label: 'ایمیل',
                    icon: Icons.email_outlined,
                    keyboard: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null ||
                          !RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          ).hasMatch(value.trim())) {
                        return 'یک ایمیل معتبر وارد کنید.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  buildField(
                    controller: _passwordController,
                    label: 'رمز عبور',
                    icon: Icons.lock_outline,
                    password: true,
                    validator: (value) {
                      if (value == null || value.length < 8) {
                        return 'رمز عبور باید حداقل ۸ حرف باشد.';
                      }
                      return null;
                    },
                  ),

                  if (!isLogin) ...[
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: hidePassword,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'تکرار رمز عبور',
                        labelStyle:
                            const TextStyle(color: Colors.white60),
                        prefixIcon: const Icon(
                          Icons.lock_reset,
                          color: purple,
                        ),
                        filled: true,
                        fillColor:
                            Colors.white.withValues(alpha: 0.06),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'رمزهای عبور یکسان نیستند.';
                        }
                        return null;
                      },
                    ),
                  ],

                  if (isLogin) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed:
                            isLoading || isResetting
                                ? null
                                : resetPassword,
                        child: isResetting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: purple,
                                ),
                              )
                            : const Text(
                                'رمز عبور را فراموش کرده‌اید؟',
                                style: TextStyle(color: purple),
                              ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: isLoading || isResetting
                          ? null
                          : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(
                              color: background,
                            )
                          : Text(
                              isLogin ? 'ورود به حساب' : 'ساخت حساب',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextButton(
                    onPressed: isLoading || isResetting
                        ? null
                        : () {
                            setState(() {
                              isLogin = !isLogin;
                              _formKey.currentState?.reset();
                              _passwordController.clear();
                              _confirmPasswordController.clear();
                            });
                          },
                    child: Text(
                      isLogin
                          ? 'حساب ندارید؟ ثبت‌نام کنید'
                          : 'قبلاً حساب ساخته‌اید؟ وارد شوید',
                      style: const TextStyle(
                        color: purple,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
