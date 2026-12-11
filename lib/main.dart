import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app/app.dart';
import 'app/firebase_bootstrap.dart';
import 'features/auth/bloc/auth_cubit.dart';
import 'features/care/bloc/care_cubit.dart';
import 'features/care/data/care_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'features/care/data/firebase_care_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CareRepository>(
          create: (_) => FirebaseCareRepository(
            FirebaseFirestore.instance,
            FirebaseAuth.instance,
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => AuthCubit()),
          BlocProvider(
            create: (context) => CareCubit(context.read<CareRepository>()),
          ),
        ],
        child: const CarelyApp(),
      ),
    ),
  );
}
