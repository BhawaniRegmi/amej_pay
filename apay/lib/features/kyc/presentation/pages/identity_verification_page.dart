import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_event.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_state.dart';
import 'package:apay/features/kyc/presentation/widgets/document_type_selector.dart';
import 'package:apay/features/kyc/presentation/widgets/image_picker_card.dart';
import 'package:apay/features/kyc/domain/entities/image_data.dart';
import 'package:apay/features/kyc/domain/entities/document_type.dart';

class IdentityVerificationPage extends StatelessWidget {
  const IdentityVerificationPage({super.key});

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
                'Identity Verification',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please select and upload your identification document',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 20),
              DocumentTypeSelector(
                selectedType: state.documentType,
                onChanged: (DocumentType type) {
                  context.read<KycBloc>().add(SelectDocumentTypeEvent(type));
                },
                errorText: state.validationErrors['documentType'],
              ),
              const SizedBox(height: 24),
              ImagePickerCard(
                title: 'Front Side of ID',
                imagePath: state.frontIdImage?.path,
                onCameraPressed: () => _pickImage(context, true),
                onGalleryPressed: () => _pickImage(context, false),
                onDeletePressed: () {
                  context.read<KycBloc>().add(DeleteFrontIdImageEvent());
                },
                errorText: state.validationErrors['frontIdImage'],
              ),
              const SizedBox(height: 16),
              ImagePickerCard(
                title: 'Back Side of ID',
                imagePath: state.backIdImage?.path,
                onCameraPressed: () => _pickImage(context, false, isFront: false),
                onGalleryPressed: () => _pickImage(context, false, isFront: false),
                onDeletePressed: () {
                  context.read<KycBloc>().add(DeleteBackIdImageEvent());
                },
                errorText: state.validationErrors['backIdImage'],
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }


  Future<void> _pickImage(BuildContext context, bool fromCamera, {bool isFront = true}) async {
    final pickerFunc = fromCamera ? pickImageFromCamera : pickImageFromGallery;
    final path = await pickerFunc();
    if (path != null && context.mounted) {
      final imageData = ImageData(path: path, capturedAt: DateTime.now());
      if (isFront) {
        context.read<KycBloc>().add(PickFrontIdImageEvent(imageData));
      } else {
        context.read<KycBloc>().add(PickBackIdImageEvent(imageData));
      }
    }
  }
}








