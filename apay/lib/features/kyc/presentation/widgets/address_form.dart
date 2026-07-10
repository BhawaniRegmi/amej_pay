import 'package:apay/features/kyc/domain/entities/address.dart';
import 'package:flutter/material.dart';

class AddressForm extends StatelessWidget {
  final String title;
  final Address? address;
  final ValueChanged<Address> onChanged;
  final String? errorText;
  final bool isRequired;

  const AddressForm({
    super.key,
    required this.title,
    this.address,
    required this.onChanged,
    this.errorText,
    this.isRequired = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: errorText != null
              ? theme.colorScheme.error
              : theme.colorScheme.outline.withOpacity(0.3),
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
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isRequired) ...[
                  const SizedBox(width: 4),
                  Text('*', style: TextStyle(color: theme.colorScheme.error)),
                ],
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: address?.country ?? '',
              decoration: InputDecoration(
                labelText: 'Country *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (v) => _updateAddress(country: v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: address?.stateProvince ?? '',
              decoration: InputDecoration(
                labelText: 'State / Province *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (v) => _updateAddress(stateProvince: v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: address?.district ?? '',
              decoration: InputDecoration(
                labelText: 'District *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (v) => _updateAddress(district: v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: address?.cityMunicipality ?? '',
              decoration: InputDecoration(
                labelText: 'City / Municipality *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (v) => _updateAddress(cityMunicipality: v),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: address?.wardNumber ?? '',
                    decoration: InputDecoration(
                      labelText: 'Ward Number *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (v) => _updateAddress(wardNumber: v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: address?.postalCode ?? '',
                    decoration: InputDecoration(
                      labelText: 'Postal Code',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (v) => _updateAddress(postalCode: v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: address?.streetTole ?? '',
              decoration: InputDecoration(
                labelText: 'Street / Tole *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (v) => _updateAddress(streetTole: v),
            ),
            if (errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                errorText!,
                style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _updateAddress({
    String? country,
    String? stateProvince,
    String? district,
    String? cityMunicipality,
    String? wardNumber,
    String? streetTole,
    String? postalCode,
  }) {
    final current =
        address ??
        const Address(
          country: '',
          stateProvince: '',
          district: '',
          cityMunicipality: '',
          wardNumber: '',
          streetTole: '',
        );
    onChanged(
      Address(
        country: country ?? current.country,
        stateProvince: stateProvince ?? current.stateProvince,
        district: district ?? current.district,
        cityMunicipality: cityMunicipality ?? current.cityMunicipality,
        wardNumber: wardNumber ?? current.wardNumber,
        streetTole: streetTole ?? current.streetTole,
        postalCode: postalCode ?? current.postalCode,
      ),
    );
  }
}



class AdressBloc extends ChangeNotifier {}
