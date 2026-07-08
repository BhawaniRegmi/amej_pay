import 'package:flutter/material.dart';

class VerifyIdentityScreen extends StatefulWidget {
  VerifyIdentityScreen({super.key});

  @override
  State<VerifyIdentityScreen> createState() => _VerifyIdentityScreenState();
}

class _VerifyIdentityScreenState extends State<VerifyIdentityScreen> {
  int selectedIndex = 0;

  final List<Map<String, dynamic>> documentTypes = [
    {
      "title": "Passport",
      "subtitle": "Fastest verification",
      "icon": Icons.badge_outlined,
    },
    {
      "title": "National ID Card",
      "subtitle": "Plastic card only",
      "icon": Icons.credit_card_outlined,
    },
    {
      "title": "Driver's License",
      "subtitle": "Valid license",
      "icon": Icons.directions_car_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              elevation: 6,
              shadowColor: Colors.blue.withOpacity(0.35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () {},
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Continue to Selfie",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// TOP BAR
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      Icons.arrow_back,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "ä",
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 34,
                            ),
                          ),
                          TextSpan(
                            text: "Pay",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 34,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.help_outline,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ],
                ),
              ),

              Divider(height: 1),

              /// STEP SECTION
              Container(
                color: Colors.white,
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Step 2 of 3",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.color,
                          ),
                        ),
                        Text(
                          "Identity Document",
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: 0.67,
                        minHeight: 6,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.outlineVariant,
                        valueColor: AlwaysStoppedAnimation(
                          Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    SizedBox(height: 36),

                    /// ICON
                    Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        color: Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Icon(
                        Icons.badge,
                        color: Theme.of(context).colorScheme.primary,
                        size: 28,
                      ),
                    ),

                    SizedBox(height: 28),

                    /// TITLE
                    Text(
                      "Verify your identity",
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.titleMedium?.color,
                      ),
                    ),

                    SizedBox(height: 16),

                    /// DESCRIPTION
                    Text(
                      "To protect your account and comply with\nfinancial regulations, we need to verify your\nidentity with a valid government-issued\ndocument.",
                      style: TextStyle(
                        height: 1.6,
                        fontSize: 16,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// SECURITY BOX
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9F8EE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lock, color: Color(0xFF0E9F6E), size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Your data is encrypted and stored securely.",
                              style: TextStyle(
                                color: Color(0xFF0E9F6E),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 8),

              /// DOCUMENT TYPE
              Container(
                color: Colors.white,
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Select document type",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.titleMedium?.color,
                      ),
                    ),
                    SizedBox(height: 20),

                    ...List.generate(
                      documentTypes.length,
                      (index) => GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                        child: Container(
                          margin: EdgeInsets.only(bottom: 16),
                          padding: EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selectedIndex == index
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(
                                      context,
                                    ).colorScheme.outlineVariant,
                              width: selectedIndex == index ? 1.6 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: 48,
                                width: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Icon(
                                  documentTypes[index]["icon"],
                                  color: const Color(0xFF4B5563),
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      documentTypes[index]["title"],
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(
                                          context,
                                        ).textTheme.titleMedium?.color,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      documentTypes[index]["subtitle"],
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.color,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Radio<int>(
                                value: index,
                                groupValue: selectedIndex,
                                activeColor: Theme.of(
                                  context,
                                ).colorScheme.primary,
                                onChanged: (value) {
                                  setState(() {
                                    selectedIndex = value!;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 8),

              /// UPLOAD SECTION
              Container(
                color: Colors.white,
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Upload document",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.titleMedium?.color,
                      ),
                    ),
                    SizedBox(height: 20),

                    /// PHOTO BOX
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 42),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                          width: 1.5,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 64,
                            width: 64,
                            decoration: BoxDecoration(
                              color: Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(32),
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              color: Theme.of(context).colorScheme.primary,
                              size: 30,
                            ),
                          ),
                          SizedBox(height: 20),
                          Text(
                            "Take a photo",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: Theme.of(
                                context,
                              ).textTheme.titleMedium?.color,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            "Make sure all corners are visible\nand text is clear",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall?.color,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 28),

                    /// REQUIREMENTS
                    Text(
                      "Photo requirements",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.titleMedium?.color,
                      ),
                    ),
                    const SizedBox(height: 18),

                    buildRequirement("Good lighting, no glare or reflections"),
                    buildRequirement("Document fills the frame completely"),
                    buildRequirement("Original document, no photocopies"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildRequirement(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          const Icon(Icons.check, color: Color(0xFF22C55E), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF4B5563), fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
