import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/brand_mark.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../bloc/auth_cubit.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final email = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController(),
      confirmPassword = TextEditingController();
  String screen = 'login';
  bool obscure = true, busy = false, agreed = false;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final validEmail = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email.text.trim());
    final password = this.password.text;
    final securePassword =
        password.length >= 8 &&
        password.length <= 20 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'\d').hasMatch(password) &&
        RegExp(r'[^A-Za-z0-9]').hasMatch(password);
    final invalid =
        !validEmail ||
        (screen == 'register' &&
            (name.text.trim().isEmpty ||
                !securePassword ||
                confirmPassword.text != password ||
                !agreed)) ||
        (screen == 'login' && password.isEmpty);
    if (invalid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !validEmail
                ? 'Informe um e-mail válido.'
                : !agreed && screen == 'register'
                ? 'Aceite os termos para continuar.'
                : confirmPassword.text != password && screen == 'register'
                ? 'As senhas não conferem.'
                : screen == 'register'
                ? 'A senha precisa ter 8 a 20 caracteres, maiúscula, minúscula, número e símbolo.'
                : 'Informe sua senha.',
          ),
        ),
      );
      return;
    }
    setState(() => busy = true);
    try {
      final auth = context.read<AuthCubit>();
      if (screen == 'forgot') {
        await auth.sendPasswordReset(email.text.trim());
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Se o e-mail estiver cadastrado, enviaremos as instruções.',
              ),
            ),
          );
        }
      } else {
        if (screen == 'register') {
          await auth.register(name.text.trim(), email.text.trim(), password);
        } else {
          await auth.signIn(email.text.trim(), password);
        }
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_authError(error.code))));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível concluir agora. Tente novamente.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          if (screen == 'forgot') screen = 'login';
        });
      }
    }
  }

  String _authError(String code) => switch (code) {
    'email-already-in-use' =>
      'Este e-mail já tem uma conta. Entre ou recupere a senha.',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'E-mail ou senha incorretos.',
    'weak-password' => 'Escolha uma senha mais forte.',
    'invalid-email' => 'O formato do e-mail é inválido.',
    'network-request-failed' =>
      'Sem conexão. Confira a internet e tente novamente.',
    'too-many-requests' =>
      'Muitas tentativas. Aguarde um pouco e tente de novo.',
    _ => 'Não foi possível autenticar ($code).',
  };

  @override
  Widget build(BuildContext context) {
    final isRegister = screen == 'register', isForgot = screen == 'forgot';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 20),
              children: [
                const SizedBox(height: 12),
                const Center(child: BrandMark()),
                const SizedBox(height: 38),
                Center(
                  child: Text(
                    isRegister
                        ? 'Criar conta'
                        : isForgot
                        ? 'Recuperar senha'
                        : 'Entrar',
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    isRegister
                        ? 'Junte-se ao Carely e cuide de quem você ama.'
                        : isForgot
                        ? 'Informe seu e-mail para receber as instruções.'
                        : 'Acompanhe quem você ama, de onde estiver.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                if (isRegister) ...[
                  const _Label('Nome completo'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Seu nome',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
                const _Label('E-mail'),
                const SizedBox(height: 7),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'seu@email.com',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                ),
                if (!isForgot) ...[
                  const SizedBox(height: 15),
                  const _Label('Senha'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: password,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => obscure = !obscure),
                        icon: Icon(
                          obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                ],
                if (isRegister) ...[
                  const SizedBox(height: 15),
                  const _Label('Confirmar senha'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: confirmPassword,
                    obscureText: obscure,
                    decoration: const InputDecoration(
                      hintText: 'Digite a senha novamente',
                      prefixIcon: Icon(Icons.verified_user_outlined),
                    ),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: agreed,
                    onChanged: (value) =>
                        setState(() => agreed = value ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text(
                      'Li e concordo com os Termos de Uso e a Política de Privacidade',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ),
                ],
                if (!isRegister && !isForgot)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => setState(() => screen = 'forgot'),
                      child: const Text('Esqueci minha senha'),
                    ),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: busy ? null : submit,
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            isRegister
                                ? 'Cadastrar'
                                : isForgot
                                ? 'Enviar link'
                                : 'Entrar',
                          ),
                  ),
                ),
                const SizedBox(height: 15),
                Center(
                  child: TextButton(
                    onPressed: () => setState(
                      () => screen = isForgot
                          ? 'login'
                          : isRegister
                          ? 'login'
                          : 'register',
                    ),
                    child: Text(
                      isForgot
                          ? 'Voltar para o login'
                          : isRegister
                          ? 'Já tem uma conta? Fazer login'
                          : 'Não tem uma conta? Criar conta',
                    ),
                  ),
                ),
                const SizedBox(height: 27),
                const Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 14,
                        color: AppColors.muted,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Seus dados são protegidos',
                        style: TextStyle(color: AppColors.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(
    value,
    style: const TextStyle(
      color: AppColors.ink,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    ),
  );
}
