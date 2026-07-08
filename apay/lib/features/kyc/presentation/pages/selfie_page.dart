import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_event.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_state.dart';
import 'package:apay/features/kyc/presentation/widgets/image_picker_card.dart';
import 'package:apay/features/kyc/presentation/widgets/selfie_guideline_card.dart';
import 'package:apay/features/kyc/domain/entities/image_data.dart';

class SelfiePage extends StatelessWidget {
  const SelfiePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KycBloc, KycState>(
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selfie Verification',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please provide a recent photo of yourself for verification',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 20),
              const SelfieGuidelineCard(),
              const SizedBox(height: 20),
              ImagePickerCard(
                title: 'Selfie Photo',
                imagePath: state.selfieImage?.path,
                onCameraPressed: () => _pickSelfie(context, true),
                onGalleryPressed: () => _pickSelfie(context, false),
                onDeletePressed: () {
                  context.read<KycBloc>().add(DeleteSelfieImageEvent());
                },
                errorText: state.validationErrors['selfieImage'],
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickSelfie(BuildContext context, bool fromCamera) async {
    final pickerFunc = fromCamera ? pickImageFromCamera : pickImageFromGallery;
    final path = await pickerFunc();
    if (path != null && context.mounted) {
      final imageData = ImageData(path: path, capturedAt: DateTime.now());
      context.read<KycBloc>().add(PickSelfieImageEvent(imageData));
    }
  }
}