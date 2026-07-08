import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_event.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_state.dart';
import 'package:apay/features/kyc/domain/entities/gender.dart';
import 'package:apay/features/kyc/domain/entities/marital_status.dart';
import 'package:apay/features/kyc/domain/entities/document_type.dart';

class ReviewPage extends StatelessWidget {
  final VoidCallback onEditStep;

  const ReviewPage({super.key, required this.onEditStep});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KycBloc, KycState>(
      builder: (context, state) {
        final profile = state.userProfile;
        if (profile == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Review Your Information',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'Please review all information before submitting',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              _buildSection(
                context,
                title: 'Personal Information',
                stepIndex: 0,
                children: [
                  _buildInfoRow('Full Name', profile.fullName),
                  _buildInfoRow('Email', profile.email),
                  if (profile.phoneNumber != null)
                    _buildInfoRow('Phone', profile.phoneNumber!),
                  _buildInfoRow('Gender', state.gender?.displayName ?? 'N/A'),
                  _buildInfoRow(
                    'Marital Status',
                    state.maritalStatus?.displayName ?? 'N/A',
                  ),
                  if (state.maritalStatus?.name == 'married' &&
                      state.spouseInfo != null) ...[
                    _buildInfoRow("Spouse's Name", state.spouseInfo!.fullName),
                    if (state.spouseInfo!.phoneNumber != null)
                      _buildInfoRow(
                        "Spouse's Phone",
                        state.spouseInfo!.phoneNumber!,
                      ),
                    if (state.spouseInfo!.nationality != null)
                      _buildInfoRow(
                        "Spouse's Nationality",
                        state.spouseInfo!.nationality!,
                      ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                context,
                title: 'Permanent Address',
                stepIndex: 3,
                children: [
                  if (state.permanentAddress != null) ...[
                    _buildInfoRow('Country', state.permanentAddress!.country),
                    _buildInfoRow(
                      'State/Province',
                      state.permanentAddress!.stateProvince,
                    ),
                    _buildInfoRow('District', state.permanentAddress!.district),
                    _buildInfoRow(
                      'City/Municipality',
                      state.permanentAddress!.cityMunicipality,
                    ),
                    _buildInfoRow(
                      'Ward Number',
                      state.permanentAddress!.wardNumber,
                    ),
                    _buildInfoRow(
                      'Street/Tole',
                      state.permanentAddress!.streetTole,
                    ),
                    if (state.permanentAddress!.postalCode != null)
                      _buildInfoRow(
                        'Postal Code',
                        state.permanentAddress!.postalCode!,
                      ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                context,
                title: 'Temporary Address',
                stepIndex: 3,
                children: [
                  if (state.isSameAddress)
                    _buildInfoRow('Address', 'Same as Permanent Address')
                  else if (state.temporaryAddress != null) ...[
                    _buildInfoRow('Country', state.temporaryAddress!.country),
                    _buildInfoRow(
                      'State/Province',
                      state.temporaryAddress!.stateProvince,
                    ),
                    _buildInfoRow('District', state.temporaryAddress!.district),
                    _buildInfoRow(
                      'City/Municipality',
                      state.temporaryAddress!.cityMunicipality,
                    ),
                    _buildInfoRow(
                      'Ward Number',
                      state.temporaryAddress!.wardNumber,
                    ),
                    _buildInfoRow(
                      'Street/Tole',
                      state.temporaryAddress!.streetTole,
                    ),
                    if (state.temporaryAddress!.postalCode != null)
                      _buildInfoRow(
                        'Postal Code',
                        state.temporaryAddress!.postalCode!,
                      ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                context,
                title: 'Identification Document',
                stepIndex: 2,
                children: [
                  _buildInfoRow(
                    'Document Type',
                    state.documentType?.displayName ?? 'N/A',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildImageSection(
                context,
                title: 'Front ID Image',
                stepIndex: 2,
                imagePath: state.frontIdImage?.path,
              ),
              const SizedBox(height: 16),
              _buildImageSection(
                context,
                title: 'Back ID Image',
                stepIndex: 2,
                imagePath: state.backIdImage?.path,
              ),
              const SizedBox(height: 16),
              _buildImageSection(
                context,
                title: 'Selfie',
                stepIndex: 4,
                imagePath: state.selfieImage?.path,
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required int stepIndex,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withAlpha(25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () {
                    context.read<KycBloc>().add(GoToStepEvent(stepIndex));
                    onEditStep();
                  },
                  tooltip: 'Edit',
                ),
              ],
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildImageSection(
    BuildContext context, {
    required String title,
    required int stepIndex,
    required String? imagePath,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withAlpha(25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () {
                    context.read<KycBloc>().add(GoToStepEvent(stepIndex));
                    onEditStep();
                  },
                  tooltip: 'Edit',
                ),
              ],
            ),
            const Divider(),
            if (imagePath != null && File(imagePath).existsSync())
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(imagePath),
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              const Text('No image provided'),
          ],
        ),
      ),
    );
  }
}
