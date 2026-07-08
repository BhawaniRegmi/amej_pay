import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apay/features/kyc/data/repositories/kyc_repository_impl.dart';
import 'package:apay/features/kyc/domain/repositories/kyc_repository.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_bloc.dart';
import 'package:apay/features/kyc/presentation/pages/kyc_wizard_page.dart';

class KycModule {
  static final KycRepository _repository = KycRepositoryImpl();

  static Widget buildKycPage() {
    return BlocProvider(
      create: (_) => KycBloc(repository: _repository),
      child: const KycWizardPage(),
    );
  }

  static KycRepository get repository => _repository;
}

class KycExampleApp extends StatelessWidget {
  const KycExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KYC Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: KycModule.buildKycPage(),
    );
  }
}

void main() {
  runApp(const KycExampleApp());
}