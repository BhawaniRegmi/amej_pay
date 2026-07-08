import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_bloc.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_event.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_state.dart';
import 'package:apay/features/kyc/presentation/widgets/address_form.dart';

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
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
                'Address Information',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please provide your permanent and temporary addresses',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 20),
              AddressForm(
                title: 'Permanent Address',
                address: state.permanentAddress,
                onChanged: (address) {
                  context.read<KycBloc>().add(UpdatePermanentAddressEvent(address));
                  if (state.isSameAddress) {
                    context.read<KycBloc>().add(UpdateTemporaryAddressEvent(address));
                  }
                },
                errorText: state.validationErrors['permanentAddress'],
              ),
              const SizedBox(height: 20),
              Card(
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
                        children: [
                          Text(
                            'Temporary Address',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CheckboxListTile(
                        value: state.isSameAddress,
                        onChanged: (value) {
                          context.read<KycBloc>().add(ToggleSameAddressEvent(value ?? false));
                        },
                        title: const Text('Same as Permanent Address'),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      if (state.isSameAddress) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer.withAlpha(30),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Theme.of(context).colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Temporary address will be copied from permanent address',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (!state.isSameAddress) ...[
                const SizedBox(height: 16),
                AddressForm(
                  title: 'Temporary Address',
                  address: state.temporaryAddress,
                  onChanged: (address) {
                    context.read<KycBloc>().add(UpdateTemporaryAddressEvent(address));
                  },
                  errorText: state.validationErrors['temporaryAddress'],
                ),
              ],
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }
}