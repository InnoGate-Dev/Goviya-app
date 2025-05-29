// import 'package:flutter/material.dart';
//
// class ReportProblemScreen extends StatefulWidget {
//   const ReportProblemScreen({Key? key}) : super(key: key);
//
//   @override
//   State<ReportProblemScreen> createState() => _ReportProblemScreenState();
// }
//
// class _ReportProblemScreenState extends State<ReportProblemScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _subjectController = TextEditingController();
//   final _descriptionController = TextEditingController();
//
//   String _selectedPriority = 'Medium';
//   String _selectedCategory = 'Bug Report';
//   bool _isSubmitting = false;
//
//   final List<String> _priorities = ['Low', 'Medium', 'High', 'Critical'];
//   final List<String> _categories = [
//     'Bug Report',
//     'Feature Request',
//     'Performance Issue',
//     'Account Problem',
//     'Payment Issue',
//     'Other'
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAF9),
//       appBar: AppBar(
//         title: const Text(
//           'Report Problem',
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             color: Colors.white,
//           ),
//         ),
//         backgroundColor: const Color(0xFF5C8D69),
//         elevation: 0,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             // Header Section
//             Container(
//               width: double.infinity,
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [Color(0xFF5C8D69), Color(0xFF4A7C59)],
//                 ),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'We\'re here to help',
//                       style: TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Tell us about the issue you\'re experiencing and we\'ll get back to you as soon as possible.',
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: Colors.white.withOpacity(0.9),
//                         height: 1.4,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             // Form Section
//             Padding(
//               padding: const EdgeInsets.all(20),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Quick Report Buttons
//                     _buildQuickReportSection(),
//                     const SizedBox(height: 32),
//
//                     // Form Fields
//                     _buildFormCard(),
//                     const SizedBox(height: 24),
//
//                     // Submit Button
//                     _buildSubmitButton(),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildQuickReportSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Quick Report',
//           style: TextStyle(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF2D3748),
//           ),
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: _buildQuickReportButton(
//                 'App Crashed',
//                 Icons.error_outline,
//                 const Color(0xFFE53E3E),
//                     () => _fillQuickReport('App Crashed', 'The app unexpectedly closed/crashed.'),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: _buildQuickReportButton(
//                 'Login Issue',
//                 Icons.login,
//                 const Color(0xFFD69E2E),
//                     () => _fillQuickReport('Login Problem', 'I\'m having trouble logging into my account.'),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: _buildQuickReportButton(
//                 'Slow Performance',
//                 Icons.speed,
//                 const Color(0xFF3182CE),
//                     () => _fillQuickReport('Performance Issue', 'The app is running slowly or freezing.'),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: _buildQuickReportButton(
//                 'Feature Not Working',
//                 Icons.build_outlined,
//                 const Color(0xFF805AD5),
//                     () => _fillQuickReport('Feature Issue', 'A specific feature is not working as expected.'),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
//
//   Widget _buildQuickReportButton(String text, IconData icon, Color color, VoidCallback onTap) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.2)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: onTap,
//           borderRadius: BorderRadius.circular(12),
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 Icon(icon, color: color, size: 24),
//                 const SizedBox(height: 8),
//                 Text(
//                   text,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: color,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFormCard() {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Problem Details',
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF2D3748),
//             ),
//           ),
//           const SizedBox(height: 20),
//
//           // Name Field
//           _buildTextField(
//             controller: _nameController,
//             label: 'Your Name',
//             hint: 'Enter your full name',
//             validator: (value) {
//               if (value?.isEmpty ?? true) {
//                 return 'Please enter your name';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 16),
//
//           // Email Field
//           _buildTextField(
//             controller: _emailController,
//             label: 'Email Address',
//             hint: 'your.email@example.com',
//             keyboardType: TextInputType.emailAddress,
//             validator: (value) {
//               if (value?.isEmpty ?? true) {
//                 return 'Please enter your email';
//               }
//               if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
//                 return 'Please enter a valid email';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 16),
//
//           // Category and Priority Row
//           Row(
//             children: [
//               Expanded(
//                 child: _buildDropdownField(
//                   label: 'Category',
//                   value: _selectedCategory,
//                   items: _categories,
//                   onChanged: (value) => setState(() => _selectedCategory = value!),
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildDropdownField(
//                   label: 'Priority',
//                   value: _selectedPriority,
//                   items: _priorities,

//                   onChanged: (value) => setState(() => _selectedPriority = value!),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//
//           // Subject Field
//           _buildTextField(
//             controller: _subjectController,
//             label: 'Subject',
//             hint: 'Brief description of the problem',
//             validator: (value) {
//               if (value?.isEmpty ?? true) {
//                 return 'Please enter a subject';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 16),
//
//           // Description Field
//           _buildTextField(
//             controller: _descriptionController,
//             label: 'Description',
//             hint: 'Please provide detailed information about the problem...',
//             maxLines: 5,
//             validator: (value) {
//               if (value?.isEmpty ?? true) {
//                 return 'Please describe the problem';
//               }
//               if (value!.length < 10) {
//                 return 'Please provide more details (at least 10 characters)';
//               }
//               return null;
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   // Widget _buildTextField({
//   //   required TextEditingController controller,
//   //   required String label,
//   //   required String hint,
//   //   int maxLines = 1,
//   //   TextInputType keyboardType = TextInputType.text,
//   //   String? Function(String?)? validator,
//   // }) {
//   //   return Column(
//   //     crossAxisAlignment: CrossAxisAlignment.start,
//   //     children: [
//   //     Text(
//   //     label,
//   //     style: const TextStyle(
//   //       fontSize: 16,
//   //       fontWeight: FontWeight.w600,
//   //       color: Color(0xFF2D3748),
//   //     ),
//   //   ),
//   //   const Size