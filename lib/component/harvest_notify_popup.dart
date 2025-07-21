import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../firebase/firestore_service.dart';
import '../models/harvestNotification.dart';
import '../models/user.dart';
import '../notification_service.dart';
import '../util/util.dart';

class HarvestNotifyPopUp extends StatefulWidget {
  final HarvestNotificationModel notification;
  final VoidCallback? onActionTap;
  final VoidCallback? onRemove;

  const HarvestNotifyPopUp({
    Key? key,
    required this.notification,
    this.onActionTap,
    this.onRemove,
  }) : super(key: key);

  @override
  State<HarvestNotifyPopUp> createState() => _HarvestNotifyPopUpState();
}

class _HarvestNotifyPopUpState extends State<HarvestNotifyPopUp> with SingleTickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();
  UserModel? _farmerData;
  bool _isLoading = true;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  List<HarvestNotificationModel> notifications = [];

  @override
  void initState() {
    super.initState();
    _loadFarmerData();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadFarmerData() async {
    try {
      final userData = await _firestoreService.getUser(widget.notification.farmerId);

      if (mounted) {
        setState(() {
          _farmerData = userData;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _removeNotification() async {
    try {
      // Update the isActive field to false in Firestore
      await _firestoreService.updateHarvestNotificationStatus(
        widget.notification.id,
        {'isActive': false},
      );

      // Close the dialogs and trigger the onRemove callback if it exists
      Navigator.of(context).pop(); // Close warning dialog
      Navigator.of(context).pop(); // Close main popup
      widget.onRemove?.call();

      // Optional: Show a success message
      NotificationService.showLocalNotification(
        title: 'Harvest Notification Removed',
        body: 'Your harvest notification has been removed successfully',
      );
    } catch (e) {
      // Show error message if something goes wrong
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error removing notification: ${e.toString()}')),
      );
    }
  }

  void _showRemoveWarning() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return ScaleTransition(
          scale: _scaleAnimation,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            contentPadding: EdgeInsets.zero,
            content: Container(
              width: 320,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.red[50]!,
                    Colors.orange[50]!,
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Warning Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red[200],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.red[700],
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Remove Request?',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Warning Content
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red[200]!,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.orange[600],
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'This action will permanently remove the harvest notification from your list.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black87,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Are you sure you want to continue?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Action Buttons
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(color: Colors.grey[300]!),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _removeNotification,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red[600],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.delete_outline, size: 16),
                                SizedBox(width: 6),
                                Text(
                                  'Remove',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                  maxWidth: 420,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFarmerSection(),
                            const SizedBox(height: 20),
                            _buildReferenceSection(),
                            const SizedBox(height: 20),
                            _buildLocationSection(),
                            const SizedBox(height: 20),
                            _buildProductsSection(),
                            const SizedBox(height: 20),
                            _buildStatusSection(),
                            const SizedBox(height: 20),
                            _buildPriceSection(),
                            const SizedBox(height: 20),
                            _buildTimestampSection(),
                            if (widget.notification.notes?.isNotEmpty == true) ...[
                              const SizedBox(height: 20),
                              _buildNotesSection(),
                            ],
                          ],
                        ),
                      ),
                    ),
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 16, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.green[50]!,
            Colors.green[100]!,
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.agriculture,
              size: 20,
              color: Colors.green[700],
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Harvest Request',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          _buildStatusBadge(),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.close,
                size: 14,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFarmerSection() {
    return _buildSection(
      title: 'Farmer Information',
      icon: Icons.person,
      iconColor: Colors.blue[400]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
            'Name',
            _isLoading ? 'Loading...' : _farmerData?.name ?? 'Unknown Farmer',
          ),
          const SizedBox(height: 8),
          // _buildInfoRow(
          //   'Farmer ID',
          //   widget.notification.farmerId.isNotEmpty
          //       ? widget.notification.farmerId
          //       : 'Not available',
          // ),
        ],
      ),
    );
  }

  Widget _buildReferenceSection() {
    return _buildSection(
      title: 'Reference Information',
      icon: Icons.confirmation_number,
      iconColor: Colors.purple[400]!,
      child: _buildInfoRow(
        'Reference Number',
        widget.notification.referenceNumber.isNotEmpty
            ? widget.notification.referenceNumber
            : "Not Allocated yet",
      ),
    );
  }

  Widget _buildLocationSection() {
    return _buildSection(
      title: 'Pickup Location',
      icon: Icons.location_on,
      iconColor: Colors.red[400]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.notification.pickupLocation.displayLocation,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          if (widget.notification.pickupLocation.isDefault == true)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Default Address',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductsSection() {
    return _buildSection(
      title: 'Products (${widget.notification.products.length})',
      icon: Icons.inventory_2,
      iconColor: Colors.orange[400]!,
      child: Column(
        children: [
          if (widget.notification.products.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text(
                  'No products added',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          else ...[
            ...widget.notification.products.asMap().entries.map((entry) {
              final index = entry.key;
              final product = entry.value;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[700],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            product.productName.isNotEmpty
                                ? product.productName
                                : 'Unnamed Product',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoRow(
                            'Amount',
                            '${product.amount.toStringAsFixed(1)} kg',
                          ),
                        ),
                        if (product.price != null)
                          Expanded(
                            child: _buildInfoRow(
                              'Unit Price',
                              'Rs. ${product.price!.toStringAsFixed(2)}',
                            ),
                          ),
                      ],
                    ),
                    if (product.productTotal != null) ...[
                      const SizedBox(height: 4),
                      _buildInfoRow(
                        'Total',
                        'Rs. ${product.productTotal!.toStringAsFixed(2)}',
                        valueColor: Colors.green[700]!,
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),

            // Total Summary
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total Amount',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.notification.totalAmount.toStringAsFixed(1)} kg',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    return _buildSection(
      title: 'Status Information',
      icon: Icons.info_outline,
      iconColor: Colors.blue[400]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
            'Current Status',
            widget.notification.status.isNotEmpty
                ? widget.notification.status
                : 'Unknown',
            valueColor: _getStatusColor(widget.notification.status),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildInfoRow(
                  'Active',
                  widget.notification.isActive ? 'Yes' : 'No',
                  valueColor: widget.notification.isActive
                      ? Colors.green[700]!
                      : Colors.red[700]!,
                ),
              ),
              Expanded(
                child: _buildInfoRow(
                  'Complete',
                  widget.notification.isComplete ? 'Yes' : 'No',
                  valueColor: widget.notification.isComplete
                      ? Colors.green[700]!
                      : Colors.orange[700]!,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return _buildSection(
      title: 'Price Information',
      icon: Icons.attach_money,
      iconColor: Colors.green[400]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // _buildInfoRow(
          //   'Unit Price',
          //   widget.notification.price == 0.0
          //       ? "Not Allocated yet"
          //       : 'Rs. ${widget.notification.price.toStringAsFixed(2)}',
          // ),
          // const SizedBox(height: 8),
          _buildInfoRow(
            'Total Price',
            widget.notification.totalPrice == null || widget.notification.totalPrice == 0.0
                ? "Not Calculated yet"
                : 'Rs. ${widget.notification.totalPrice!.toStringAsFixed(2)}',
            valueColor: Colors.green[700]!,
          ),
        ],
      ),
    );
  }

  Widget _buildTimestampSection() {
    return _buildSection(
      title: 'Timeline',
      icon: Icons.schedule,
      iconColor: Colors.indigo[400]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
            'Created',
            widget.notification.formattedCreatedAt,
          ),
          const SizedBox(height: 8),
          if (widget.notification.approvedAt != null)
            _buildInfoRow(
              'Approved',
              widget.notification.formattedApprovedAt,
            ),
          if (widget.notification.approvedAt != null)
            const SizedBox(height: 8),
          if (widget.notification.updatedAt != null)
            _buildInfoRow(
              'Last Updated',
              widget.notification.formattedUpdatedAt,
            ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return _buildSection(
      title: 'Notes',
      icon: Icons.note_alt,
      iconColor: Colors.purple[400]!,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.purple[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.purple[200]!),
        ),
        child: Text(
          widget.notification.notes!,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: iconColor,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'picked':
        return Colors.green[700]!;
      case 'approved':
        return Colors.blue[700]!;
      case 'pending':
        return Colors.orange[700]!;
      case 'on the way':
        return Colors.indigo[700]!;
      case 'driver allocated':
        return Colors.purple[700]!;
      case 'paid':
        return Colors.teal[700]!;
      case 'cancelled':
        return Colors.red[700]!;
      default:
        return Colors.grey[700]!;
    }
  }

  Widget _buildStatusBadge() {
    Color color = _getStatusColor(widget.notification.status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        widget.notification.status.isNotEmpty
            ? widget.notification.status
            : 'Unknown',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          // Remove Button - Shown only if status is not "paid", "on the way", or "completed"
          if (widget.notification.status != 'paid' &&
              widget.notification.status != 'On the Way' &&
              widget.notification.status != 'completed') ...[
            Expanded(
              child: TextButton(
                onPressed: _showRemoveWarning,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.red[50],
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Remove',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.red[700],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          // Close Button - Always shown
          Expanded(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              child: Text(
                'Close',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ),
          // Action Button - Shown when onActionTap is not null
          if (widget.onActionTap != null) ...[
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: widget.onActionTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Take Action',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}