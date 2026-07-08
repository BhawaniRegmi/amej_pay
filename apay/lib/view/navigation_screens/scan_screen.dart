// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart'; // Add this to pubspec.yaml

// class VerifyIdentityScreen extends StatefulWidget {
//   VerifyIdentityScreen({super.key});

//   @override
//   State<VerifyIdentityScreen> createState() => _VerifyIdentityScreenState();
// }

// class _VerifyIdentityScreenState extends State<VerifyIdentityScreen> {
//   int currentStep = 1;
//   int selectedDocumentIndex = 0;

//   // Step 1: Personal Information Controllers
//   final TextEditingController fullNameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController dateOfBirthController = TextEditingController();
//   final TextEditingController addressController = TextEditingController();
//   final TextEditingController cityController = TextEditingController();
//   final TextEditingController postalCodeController = TextEditingController();
//   final TextEditingController ssnController = TextEditingController();

//   // Country code selection
//   String selectedCountryCode = '+1';
//   String selectedCountryFlag = '🇺🇸';

//   final List<Map<String, String>> countryCodes = [
//     {'code': '+1', 'country': 'USA', 'flag': '🇺🇸'},
//     {'code': '+44', 'country': 'UK', 'flag': '🇬🇧'},
//     {'code': '+91', 'country': 'India', 'flag': '🇮🇳'},
//     {'code': '+977', 'country': 'Nepal', 'flag': '🇳🇵'},
//     {'code': '+61', 'country': 'Australia', 'flag': '🇦🇺'},
//     {'code': '+49', 'country': 'Germany', 'flag': '🇩🇪'},
//     {'code': '+33', 'country': 'France', 'flag': '🇫🇷'},
//     {'code': '+81', 'country': 'Japan', 'flag': '🇯🇵'},
//     {'code': '+86', 'country': 'China', 'flag': '🇨🇳'},
//     {'code': '+55', 'country': 'Brazil', 'flag': '🇧🇷'},
//     {'code': '+52', 'country': 'Mexico', 'flag': '🇲🇽'},
//     {'code': '+7', 'country': 'Russia', 'flag': '🇷🇺'},
//     {'code': '+82', 'country': 'Korea', 'flag': '🇰🇷'},
//     {'code': '+92', 'country': 'Pakistan', 'flag': '🇵🇰'},
//     {'code': '+971', 'country': 'UAE', 'flag': '🇦🇪'},
//     {'code': '+966', 'country': 'Saudi Arabia', 'flag': '🇸🇦'},
//     {'code': '+20', 'country': 'Egypt', 'flag': '🇪🇬'},
//     {'code': '+27', 'country': 'South Africa', 'flag': '🇿🇦'},
//     {'code': '+234', 'country': 'Nigeria', 'flag': '🇳🇬'},
//   ];

//   // Step 2: Document Selection & Upload
//   final List<Map<String, dynamic>> documentTypes = [
//     {
//       "title": "Passport",
//       "subtitle": "Fastest verification",
//       "icon": Icons.badge_outlined,
//     },
//     {
//       "title": "National ID Card",
//       "subtitle": "Plastic card only",
//       "icon": Icons.credit_card_outlined,
//     },
//     {
//       "title": "Driver's License",
//       "subtitle": "Valid license",
//       "icon": Icons.directions_car_outlined,
//     },
//   ];

//   // Step 3: Selfie & Additional Info
//   bool isSelfieTaken = false;
//   bool termsAccepted = false;
//   bool isDocumentUploaded = false;

//   // Form keys for validation
//   final GlobalKey<FormState> personalInfoFormKey = GlobalKey<FormState>();

//   @override
//   void dispose() {
//     fullNameController.dispose();
//     emailController.dispose();
//     phoneController.dispose();
//     dateOfBirthController.dispose();
//     addressController.dispose();
//     cityController.dispose();
//     postalCodeController.dispose();
//     ssnController.dispose();
//     super.dispose();
//   }

//   // Calculate overall profile completion percentage
//   double getProfileCompletionPercentage() {
//     int totalFields = 0;
//     int filledFields = 0;

//     // Step 1: Personal Information (8 fields)
//     totalFields += 8;
//     if (fullNameController.text.trim().isNotEmpty) filledFields++;
//     if (emailController.text.trim().isNotEmpty) filledFields++;
//     if (phoneController.text.trim().isNotEmpty) filledFields++;
//     if (dateOfBirthController.text.trim().isNotEmpty) filledFields++;
//     if (addressController.text.trim().isNotEmpty) filledFields++;
//     if (cityController.text.trim().isNotEmpty) filledFields++;
//     if (postalCodeController.text.trim().isNotEmpty) filledFields++;
//     if (ssnController.text.trim().isNotEmpty) filledFields++;

//     // Step 2: Document (2 fields)
//     totalFields += 2;
//     if (selectedDocumentIndex != null) filledFields++;
//     if (isDocumentUploaded) filledFields++;

//     // Step 3: Selfie & Terms (2 fields)
//     totalFields += 2;
//     if (isSelfieTaken) filledFields++;
//     if (termsAccepted) filledFields++;

//     return totalFields > 0 ? (filledFields / totalFields) : 0.0;
//   }

//   // Get completion status for each section
//   Map<String, double> getSectionCompletion() {
//     int step1Total = 8;
//     int step1Filled = 0;
//     if (fullNameController.text.trim().isNotEmpty) step1Filled++;
//     if (emailController.text.trim().isNotEmpty) step1Filled++;
//     if (phoneController.text.trim().isNotEmpty) step1Filled++;
//     if (dateOfBirthController.text.trim().isNotEmpty) step1Filled++;
//     if (addressController.text.trim().isNotEmpty) step1Filled++;
//     if (cityController.text.trim().isNotEmpty) step1Filled++;
//     if (postalCodeController.text.trim().isNotEmpty) step1Filled++;
//     if (ssnController.text.trim().isNotEmpty) step1Filled++;

//     int step2Total = 2;
//     int step2Filled = 0;
//     if (selectedDocumentIndex != null) step2Filled++;
//     if (isDocumentUploaded) step2Filled++;

//     int step3Total = 2;
//     int step3Filled = 0;
//     if (isSelfieTaken) step3Filled++;
//     if (termsAccepted) step3Filled++;

//     return {
//       'personalInfo': step1Total > 0 ? step1Filled / step1Total : 0.0,
//       'document': step2Total > 0 ? step2Filled / step2Total : 0.0,
//       'selfie': step3Total > 0 ? step3Filled / step3Total : 0.0,
//     };
//   }

//   Future<void> _selectDate(BuildContext context) async {
//     DateTime? pickedDate = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now().subtract(
//         const Duration(days: 18 * 365),
//       ), // 18 years ago
//       firstDate: DateTime(1900),
//       lastDate: DateTime.now().subtract(
//         Duration(days: 18 * 365),
//       ), // Must be at least 18
//       helpText: 'Select Date of Birth',
//       cancelText: 'Cancel',
//       confirmText: 'OK',
//       fieldHintText: 'MM/DD/YYYY',
//       fieldLabelText: 'Date of Birth',
//       errorFormatText: 'Invalid date format',
//       errorInvalidText: 'Please enter a valid date',
//       builder: (context, child) {
//         return Theme(
//           data: Theme.of(context).copyWith(
//             colorScheme: ColorScheme.light(
//               primary: Theme.of(context).colorScheme.primary,
//               onPrimary: Colors.white,
//               onSurface: Theme.of(context).colorScheme.onSurface,
//             ),
//             textButtonTheme: TextButtonThemeData(
//               style: TextButton.styleFrom(
//                 foregroundColor: Theme.of(context).colorScheme.primary,
//               ),
//             ),
//           ),
//           child: child!,
//         );
//       },
//     );

//     if (pickedDate != null) {
//       // Check if user is at least 18 years old
//       final age = DateTime.now().difference(pickedDate).inDays ~/ 365;
//       if (age >= 18) {
//         setState(() {
//           dateOfBirthController.text = DateFormat(
//             'MM/dd/yyyy',
//           ).format(pickedDate);
//         });
//       } else {
//         // Show error if under 18
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('You must be at least 18 years old to register'),
//             backgroundColor: Colors.red,
//             duration: Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   void nextStep() {
//     if (currentStep == 1) {
//       // Validate personal information
//       if (personalInfoFormKey.currentState!.validate()) {
//         setState(() {
//           currentStep = 2;
//         });
//       }
//     } else if (currentStep == 2) {
//       // Validate document selection and upload
//       if (selectedDocumentIndex != null && isDocumentUploaded) {
//         setState(() {
//           currentStep = 3;
//         });
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text(
//               'Please select document type and upload your document',
//             ),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } else if (currentStep == 3) {
//       // Validate selfie and terms
//       if (isSelfieTaken && termsAccepted) {
//         submitVerification();
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Please take a selfie and accept terms to continue'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   void submitVerification() {
//     // Collect all data
//     final userData = {
//       'fullName': fullNameController.text,
//       'email': emailController.text,
//       'countryCode': selectedCountryCode,
//       'phoneNumber': phoneController.text,
//       'dateOfBirth': dateOfBirthController.text,
//       'address': addressController.text,
//       'city': cityController.text,
//       'postalCode': postalCodeController.text,
//       'ssn': ssnController.text,
//       'documentType': documentTypes[selectedDocumentIndex]['title'],
//       'selfieTaken': isSelfieTaken,
//     };

//     print('User Data: $userData');

//     // Submit verification data to backend
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Padding(
//             padding: EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.verified_user,
//                   color: Theme.of(context).colorScheme.primary,
//                   size: 64,
//                 ),
//                 SizedBox(height: 16),
//                 Text(
//                   'Verification Submitted!',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Theme.of(context).textTheme.titleMedium?.color,
//                   ),
//                 ),
//                 SizedBox(height: 8),
//                 Text(
//                   'We\'re reviewing your information.\nThis may take 2-3 minutes.',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Theme.of(context).textTheme.bodySmall?.color,
//                   ),
//                 ),
//                 SizedBox(height: 24),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       Navigator.pop(context);
//                       Navigator.pop(context);
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Theme.of(context).colorScheme.primary,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                     ),
//                     child: const Text(
//                       'Done',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   void previousStep() {
//     setState(() {
//       currentStep--;
//     });
//   }

//   // Email validation function
//   String? validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your email';
//     }

//     // Regular expression for email validation
//     final emailRegex = RegExp(
//       r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
//     );

//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email address';
//     }

//     // Check for common email domains
//     final validDomains = [
//       'gmail.com',
//       'yahoo.com',
//       'outlook.com',
//       'hotmail.com',
//       'icloud.com',
//     ];
//     final domain = value.split('@').last;

//     // Optional: Show warning for unusual domains but don't block
//     if (!validDomains.contains(domain) &&
//         !domain.contains('.edu') &&
//         !domain.contains('.gov')) {
//       // Just a warning, not an error
//       print('Unusual email domain: $domain');
//     }

//     return null;
//   }

//   // Phone number validation
//   String? validatePhoneNumber(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your phone number';
//     }

//     // Remove any non-digit characters
//     final cleanNumber = value.replaceAll(RegExp(r'\D'), '');

//     // Check minimum length based on country code
//     int minLength = 7;
//     if (selectedCountryCode == '+1') minLength = 10;
//     if (selectedCountryCode == '+44') minLength = 10;
//     if (selectedCountryCode == '+91') minLength = 10;
//     if (selectedCountryCode == '+61') minLength = 9;

//     if (cleanNumber.length < minLength) {
//       return 'Please enter a valid phone number (minimum $minLength digits)';
//     }

//     if (cleanNumber.length > 15) {
//       return 'Phone number is too long';
//     }

//     return null;
//   }

//   void _showCountryCodePicker() {
//     showModalBottomSheet(
//       context: context,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (BuildContext context) {
//         return Container(
//           height: MediaQuery.of(context).size.height * 0.6,
//           padding: EdgeInsets.all(16),
//           child: Column(
//             children: [
//               Container(
//                 width: 40,
//                 height: 4,
//                 margin: const EdgeInsets.only(bottom: 16),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[300],
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               ),
//               Text(
//                 'Select Country Code',
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: Theme.of(context).textTheme.bodyMedium?.color,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: countryCodes.length,
//                   itemBuilder: (context, index) {
//                     final country = countryCodes[index];
//                     return ListTile(
//                       leading: Text(
//                         country['flag']!,
//                         style: TextStyle(fontSize: 24),
//                       ),
//                       title: Text(
//                         country['country']!,
//                         style: TextStyle(fontWeight: FontWeight.w500),
//                       ),
//                       subtitle: Text(country['code']!),
//                       trailing: selectedCountryCode == country['code']
//                           ? Icon(
//                               Icons.check_circle,
//                               color: Theme.of(context).colorScheme.primary,
//                             )
//                           : null,
//                       onTap: () {
//                         setState(() {
//                           selectedCountryCode = country['code']!;
//                           selectedCountryFlag = country['flag']!;
//                         });
//                         Navigator.pop(context);
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final profileCompletion = getProfileCompletionPercentage();
//     final sectionCompletion = getSectionCompletion();
//     final int profilePercent = (profileCompletion * 100).toInt();

//     return Scaffold(
//       backgroundColor: Theme.of(context).colorScheme.surface,
//       bottomNavigationBar: Container(
//         padding: EdgeInsets.fromLTRB(20, 10, 20, 20),
//         child: Row(
//           children: [
//             if (currentStep > 1)
//               Expanded(
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     elevation: 2,
//                     shadowColor: Colors.grey.withOpacity(0.2),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       side: BorderSide(
//                         color: Theme.of(context).colorScheme.outlineVariant,
//                       ),
//                     ),
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                   ),
//                   onPressed: previousStep,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.arrow_back,
//                         color: Theme.of(context).textTheme.bodyMedium?.color,
//                         size: 18,
//                       ),
//                       SizedBox(width: 8),
//                       Text(
//                         "Back",
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: Theme.of(context).textTheme.bodyMedium?.color,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             if (currentStep > 1) SizedBox(width: 12),
//             Expanded(
//               flex: currentStep > 1 ? 2 : 1,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Theme.of(context).colorScheme.primary,
//                   elevation: 4,
//                   shadowColor: Colors.blue.withOpacity(0.25),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                 ),
//                 onPressed: nextStep,
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       currentStep == 3 ? "Submit Verification" : "Continue",
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     Icon(
//                       currentStep == 3
//                           ? Icons.check_circle
//                           : Icons.arrow_forward,
//                       color: Colors.white,
//                       size: 18,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               /// TOP BAR
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                 color: Colors.white,
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     IconButton(
//                       onPressed: () => Navigator.pop(context),
//                       padding: EdgeInsets.zero,
//                       constraints: BoxConstraints(),
//                       icon: Icon(
//                         Icons.arrow_back,
//                         color: Theme.of(context).textTheme.bodyMedium?.color,
//                         size: 22,
//                       ),
//                     ),
//                     Image.asset(
//                       'assets/images/logo.png',
//                       height: 28,
//                       fit: BoxFit.contain,
//                       errorBuilder: (context, error, stackTrace) => RichText(
//                         text: TextSpan(
//                           children: [
//                             TextSpan(
//                               text: "ä",
//                               style: TextStyle(
//                                 color: Colors.red,
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 22,
//                               ),
//                             ),
//                             TextSpan(
//                               text: "Pay",
//                               style: TextStyle(
//                                 color: Theme.of(context).colorScheme.primary,
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 22,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     IconButton(
//                       onPressed: () {},
//                       padding: EdgeInsets.zero,
//                       constraints: BoxConstraints(),
//                       icon: Icon(
//                         Icons.help_outline,
//                         color: Theme.of(context).textTheme.bodyMedium?.color,
//                         size: 22,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               Divider(height: 0.5, thickness: 0.5),

//               /// STEP SECTION
//               Container(
//                 color: Colors.white,
//                 padding: EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           "Step $currentStep of 3",
//                           style: TextStyle(
//                             fontWeight: FontWeight.w600,
//                             fontSize: 14,
//                             color: Theme.of(
//                               context,
//                             ).textTheme.bodyMedium?.color,
//                           ),
//                         ),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 10,
//                             vertical: 4,
//                           ),
//                           decoration: BoxDecoration(
//                             color: Color(0xFFEAF2FF),
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Text(
//                             "Profile: $profilePercent%",
//                             style: TextStyle(
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                               color: Theme.of(context).colorScheme.primary,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 10),

//                     /// Overall Profile Progress Bar
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         ClipRRect(
//                           borderRadius: BorderRadius.circular(16),
//                           child: LinearProgressIndicator(
//                             value: profileCompletion,
//                             minHeight: 8,
//                             backgroundColor: Theme.of(
//                               context,
//                             ).colorScheme.outlineVariant,
//                             valueColor: AlwaysStoppedAnimation(
//                               Theme.of(context).colorScheme.primary,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 24),

//                     /// Step Content
//                     currentStep == 1
//                         ? _buildPersonalInfoStep()
//                         : currentStep == 2
//                         ? _buildDocumentStep()
//                         : _buildSelfieStep(),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 12),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCompletionChip(String label, double percentage, IconData icon) {
//     final int percent = (percentage * 100).toInt();
//     Color chipColor;

//     if (percentage == 1.0) {
//       chipColor = Color(0xFF22C55E);
//     } else if (percentage > 0.5) {
//       chipColor = Theme.of(context).colorScheme.primary;
//     } else if (percentage > 0) {
//       chipColor = Color(0xFFF59E0B);
//     } else {
//       chipColor = Color(0xFF9CA3AF);
//     }

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: chipColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: chipColor.withOpacity(0.3), width: 1),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: chipColor),
//           const SizedBox(width: 6),
//           Text(
//             "$label: $percent%",
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: chipColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPersonalInfoStep() {
//     return Form(
//       key: personalInfoFormKey,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           /// ICON
//           Container(
//             height: 44,
//             width: 44,
//             decoration: BoxDecoration(
//               color: Color(0xFFEAF2FF),
//               borderRadius: BorderRadius.circular(22),
//             ),
//             child: Icon(
//               Icons.person_outline,
//               color: Theme.of(context).colorScheme.primary,
//               size: 24,
//             ),
//           ),

//           SizedBox(height: 24),

//           /// TITLE
//           Text(
//             "Tell us about yourself",
//             style: TextStyle(
//               fontSize: 30,
//               fontWeight: FontWeight.bold,
//               color: Theme.of(context).textTheme.titleMedium?.color,
//             ),
//           ),

//           SizedBox(height: 12),

//           /// DESCRIPTION
//           Text(
//             "We need your personal information to verify\nyour identity and secure your account.",
//             style: TextStyle(
//               height: 1.5,
//               fontSize: 14,
//               color: Theme.of(context).textTheme.bodySmall?.color,
//             ),
//           ),

//           SizedBox(height: 28),

//           /// FORM FIELDS
//           _buildTextField(
//             controller: fullNameController,
//             label: "Full Name",
//             hint: "Enter your full name",
//             icon: Icons.person,
//             onChanged: () => setState(() {}),
//             validator: (value) {
//               if (value == null || value.isEmpty) {
//                 return 'Please enter your full name';
//               }
//               if (value.length < 3) {
//                 return 'Name must be at least 3 characters';
//               }
//               if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
//                 return 'Name should only contain letters';
//               }
//               return null;
//             },
//           ),

//           SizedBox(height: 16),

//           _buildTextField(
//             controller: emailController,
//             label: "Email Address",
//             hint: "Enter you email address",
//             icon: Icons.email,
//             keyboardType: TextInputType.emailAddress,
//             onChanged: () => setState(() {}),
//             validator: validateEmail,
//           ),

//           SizedBox(height: 16),

//           /// Phone Number with Country Code
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 "Phone Number",
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF374151),
//                 ),
//               ),
//               SizedBox(height: 8),
//               Row(
//                 children: [
//                   /// Country Code Selector
//                   GestureDetector(
//                     onTap: _showCountryCodePicker,
//                     child: Container(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 14,
//                       ),
//                       decoration: BoxDecoration(
//                         border: Border.all(
//                           color: Theme.of(context).colorScheme.outlineVariant,
//                         ),
//                         borderRadius: BorderRadius.circular(12),
//                         color: Colors.white,
//                       ),
//                       child: Row(
//                         children: [
//                           Text(
//                             selectedCountryFlag,
//                             style: TextStyle(fontSize: 20),
//                           ),
//                           SizedBox(width: 4),
//                           Text(
//                             selectedCountryCode,
//                             style: TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w500,
//                               color: Theme.of(
//                                 context,
//                               ).textTheme.bodyMedium?.color,
//                             ),
//                           ),
//                           Icon(
//                             Icons.arrow_drop_down,
//                             color: Theme.of(context).textTheme.bodySmall?.color,
//                             size: 20,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: TextFormField(
//                       controller: phoneController,
//                       keyboardType: TextInputType.phone,
//                       onChanged: (value) => setState(() {}),
//                       decoration: InputDecoration(
//                         hintText: "Enter your phone number",
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(
//                             color: Theme.of(context).colorScheme.outlineVariant,
//                           ),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(
//                             color: Theme.of(context).colorScheme.outlineVariant,
//                           ),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(
//                             color: Theme.of(context).colorScheme.primary,
//                             width: 2,
//                           ),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 14,
//                         ),
//                       ),
//                       validator: validatePhoneNumber,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),

//           const SizedBox(height: 16),

//           /// Date of Birth with Calendar
//           _buildDateField(
//             controller: dateOfBirthController,
//             label: "Date of Birth",
//             hint: "MM/DD/YYYY",
//             icon: Icons.cake,
//             onTap: () => _selectDate(context),
//             validator: (value) {
//               if (value == null || value.isEmpty) {
//                 return 'Please enter your date of birth';
//               }
//               try {
//                 final date = DateFormat('MM/dd/yyyy').parse(value);
//                 final age = DateTime.now().difference(date).inDays ~/ 365;
//                 if (age < 18) {
//                   return 'You must be at least 18 years old';
//                 }
//                 if (age > 120) {
//                   return 'Please enter a valid date';
//                 }
//               } catch (e) {
//                 return 'Invalid date format';
//               }
//               return null;
//             },
//           ),

//           const SizedBox(height: 16),

//           Row(
//             children: [
//               Expanded(
//                 child: _buildTextField(
//                   controller: ssnController,
//                   label: "SSN (Last 4 digits)",
//                   hint: "Enter last 4 digits of SSN",
//                   icon: Icons.security,
//                   keyboardType: TextInputType.number,
//                   maxLength: 4,
//                   onChanged: () => setState(() {}),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Required';
//                     }
//                     if (value.length != 4) {
//                       return 'Enter 4 digits';
//                     }
//                     if (!RegExp(r'^\d+$').hasMatch(value)) {
//                       return 'Only numbers allowed';
//                     }
//                     return null;
//                   },
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 16),

//           _buildTextField(
//             controller: addressController,
//             label: "Street Address",
