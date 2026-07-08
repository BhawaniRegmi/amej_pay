import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_event.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_state.dart';
import 'package:apay/features/kyc/presentation/pages/personal_info_page.dart';
import 'package:apay/features/kyc/presentation/pages/identity_verification_page.dart';
import 'package:apay/features/kyc/presentation/pages/address_page.dart';
import 'package:apay/features/kyc/presentation/pages/selfie_page.dart';
import 'package:apay/features/kyc/presentation/pages/review_page.dart';
import 'package:apay/features/kyc/presentation/pages/success_page.dart';

class KycWizardPage extends StatefulWidget {
  const KycWizardPage({super.key});

  @override
  State<KycWizardPage> createState() => _KycWizardPageState();
}

class _KycWizardPageState extends State<KycWizardPage> {
  final _pageController = PageController();
  final List<String> _stepTitles = [
    'Profile',
    'Personal',
    'Identity',
    'Address',
    'Selfie',
    'Review',
  ];

  @override
  void initState() {
    super.initState();
    context.read<KycBloc>().add(LoadUserProfileEvent());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<KycBloc, KycState>(
      listener: (context, state) {
        if (state.status == KycStatus.submitted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const SuccessPage()),
          );
        } else if (state.status == KycStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'An error occurred'),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('KYC Verification'),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(100),
              child: _buildStepper(context, state),
            ),
          ),
          body: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              BlocBuilder<KycBloc, KycState>(
                builder: (context, state) {
                  if (state.status == KycStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return const PersonalInfoPage();
                },
              ),
              const PersonalInfoPage(),
              const IdentityVerificationPage(),
              const AddressPage(),
              const SelfiePage(),
              ReviewPage(onEditStep: () => _goToStep(state.currentStep)),
            ],
          ),
          bottomNavigationBar: _buildBottomBar(context, state),
        );
      },
    );
  }

  Widget _buildStepper(BuildContext context, KycState state) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Row(
            children: List.generate(_stepTitles.length, (index) {
              final isCompleted = state.currentStep > index;
              final isCurrent = state.currentStep == index;
              return Expanded(
                child: GestureDetector(
                  onTap: index < state.currentStep || _canNavigateToStep(index, state)
                      ? () => _goToStep(index)
                      : null,
                  child: Column(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCompleted
                              ? theme.colorScheme.primary
                              : isCurrent
                                  ? theme.colorScheme.primaryContainer
                                  : theme.colorScheme.surfaceContainerHighest,
                          border: Border.all(
                            color: isCurrent
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: isCompleted
                              ? Icon(
                                  Icons.check,
                                  size: 16,
                                  color: theme.colorScheme.onPrimary,
                                )
                              : Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isCurrent
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _stepTitles[index],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                          color: isCurrent
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (state.currentStep + 1) / _stepTitles.length,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }

  bool _canNavigateToStep(int targetStep, KycState state) {
    switch (targetStep) {
      case 0:
        return true;
      case 1:
        return state.isStep0Valid;
      case 2:
        return state.isStep0Valid && state.isStep1Valid;
      case 3:
        return state.isStep0Valid && state.isStep1Valid && state.isStep2Valid;
      case 4:
        return state.isStep0Valid && state.isStep1Valid && state.isStep2Valid && state.isStep3Valid;
      case 5:
        return state.isStep0Valid && state.isStep1Valid && state.isStep2Valid && state.isStep3Valid && state.isStep4Valid;
      default:
        return false;
    }
  }

  Widget _buildBottomBar(BuildContext context, KycState state) {
    final isLastStep = state.currentStep == _stepTitles.length - 1;
    final isFirstStep = state.currentStep == 0;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (!isFirstStep)
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    context.read<KycBloc>().add(PreviousStepEvent());
                    _goToStep(state.currentStep - 1);
                  },
                  child: const Text('Previous'),
                ),
              ),
            if (!isFirstStep) const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: state.status == KycStatus.submitting
                    ? null
                    : () {
                        if (isLastStep) {
                          context.read<KycBloc>().add(SubmitFormEvent());
                        } else {
                          context.read<KycBloc>().add(NextStepEvent());
                          _goToStep(state.currentStep + 1);
                        }
                      },
                child: state.status == KycStatus.submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isLastStep ? 'Submit' : 'Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}