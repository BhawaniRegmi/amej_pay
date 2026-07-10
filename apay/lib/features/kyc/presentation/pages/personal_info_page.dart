import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_event.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_state.dart';
import 'package:apay/features/kyc/presentation/widgets/read_only_field.dart';
import 'package:apay/features/kyc/presentation/widgets/gender_selector.dart';
import 'package:apay/features/kyc/presentation/widgets/marital_status_selector.dart';
import 'package:apay/features/kyc/presentation/widgets/spouse_info_form.dart';
import 'package:apay/features/kyc/domain/entities/spouse_info.dart';
import 'package:apay/features/kyc/domain/entities/gender.dart';
import 'package:apay/features/kyc/domain/entities/marital_status.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _spouseFullNameController = TextEditingController();
  final _spousePhoneController = TextEditingController();
  final _spouseNationalityController = TextEditingController();

  @override
  void dispose() {
    _spouseFullNameController.dispose();
    _spousePhoneController.dispose();
    _spouseNationalityController.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KycBloc, KycState>(
      builder: (context, state) {
        final profile = state.userProfile;
        final showSpouseSection = state.maritalStatus?.name == 'married';

        if (profile == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Auto-filled Information',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              ReadOnlyField(label: 'First Name', value: profile.firstName),
              const SizedBox(height: 12),
              ReadOnlyField(label: 'Last Name', value: profile.lastName),
              const SizedBox(height: 12),
              // ReadOnlyField(label: 'Full Name', value: profile.fullName),
              // const SizedBox(height: 12),
              ReadOnlyField(label: 'Email Address', value: profile.email),
              if (profile.phoneNumber != null) ...[
                const SizedBox(height: 12),
                ReadOnlyField(
                  label: 'Phone Number',
                  value: profile.phoneNumber!,
                ),
              ],
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Personal Information',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              GenderSelector(
                selectedGender: state.gender,
                onChanged: (Gender gender) {
                  context.read<KycBloc>().add(UpdateGenderEvent(gender));
                },
                errorText: state.validationErrors['gender'],
              ),
              const SizedBox(height: 20),
              MaritalStatusSelector(
                selectedStatus: state.maritalStatus,
                onChanged: (MaritalStatus status) {
                  context.read<KycBloc>().add(UpdateMaritalStatusEvent(status));
                  if (status.name != 'married') {
                    _spouseFullNameController.clear();
                    _spousePhoneController.clear();
                    _spouseNationalityController.clear();
                  }
                },
                errorText: state.validationErrors['maritalStatus'],
              ),
              if (showSpouseSection) ...[
                const SizedBox(height: 20),
                SpouseInfoForm(
                  fullName:
                      state.spouseInfo?.fullName ??
                      _spouseFullNameController.text,
                  phoneNumber: state.spouseInfo?.phoneNumber,
                  nationality: state.spouseInfo?.nationality,
                  onFullNameChanged: (value) {
                    final info = SpouseInfo(
                      fullName: value,
                      phoneNumber: _spousePhoneController.text.isEmpty
                          ? null
                          : _spousePhoneController.text,
                      nationality: _spouseNationalityController.text.isEmpty
                          ? null
                          : _spouseNationalityController.text,
                    );
                    context.read<KycBloc>().add(UpdateSpouseInfoEvent(info));
                  },
                  onPhoneNumberChanged: (value) {
                    final current = state.spouseInfo;
                    final info = SpouseInfo(
                      fullName:
                          current?.fullName ?? _spouseFullNameController.text,
                      phoneNumber: value,
                      nationality:
                          current?.nationality ??
                          _spouseNationalityController.text,
                    );
                    context.read<KycBloc>().add(UpdateSpouseInfoEvent(info));
                  },
                  onNationalityChanged: (value) {
                    final current = state.spouseInfo;
                    final info = SpouseInfo(
                      fullName:
                          current?.fullName ?? _spouseFullNameController.text,
                      phoneNumber:
                          current?.phoneNumber ?? _spousePhoneController.text,
                      nationality: value,
                    );
                    context.read<KycBloc>().add(UpdateSpouseInfoEvent(info));
                  },
                  fullNameError: state.validationErrors['spouseFullName'],
                ),
              ],
              const SizedBox(height: 20),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outline.withAlpha(25),
                  ),
                ),
                child: CheckboxListTile(
                  value: state.hasNoCriminalRecord,
                  onChanged: (value) {
                    context.read<KycBloc>().add(
                      UpdateCriminalRecordEvent(value ?? false),
                    );
                  },
                  title: const Text('No Criminal Record'),
                  subtitle: const Text('I confirm I have no criminal record'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }
}
