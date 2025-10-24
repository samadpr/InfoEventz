import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info_eventz/models/guest_model.dart';
import 'package:info_eventz/services/AuthService.dart';
import 'package:info_eventz/services/api_service.dart';
import 'package:info_eventz/services/guest_service.dart';
import 'package:info_eventz/utils/theme.dart';

class GuestDetailsPage extends ConsumerStatefulWidget {
  final GuestModel guest;

  const GuestDetailsPage({super.key, required this.guest});

  @override
  ConsumerState<GuestDetailsPage> createState() => _GuestDetailsPageState();
}

class _GuestDetailsPageState extends ConsumerState<GuestDetailsPage> {
  late GuestModel currentGuest;
  bool isProcessing = false;
  Uint8List? headshotImageBytes;
  bool isLoadingImage = true;

  @override
  void initState() {
    super.initState();
    currentGuest = widget.guest;
    _loadHeadshotImage();
  }

  Future<void> _loadHeadshotImage() async {
    if (currentGuest.headshot.isNotEmpty) {
      try {
        final imageBytes = await ApiService().getHeadshotImage(currentGuest.headshot);
        if (mounted && imageBytes != null) {
          setState(() {
            headshotImageBytes = Uint8List.fromList(imageBytes);
            isLoadingImage = false;
          });
        }
      } catch (e) {
        print('Failed to load headshot: $e');
        if (mounted) {
          setState(() {
            isLoadingImage = false;
          });
        }
      }
    } else {
      setState(() {
        isLoadingImage = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guest Details'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildProfileSection(),
            const SizedBox(height: 24),
            _buildInfoCard(),
            const SizedBox(height: 16),
            _buildStatusCard(),
            const SizedBox(height: 24),
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Column(
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.primaryColor.withOpacity(0.1),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.3),
              width: 3,
            ),
          ),
          child: ClipOval(
            child: isLoadingImage
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  )
                : headshotImageBytes != null
                    ? Image.memory(
                        headshotImageBytes!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildDefaultAvatar();
                        },
                      )
                    : _buildDefaultAvatar(),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          currentGuest.fullName,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            currentGuest.category,
            style: const TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: AppTheme.primaryColor.withOpacity(0.1),
      child: Center(
        child: Text(
          currentGuest.firstname.isNotEmpty
              ? currentGuest.firstname[0].toUpperCase()
              : 'G',
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Guest Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.business, 'Company', currentGuest.company),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.qr_code, 'Token', currentGuest.token),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.calendar_today,
              'Registered',
              _formatDateTime(currentGuest.createdAt),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Status Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _getStatusColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _getStatusColor().withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getStatusIcon(),
                    color: _getStatusColor(),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _getStatusText(),
                    style: TextStyle(
                      color: _getStatusColor(),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            if (currentGuest.isCheckedIn) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Last updated: ${_formatDateTime(currentGuest.updatedAt)}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (currentGuest.checkinStatus) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  IconData _getStatusIcon() {
    switch (currentGuest.checkinStatus) {
      case 1:
        return Icons.check_circle;
      case 2:
        return Icons.logout;
      default:
        return Icons.pending;
    }
  }

  String _getStatusText() {
    switch (currentGuest.checkinStatus) {
      case 1:
        return 'Checked In';
      case 2:
        return 'Checked Out';
      default:
        return 'Not Checked In';
    }
  }

  Widget _buildActionButton() {
    if (currentGuest.canCheckIn) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: isProcessing ? null : () => _performAction(true),
          icon: isProcessing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Icon(Icons.login),
          label: Text(isProcessing ? 'Processing...' : 'Check In'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      );
    } else if (currentGuest.canCheckout) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: isProcessing ? null : () => _performAction(false),
          icon: isProcessing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Icon(Icons.logout),
          label: Text(isProcessing ? 'Processing...' : 'Check Out'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Colors.orange,
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _performAction(bool isCheckIn) async {
    setState(() {
      isProcessing = true;
    });

    try {
      final guestService = ref.read(guestServiceProvider);
      final authService = ref.read(authServiceProvider);
      final loggedInUser = await authService.getLoggedInUser();

      if (loggedInUser == null) {
        _showErrorDialog('Session expired. Please login again.');
        return;
      }

      final response = isCheckIn
          ? await guestService.checkinGuest(
              guestToken: currentGuest.token,
              scannedByUserId: loggedInUser.id,
              scannedByUsername: loggedInUser.username,
            )
          : await guestService.checkoutGuest(
              guestToken: currentGuest.token,
              scannedByUserId: loggedInUser.id,
              scannedByUsername: loggedInUser.username,
            );

      if (response.success) {
        final newStatus = response.checkinStatus ?? (isCheckIn ? 1 : 2);
        
        setState(() {
          currentGuest = currentGuest.copyWith(
            checkinStatus: newStatus,
            updatedAt: DateTime.now(),
          );
        });

        await guestService.updateGuestStatus(
          currentGuest,
          newStatus,
          loggedInUser.id,
          loggedInUser.username,
        );

        _showSuccessDialog(
          response.message,
          isCheckIn ? 'Checked In Successfully' : 'Checked Out Successfully',
        );
      } else {
        _showErrorDialog(response.message);
      }
    } catch (e) {
      _showErrorDialog('Operation failed: ${e.toString()}');
    } finally {
      setState(() {
        isProcessing = false;
      });
    }
  }

  void _showSuccessDialog(String message, String title) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 48,
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.error_outline,
          color: Colors.red,
          size: 48,
        ),
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}