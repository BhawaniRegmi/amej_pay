import 'package:apay/service/api_service.dart';
import 'package:apay/view/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RequestsScreen extends StatefulWidget {
 RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  late ApiService _apiService;
  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _errorMessage;
  
  // Form controllers
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _toEmailController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
 Color get primaryBlue => Theme.of(context).colorScheme.primary;
 Color get darkBlue => Theme.of(context).colorScheme.primary;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _fetchRequests();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _toEmailController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  // Fetch all requests
  Future<void> _fetchRequests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getRequests();
      setState(() {
        _requests = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
      _showSnackBar('Failed to load requests: ${e.toString()}');
    }
  }

  // Send new request
  Future<void> _sendRequest() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSending = true;
      });

      try {
        final response = await _apiService.sendRequest(
          amount: double.parse(_amountController.text),
          to: _toEmailController.text.trim(),
          remarks: _remarksController.text.trim(),
          date: DateTime.now().toIso8601String(),
        );

        _showSnackBar(response['message'] ?? 'Request sent successfully!', isError: false);
        
        // Clear form
        _amountController.clear();
        _toEmailController.clear();
        _remarksController.clear();
        
        // Refresh requests list
        await _fetchRequests();
        
        // Close dialog
        Navigator.pop(context);
      } catch (e) {
        _showSnackBar('Failed to send request: ${e.toString()}');
      } finally {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  // Show send request dialog
  void _showSendRequestDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
 title: Text(
              'Send Money Request',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Amount Field
                      Text(
                        'Amount',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontSize: 14,
                        ),
                      ),
 SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
 border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                        ),
                        child: TextFormField(
                          controller: _amountController,
 decoration: InputDecoration(
                            hintText: 'Enter amount',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            prefixIcon: Icon(Icons.attach_money, color: Theme.of(context).textTheme.bodySmall?.color, size: 20),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter amount';
                            }
                            final amount = double.tryParse(value);
                            if (amount == null || amount <= 0) {
                              return 'Please enter a valid amount';
                            }
                            return null;
                          },
                        ),
                      ),
                      
 SizedBox(height: 16),
                      
                      // To Email Field
                      Text(
                        'Recipient Email',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontSize: 14,
                        ),
                      ),
 SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
 border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                        ),
                        child: TextFormField(
                          controller: _toEmailController,
 decoration: InputDecoration(
                            hintText: 'Enter recipient email',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            prefixIcon: Icon(Icons.email, color: Theme.of(context).textTheme.bodySmall?.color, size: 20),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter recipient email';
                            }
                            if (!value.contains('@') || !value.contains('.')) {
                              return 'Please enter a valid email address';
                            }
                            return null;
                          },
                        ),
                      ),
                      
 SizedBox(height: 16),
                      
                      // Remarks Field
                      Text(
                        'Remarks (Optional)',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontSize: 14,
                        ),
                      ),
 SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
 border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                        ),
                        child: TextFormField(
                          controller: _remarksController,
 decoration: InputDecoration(
                            hintText: 'Enter remarks',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            prefixIcon: Icon(Icons.comment, color: Theme.of(context).textTheme.bodySmall?.color, size: 20),
                          ),
                          maxLines: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: _isSending ? null : _sendRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isSending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Send Request'),
              ),
            ],
          );
        },
      ),
    );
  }

  // Get status color
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'initiated':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get status icon
  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'initiated':
        return Icons.pending;
      case 'completed':
        return Icons.check_circle;
      case 'failed':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  // Format date
  String _formatDate(String dateString) {
    try {
      final DateTime date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inDays > 0) {
        return DateFormat('MMM dd, yyyy').format(date);
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hours ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minutes ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return dateString;
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<bool> _onWillPop() async {
//     Navigator.pushReplacement(
//       context,
//  MaterialPageRoute(builder: (context) => HomeScreen()),
//     );
    Navigator.pop(context);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              // App Bar
              Container(
                color: Colors.white,
 padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
 icon: Icon(
                        Icons.arrow_back,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                        size: 22,
                      ),
                      onPressed: _onWillPop,
                    ),
                    Text(
                      "Money Requests",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                    Container(
                      width: 48,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              
        
              SizedBox(height:12),
              // Content
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: Colors.red,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.red),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _fetchRequests,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : _requests.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.inbox,
                                      size: 64,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'No requests found',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: _requests.length,
                                itemBuilder: (context, index) {
                                  final request = _requests[index];
                                  return _buildRequestCard(request);
                                },
                              ),
              ),

                    // Send Request Button
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _showSendRequestDialog,
                    icon: Icon(Icons.send, color: Colors.white),
                    label: const Text(
                      'Send Money Request',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 10,)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    final amount = request['amount'] ?? 0;
    final remarks = request['remarks'] ?? '';
    final date = request['date'] ?? '';
    final status = request['status'] ?? 'pending';
    final author = request['author'] ?? {};
    final fullName = author['full_name'] ?? 'Unknown User';
    final email = author['email'] ?? '';
    final image = author['image'] ?? '';
    
    return Container(
 margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
 padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with user info
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 24,
                  backgroundImage: image.isNotEmpty
                      ? NetworkImage(image)
                      : const NetworkImage('https://images.unsplash.com/photo-1500648767791-00dcc994a43e') as ImageProvider,
                  onBackgroundImageError: (_, __) {},
                ),
 SizedBox(width: 12),
                // User info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
 style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
 SizedBox(height: 2),
                      Text(
                        email,
 style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getStatusIcon(status),
                        size: 14,
                        color: _getStatusColor(status),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(status),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
 SizedBox(height: 16),
            
            // Amount
            Container(
 padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Amount:',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  Text(
                    '\$${amount.toStringAsFixed(2)}',
 style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            
 SizedBox(height: 12),
            
            // Remarks if exists
            if (remarks.isNotEmpty) ...[
              Text(
                'Remarks:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
 SizedBox(height: 4),
              Text(
                remarks,
 style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
 SizedBox(height: 8),
            ],
            
            // Date
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
 SizedBox(width: 4),
                Text(
                  _formatDate(date),
 style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
