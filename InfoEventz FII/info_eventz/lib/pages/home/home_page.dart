import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info_eventz/models/guest_model.dart';
import 'package:info_eventz/models/login_response.dart';
import 'package:info_eventz/pages/guest/guest_details_page.dart';
import 'package:info_eventz/pages/widgets/qr_scanner_widget.dart';
import 'package:info_eventz/services/AuthService.dart';
import 'package:info_eventz/services/guest_service.dart';
import 'package:info_eventz/utils/theme.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _currentIndex = 0;
  int _historyPageIndex = 0;
  bool _isScanning = false;
  bool _isCheckingOutAll = false;
  LoggedInUser? _loggedInUser;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final authService = ref.read(authServiceProvider);
    final user = await authService.getLoggedInUser();
    if (mounted) {
      setState(() {
        _loggedInUser = user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'InfoEventz Scanner',
              style: TextStyle(fontSize: 18),
            ),
            if (_loggedInUser != null)
              Text(
                '${_loggedInUser!.username} • ${_loggedInUser!.areaName}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        centerTitle: false,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'logout') {
                _handleLogout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildScannerPage(),
          _buildHistoryPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scanner',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }

  Widget _buildScannerPage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.primaryColor, width: 3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.qr_code_scanner,
              size: 100,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Tap to Scan QR Code',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isScanning ? null : _startScanning,
            icon: _isScanning
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.camera_alt),
            label: Text(_isScanning ? 'Processing...' : 'Start Scanning'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryPage() {
    if (_loggedInUser == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Page indicator tabs
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildTabButton(
                  'Checked In',
                  0,
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              Expanded(
                child: _buildTabButton(
                  'Checked Out',
                  1,
                  Icons.logout,
                  Colors.orange,
                ),
              ),
            ],
          ),
        ),
        
        // PageView
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _historyPageIndex = index;
              });
            },
            children: [
              _buildCheckedInList(),
              _buildCheckedOutList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabButton(String label, int index, IconData icon, Color color) {
    final isSelected = _historyPageIndex == index;
    
    return InkWell(
      onTap: () {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? color : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? color : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckedInList() {
    return FutureBuilder<List<GuestModel>>(
      future: ref.read(guestServiceProvider).getCheckedInGuests(_loggedInUser!.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final guests = snapshot.data ?? [];

        if (guests.isEmpty) {
          return _buildEmptyState(
            'No checked-in guests',
            Icons.people_outline,
            Colors.green,
          );
        }

        return Column(
          children: [
            // Checkout All button
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isCheckingOutAll ? null : _handleCheckoutAll,
                  icon: _isCheckingOutAll
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.logout),
                  label: Text(
                    _isCheckingOutAll
                        ? 'Processing...'
                        : 'Checkout All (${guests.length})',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.orange,
                  ),
                ),
              ),
            ),
            
            // Guest list
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  setState(() {});
                },
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: guests.length,
                  itemBuilder: (context, index) {
                    return _buildGuestCard(guests[index]);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCheckedOutList() {
    return FutureBuilder<List<GuestModel>>(
      future: ref.read(guestServiceProvider).getCheckedOutGuests(_loggedInUser!.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final guests = snapshot.data ?? [];

        if (guests.isEmpty) {
          return _buildEmptyState(
            'No checked-out guests',
            Icons.history,
            Colors.orange,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: guests.length,
            itemBuilder: (context, index) {
              return _buildGuestCard(guests[index]);
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon, Color color) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 100, color: color.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestCard(GuestModel guest) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: guest.isCheckedIn ? Colors.green : Colors.orange,
          child: Icon(
            guest.isCheckedIn ? Icons.check : Icons.logout,
            color: Colors.white,
          ),
        ),
        title: Text(
          guest.fullName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(guest.company),
            const SizedBox(height: 2),
            Text(
              'Token: ${guest.token}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: guest.isCheckedIn
                ? Colors.green.withOpacity(0.1)
                : Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            guest.isCheckedIn ? 'Checked In' : 'Checked Out',
            style: TextStyle(
              color: guest.isCheckedIn ? Colors.green : Colors.orange,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GuestDetailsPage(guest: guest),
            ),
          ).then((_) {
            setState(() {});
          });
        },
      ),
    );
  }

  void _startScanning() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRScannerWidget(onScan: _handleQRScan),
      ),
    );
  }

  Future<void> _handleQRScan(String qrCode) async {
    setState(() {
      _isScanning = true;
    });

    try {
      final guestService = ref.read(guestServiceProvider);
      final response = await guestService.getGuestFromQR(qrCode);

      if (response.success && response.guest != null && _loggedInUser != null) {
        await guestService.saveScannedGuest(
          response.guest!,
          _loggedInUser!.id,
          _loggedInUser!.username,
        );

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GuestDetailsPage(guest: response.guest!),
            ),
          ).then((_) {
            if (_currentIndex == 1) {
              setState(() {});
            }
          });
        }
      } else {
        _showErrorDialog(response.message ?? 'Guest not found or invalid QR code');
      }
    } catch (e) {
      _showErrorDialog('Failed to fetch guest: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  Future<void> _handleCheckoutAll() async {
    if (_loggedInUser == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Checkout All Guests'),
        content: const Text(
          'Are you sure you want to checkout all checked-in guests in your area? '
          'This action is typically done when an event is completed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Checkout All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isCheckingOutAll = true;
    });

    try {
      final guestService = ref.read(guestServiceProvider);
      final response = await guestService.checkoutAllGuests(
        userId: _loggedInUser!.id,
        username: _loggedInUser!.username,
        area: _loggedInUser!.areaName,
      );

      if (response.success) {
        _showSuccessDialog(
          response.message,
          'Checkout All Successful',
        );
        setState(() {});
      } else {
        _showErrorDialog(response.message);
      }
    } catch (e) {
      _showErrorDialog('Checkout all failed: ${e.toString()}');
    } finally {
      setState(() {
        _isCheckingOutAll = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final authService = ref.read(authServiceProvider);
        await authService.logout();

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      } catch (e) {
        _showErrorDialog('Failed to logout. Please try again.');
      }
    }
  }

  void _showSuccessDialog(String message, String title) {
    showDialog(
      context: context,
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
            onPressed: () => Navigator.pop(context),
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
}