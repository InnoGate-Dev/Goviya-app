import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:goviya_app/firebase/bankdetailService.dart';
import 'package:goviya_app/firebase/dashboardData.dart';
import 'package:intl/intl.dart';
import '../component/bankDataFillPopup.dart';
import '../contactUs/contactUsMsg.dart';
import '../firebase/firestore_service.dart';
import '../message/nitifyharvest.dart';
import '../models/dashboard_data.dart';
import '../models/user.dart';
import '../util/util.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final _firestoreService = FirestoreService();
  late final TextEditingController _usernameController;
  final _bankdetilService = BankDetailService();
  final _dashboardDataService = FirestoreDashService();
  final _dashTotalEar = FirestoreDashService();

  bool isLoading = true;
  bool isLoadingDashboard = true;
  String? userId;
  UserModel? currentUser;
  DashboardData? dashboardData;
  double? totalEarnings;
  bool isLoadingEarnings = true;

  Map<String, int> requestStatusData = {
    'Total Requests': 0,
    'Pending Requests': 0,
    'Reviewed Requests': 0,
    'Pending for Pickup': 0,
    'Completed': 0,
    'Active Requests': 0,
    'Canceled Requests': 0,
  };

  Map<String, double> earningsData = {
    'Total Earnings': 0.0,
  };

  void initializeControllers() {
    _usernameController = TextEditingController();
  }

  Future<void> _loadDashboardData() async {
    if (userId == null) return;

    setState(() => isLoadingDashboard = true);

    try {
      final dashboardSnapshot = await _dashboardDataService.getDashboardByFarmerId(userId!);
      if (dashboardSnapshot != null) {
        setState(() {
          dashboardData = dashboardSnapshot;

          // Directly use the integer values from dashboardData
          // No need for int.tryParse() anymore as the fields are already ints
          int pending = dashboardData!.pending;
          int reviewed = dashboardData!.reviewed;
          int pendingPickup = dashboardData!.pendingPickup;
          int completed = dashboardData!.completed;
          int active = dashboardData!.active;
          int canceled = dashboardData!.canceled;
          // Assuming 'total' is a sum of 'canceled' and 'active' based on your previous logic
          int total = canceled + active;

          requestStatusData = {
            'Total Requests': total,
            'Pending Requests': pending,
            'Reviewed Requests': reviewed,
            'Pending for Pickup': pendingPickup,
            'Completed': completed,
            'Active Requests': active,
            'Canceled Requests': canceled,
          };
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading dashboard: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoadingDashboard = false);
      }
    }
  }

  Future<void> _loadTotalEarnings() async {
    try {
      setState(() => isLoadingEarnings = true);
      String? id = await getUserId();
      if (id != null) {
        final earnings = await _dashTotalEar.calTotalEarning(id);
        if (mounted) {
          setState(() {
            totalEarnings = earnings; // Can be null
            isLoadingEarnings = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          totalEarnings = null; // Explicitly set to null on error
          isLoadingEarnings = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading earnings: $e')),
        );
      }
    }
  }

  void loadUserData() async {
    try {
      String? id = await getUserId();
      if (id != null && mounted) {
        setState(() => userId = id);
        UserModel? user = await _firestoreService.getUser(id);
        if (user != null) {
          setState(() {
            currentUser = user;
            _usernameController.text = user.name ?? '';
          });

          // Load both dashboard data and earnings after user is loaded
          await Future.wait([
            _loadDashboardData(),
            _loadTotalEarnings(),
          ]);

          // Check if bank details are set
          bool isBankDataSet = await _isBankDataSet();
          if (!isBankDataSet && mounted) {
            showBankDetailsPromptDialog(context);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading user data: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<bool> _isBankDataSet() async {
    try {
      String? id = await getUserId();
      if (id == null) return false;
      return await _bankdetilService.isFarmerBankDataAvailable(id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error checking bank details: $e')),
        );
      }
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    initializeControllers();
    loadUserData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey[50]!,
            Colors.grey[100]!,
          ],
        ),
      ),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(screenWidth * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.02),
              _buildEarningsChart(screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.02),
              _buildQuickShortcuts(screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.02),
              _buildRequestStatusChart(screenWidth, screenHeight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green[400]!, Colors.green[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green[200]!.withOpacity(0.6),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                isLoading
                    ? Container(
                  width: screenWidth * 0.3,
                  height: screenHeight * 0.04,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                )
                    : Text(
                  currentUser?.name ?? 'Farmer',
                  style: TextStyle(
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  'Track your farming success journey',
                  style: TextStyle(
                    fontSize: screenWidth * 0.035,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(screenWidth * 0.03),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.agriculture,
              size: screenWidth * 0.08,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestStatusChart(double screenWidth, double screenHeight) {
    if (isLoading || isLoadingDashboard) {
      return Container(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (requestStatusData['Total Requests'] == 0) {
      return Container(
        padding: EdgeInsets.all(screenWidth * 0.05),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: SizedBox(
          height: 200,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.pie_chart_outline,
                  size: 48,
                  color: Colors.grey[400],
                ),
                SizedBox(height: 16),
                Text(
                  'No request data available',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Start by creating your first harvest notification',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    List<PieChartSectionData> sections = [];
    List<Color> sectionColors = [
      Colors.orange[500]!,
      Colors.blue[500]!,
      Colors.red[500]!,
      Colors.green[500]!,
    ];

    List<String> keys = [
      'Pending Requests',
      'Reviewed Requests',
      'Pending for Pickup',
      'Completed',
    ];

    for (int i = 0; i < keys.length; i++) {
      String key = keys[i];
      int value = requestStatusData[key]!;

      if (value > 0) {  // Only add sections with data
        double percentage = (value / requestStatusData['Total Requests']!) * 100;

        sections.add(
          PieChartSectionData(
            color: sectionColors[i],
            value: value.toDouble(),
            title: '${percentage.toInt()}%',
            radius: screenWidth * 0.15,
            titleStyle: TextStyle(
              fontSize: screenWidth * 0.03,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      }
    }

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Request Status Overview',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'Current distribution of your requests',
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.01,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue[50]!, Colors.blue[100]!],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Total: ${requestStatusData['Total Requests']}',
                  style: TextStyle(
                    fontSize: screenWidth * 0.03,
                    fontWeight: FontWeight.w700,
                    color: Colors.blue[700],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.03),
          if (sections.isNotEmpty)
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: screenHeight * 0.25,
                    child: PieChart(
                      PieChartData(
                        sections: sections,
                        centerSpaceRadius: screenWidth * 0.1,
                        sectionsSpace: 2,
                        startDegreeOffset: -90,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          SizedBox(height: screenHeight * 0.03),
          Container(
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.grey[50]!, Colors.grey[100]!],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'Pending',
                      '${requestStatusData['Pending Requests']}',
                      Colors.orange[600]!,
                      screenWidth,
                    ),
                    _buildStatItem(
                      'Reviewed',
                      '${requestStatusData['Reviewed Requests']}',
                      Colors.blue[600]!,
                      screenWidth,
                    ),
                    _buildStatItem(
                      'Pending Pickup',
                      '${requestStatusData['Pending for Pickup']}',
                      Colors.red[600]!,
                      screenWidth,
                    ),
                    _buildStatItem(
                      'Completed',
                      '${requestStatusData['Completed']}',
                      Colors.green[600]!,
                      screenWidth,
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.02),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'Active',
                      '${requestStatusData['Active Requests']}',
                      Colors.green[800]!,
                      screenWidth,
                    ),
                    _buildStatItem(
                      'Canceled',
                      '${requestStatusData['Canceled Requests']}',
                      Colors.red[800]!,
                      screenWidth,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsChart(double screenWidth, double screenHeight) {
    if (isLoading || isLoadingDashboard || isLoadingEarnings) {
      return Container(
        height: 150,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Handle null case for totalEarnings
    final displayValue = totalEarnings ?? 0.0;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Earnings Overview',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'Your financial performance',
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.03),
          Row(
            children: [
              Expanded(
                child: _buildEarningsCard(
                  'Total Earnings',
                  displayValue, // Use the safe display value
                  Colors.green,
                  Icons.attach_money,
                  true,
                  screenWidth,
                  screenHeight,
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.02),
        ],
      ),
    );
  }

  Widget _buildEarningsCard(
      String title,
      double amount,
      Color color,
      IconData icon,
      bool isHighlighted,
      double screenWidth,
      double screenHeight,
      ) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        gradient: isHighlighted
            ? LinearGradient(colors: [color.withOpacity(0.1), color.withOpacity(0.05)])
            : LinearGradient(colors: [Colors.grey[50]!, Colors.grey[100]!]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: screenWidth * 0.05),
              SizedBox(width: screenWidth * 0.02),
              Text(
                title,
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            amount == 0.0 ? 'Not available' : 'LKR ${_formatCurrency(amount)}',
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              fontWeight: FontWeight.bold,
              color: amount == 0.0 ? Colors.grey[500] : Colors.grey[800],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, double screenWidth) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: screenWidth * 0.045,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: screenWidth * 0.03,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildQuickShortcuts(double screenWidth, double screenHeight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: screenHeight * 0.02),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: screenWidth * 0.03,
          mainAxisSpacing: screenHeight * 0.02,
          childAspectRatio: 3.0,
          children: [
            _buildActionButton(
              icon: Icons.add_circle_outline,
              label: "Notify New Harvest",
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotifyHarvestScreen(),
                  ),
                );
              },
              screenWidth: screenWidth,
            ),
            _buildActionButton(
              icon: Icons.support_agent,
              label: "Contact Support",
              color: Colors.blue,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => ContactMessageScreen()),
                );
              },
              screenWidth: screenWidth,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required double screenWidth,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(screenWidth * 0.03),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth * 0.015),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: screenWidth * 0.04),
              ),
              SizedBox(width: screenWidth * 0.02),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: screenWidth * 0.03,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    if (amount == 0.0) return '0.00';

    final formatter = NumberFormat.currency(
      symbol: '',
      decimalDigits: amount.truncateToDouble() == amount ? 0 : 2,
    );

    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return formatter.format(amount);
    }
  }
}