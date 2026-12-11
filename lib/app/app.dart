import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../features/care/bloc/care_cubit.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/bloc/auth_cubit.dart';
import '../features/auth/view/sign_in_screen.dart';
import '../features/care/view/app_shell.dart';

class CarelyApp extends StatelessWidget {
  const CarelyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Carely — cuidado inteligente',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: BlocBuilder<AuthCubit, AuthStatus>(
      builder: (context, status) => switch (status) {
        AuthStatus.checking => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        AuthStatus.signedOut => const SignInScreen(),
        AuthStatus.signedIn => const _SignedInRoot(),
      },
    ),
  );
}

class _SignedInRoot extends StatefulWidget {
  const _SignedInRoot();
  @override
  State<_SignedInRoot> createState() => _SignedInRootState();
}

class _SignedInRootState extends State<_SignedInRoot> {
  @override
  void initState() {
    super.initState();
    context.read<CareCubit>().load();
  }

  @override
  Widget build(BuildContext context) => const AppShell();
}
