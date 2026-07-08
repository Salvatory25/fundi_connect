import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/technician_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../utils/app_colors.dart';
import 'services_screen.dart';
import 'how_it_works_screen.dart';
import 'about_screen.dart';
import 'help_center_screen.dart';
import 'safety_screen.dart';
import 'terms_screen.dart';
import 'privacy_screen.dart';
import 'contact_screen.dart';
import 'stories_screen.dart';
import 'booking_history_screen.dart';
import '../notification_screen.dart';
import 'profile_screen.dart';
import 'technician_list_page.dart';
import 'technician_screen.dart';
import 'careers_screen.dart';
import 'chat_list_screen.dart';
import '../auth/register_screen.dart';
import '../../utils/location_data.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _selectedIndex = 0;
  String _selectedService = 'Electrical';
  String _selectedRegion = 'Arusha';
  String? _selectedDistrict;

  final List<Map<String, dynamic>> _servicesGrid = [
    {
      'name': 'Electrical',
      'icon': Icons.electrical_services,
      'category': 'Electrical'
    },
    {
      'name': 'Plumbing',
      'icon': Icons.plumbing,
      'category': 'Plumbing'
    },
    {
      'name': 'Carpentry',
      'icon': Icons.handyman,
      'category': 'Carpentry'
    },
    {
      'name': 'Mechanical',
      'icon': Icons.build,
      'category': 'Mechanical'
    },
    {'name': 'ICT', 'icon': Icons.computer, 'category': 'ICT'},
    {
      'name': 'Electronics',
      'icon': Icons.devices,
      'category': 'Electronics'
    },
    {'name': 'Solar', 'icon': Icons.wb_sunny, 'category': 'Solar'},
    {'name': 'HVAC', 'icon': Icons.ac_unit, 'category': 'HVAC'},
    {
      'name': 'Construction',
      'icon': Icons.construction,
      'category': 'Construction'
    },
  ];

  final List<String> _popularServices = const [
    'Electrical',
    'Plumbing',
    'ICT'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTechnicians();
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.userId != null) {
        Provider.of<NotificationProvider>(context, listen: false)
            .startListening(auth.userId!);
      }
    });
  }

  Future<void> _loadTechnicians() async {
    await Provider.of<TechnicianProvider>(context, listen: false)
        .fetchTechnicians();
  }

  void _performSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TechniciansScreen(
          initialCategory: _selectedService,
          initialRegion: _selectedRegion,
          initialDistrict: _selectedDistrict,
        ),
      ),
    );
  }

  String _getLocalizedRegion(BuildContext context, String region) {
    final l10n = AppLocalizations.of(context);
    switch (region) {
      case 'Arusha': return l10n?.regionArusha ?? 'Arusha';
      case 'Dar es Salaam': return l10n?.regionDarEsSalaam ?? 'Dar es Salaam';
      case 'Kilimanjaro': return l10n?.regionKilimanjaro ?? 'Kilimanjaro';
      case 'Mwanza': return l10n?.regionMwanza ?? 'Mwanza';
      case 'Tanga': return l10n?.regionTanga ?? 'Tanga';
      case 'Mbeya': return l10n?.regionMbeya ?? 'Mbeya';
      case 'Morogoro': return l10n?.regionMorogoro ?? 'Morogoro';
      case 'Zanzibar': return l10n?.regionZanzibar ?? 'Zanzibar';
      default: return region;
    }
  }

  String _getLocalizedCategory(BuildContext context, String category) {
    final l10n = AppLocalizations.of(context);
    switch (category) {
      case 'Electrical': return l10n?.categoryElectrical ?? 'Electrical';
      case 'Plumbing': return l10n?.categoryPlumbing ?? 'Plumbing';
      case 'Carpentry': return l10n?.categoryCarpentry ?? 'Carpentry';
      case 'Mechanical': return l10n?.categoryMechanical ?? 'Mechanical';
      case 'ICT': return l10n?.categoryICT ?? 'ICT';
      case 'Electronics': return l10n?.categoryElectronics ?? 'Electronics';
      case 'Solar': return l10n?.categorySolar ?? 'Solar';
      case 'HVAC': return l10n?.categoryHVAC ?? 'HVAC';
      case 'Construction': return l10n?.categoryConstruction ?? 'Construction';
      default: return category;
    }
  }

  // Navigation Methods
  void _goToServices() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ServicesScreen()),
    );
  }

  void _goToHowItWorks() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HowItWorksScreen()),
    );
  }

  void _goToTechnicians() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TechniciansScreen()),
    );
  }

  void _goToAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AboutScreen()),
    );
  }

  void _goToHelpCenter() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
    );
  }

  void _goToSafety() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SafetyScreen()),
    );
  }

  void _goToTerms() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TermsScreen()),
    );
  }

  void _goToPrivacy() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrivacyScreen()),
    );
  }

  void _goToCareers() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CareersScreen()),
    );
  }

  void _goToContact() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ContactScreen()),
    );
  }

  void _goToStories() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StoriesScreen()),
    );
  }

  void _goToTechnicianRegistration() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RegisterScreen(userType: 'Technician'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(10.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.asset(
              'assets/icons/app_icon.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          l10n?.appTitle ?? 'FundConnect',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu, color: AppColors.white),
            onSelected: (value) {
              switch (value) {
                case 'Services':
                  _goToServices();
                  break;
                case 'HowItWorks':
                  _goToHowItWorks();
                  break;
                case 'Technicians':
                  _goToTechnicians();
                  break;
                case 'About':
                  _goToAbout();
                  break;
                case 'HelpCenter':
                  _goToHelpCenter();
                  break;
                case 'Safety':
                  _goToSafety();
                  break;
                case 'Terms':
                  _goToTerms();
                  break;
                case 'Privacy':
                  _goToPrivacy();
                  break;
                case 'Careers':
                  _goToCareers();
                  break;
                case 'Contact':
                  _goToContact();
                  break;
                case 'Stories':
                  _goToStories();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'Services', child: Text('📋 ${l10n?.services ?? 'Services'}')),
              PopupMenuItem(value: 'HowItWorks', child: Text('❓ ${l10n?.howItWorks ?? 'How It Works'}')),
              PopupMenuItem(value: 'Technicians', child: Text('🔧 ${l10n?.technicians ?? 'Technicians'}')),
              PopupMenuItem(value: 'About', child: Text('ℹ️ ${l10n?.about ?? 'About'}')),
              PopupMenuItem(value: 'HelpCenter', child: Text('🆘 ${l10n?.helpCenter ?? 'Help Center'}')),
              PopupMenuItem(value: 'Safety', child: Text('🛡️ ${l10n?.safety ?? 'Safety'}')),
              PopupMenuItem(value: 'Terms', child: Text('📜 ${l10n?.terms ?? 'Terms'}')),
              PopupMenuItem(value: 'Privacy', child: Text('🔒 ${l10n?.privacy ?? 'Privacy'}')),
              PopupMenuItem(value: 'Careers', child: Text('💼 ${l10n?.careers ?? 'Careers'}')),
              PopupMenuItem(value: 'Contact', child: Text('📞 ${l10n?.contactUs ?? 'Contact Us'}')),
              PopupMenuItem(value: 'Stories', child: Text('📖 ${l10n?.successStories ?? 'Success Stories'}')),
            ],
          ),
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              final count = notificationProvider.unreadCount;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: AppColors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationScreen()),
                      );
                    },
                  ),
                  if (count > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                        child: Text(
                          '$count',
                          style: const TextStyle(color: Colors.white, fontSize: 8),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeScreen(),
          const BookingHistoryScreen(),
          const ChatListScreen(),
          const CustomerProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.grayText,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined), label: l10n?.home ?? 'Home'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.bookmark_outline), label: l10n?.bookings ?? 'Bookings'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.chat_bubble_outline), label: l10n?.messages ?? 'Messages'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline), label: l10n?.profile ?? 'Profile'),
        ],
      ),
    );
  }

  Widget _buildHomeScreen() {
    final l10n = AppLocalizations.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final isPendingTechnician = user != null && user.role == 'technician' && user.status == 'pending';
    final isActiveTechnician = user != null && user.role == 'technician' && user.status == 'active';
    final isRejectedTechnician = user != null && user.role == 'technician' && user.status == 'rejected';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPendingTechnician) ...[
            const SizedBox(height: 20),
            _buildPendingVerificationBanner(),
          ],
          if (isActiveTechnician) ...[
            const SizedBox(height: 20),
            _buildActiveTechnicianBanner(),
          ],
          if (isRejectedTechnician) ...[
            const SizedBox(height: 20),
            _buildRejectedTechnicianBanner(),
          ],
          const SizedBox(height: 20),
          Text(
            l10n?.findSkilledTechniciansNearYou ?? 'Find Skilled Technicians Near You, Instantly',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n?.connectWithVerifiedExperts ?? 'Connect with verified experts across Tanzania.',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.grayText,
            ),
          ),
          const SizedBox(height: 24),

          // Search Card
          _buildSearchCard(),
          const SizedBox(height: 28),

          // Popular services
          Text(
            l10n?.popularServices ?? 'Popular Services:',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 12),
          _buildPopularChips(),
          const SizedBox(height: 28),

          // Our Services heading
          Text(
            l10n?.allServices ?? 'All Services',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n?.onePlatformForTechnicalNeeds ?? 'One Platform for All Technical Needs',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.grayText,
            ),
          ),
          const SizedBox(height: 16),

          // Services Grid
          _buildServicesGrid(),
          const SizedBox(height: 32),

          // "Are You a Technician?" card
          if (user?.role != 'technician') ...[
            _buildTechnicianPromoCard(),
            const SizedBox(height: 40),
          ],
        ],
      ),
    );
  }

  Widget _buildPendingVerificationBanner() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB), // Soft warm amber
        border: Border.all(color: const Color(0xFFFDE68A), width: 1),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFFEF3C7),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.hourglass_empty_rounded, color: Color(0xFFD97706), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.awaitingAdminVerification ?? 'Awaiting Admin Verification',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n?.awaitingAdminVerificationDesc ?? 'Your technician profile is currently under review by our admin. You can use the app as a client in the meantime. We will notify you once approved!',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFB45309),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTechnicianBanner() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4), // Soft green
        border: Border.all(color: const Color(0xFFBBF7D0), width: 1),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF22C55E).withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFDCFCE7),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.verificationApproved ?? 'Verification Approved!',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF166534),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n?.verificationApprovedDesc ?? 'Your technician profile has been fully verified and approved! Tap below to switch to your Technician Dashboard.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF15803D),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/technician');
                  },
                  icon: const Icon(Icons.dashboard_outlined, size: 16),
                  label: Text(
                    l10n?.switchToTechDashboard ?? 'Switch to Tech Dashboard',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRejectedTechnicianBanner() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2), // Soft red
        border: Border.all(color: const Color(0xFFFEE2E2), width: 1),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF4444).withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFFEE2E2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.gpp_bad_rounded, color: Color(0xFFDC2626), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.verificationRejected ?? 'Verification Rejected',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF991B1B),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n?.verificationRejectedDesc ?? 'Your technician profile verification has been declined by the administrator. Please contact customer support for details.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFB91C1C),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _popularServices.map((service) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _buildPopularChip(service),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildServicesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.0,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _servicesGrid.length,
      itemBuilder: (context, index) {
        final service = _servicesGrid[index];
        return _buildServiceCard(
          service['name'] as String,
          service['icon'] as IconData,
          service['category'] as String,
        );
      },
    );
  }

  Widget _buildSearchCard() {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.search ?? 'Search',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.engineering_outlined, color: AppColors.primaryBlue),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedService,
                      isExpanded: true,
                      style: const TextStyle(color: AppColors.darkText, fontSize: 15, fontWeight: FontWeight.w500, fontFamily: 'Poppins'),
                      icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.grayText),
                      items: _servicesGrid.map((service) {
                        return DropdownMenuItem<String>(
                          value: service['category'] as String,
                          child: Text(_getLocalizedCategory(context, service['category'] as String)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _selectedService = value);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, color: AppColors.primaryBlue),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedRegion,
                      isExpanded: true,
                      style: const TextStyle(color: AppColors.darkText, fontSize: 15, fontWeight: FontWeight.w500, fontFamily: 'Poppins'),
                      icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.grayText),
                      items: LocationData.regions.map((region) {
                        return DropdownMenuItem<String>(
                            value: region, child: Text(_getLocalizedRegion(context, region)));
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedRegion = value;
                            _selectedDistrict = null; // Reset district when region changes
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_selectedRegion.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.location_city_outlined, color: AppColors.primaryBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDistrict,
                        hint: const Text('All Districts', style: TextStyle(color: AppColors.grayText, fontSize: 15, fontFamily: 'Poppins')),
                        isExpanded: true,
                        style: const TextStyle(color: AppColors.darkText, fontSize: 15, fontWeight: FontWeight.w500, fontFamily: 'Poppins'),
                        icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.grayText),
                        items: [
                          const DropdownMenuItem<String>(value: null, child: Text('All Districts')),
                          ...LocationData.getDistricts(_selectedRegion).map((district) {
                            return DropdownMenuItem<String>(
                                value: district, child: Text(district));
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedDistrict = value);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _performSearch,
              icon: const Icon(Icons.search, size: 20),
              label: Text(
                l10n?.search ?? 'Search',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularChip(String label) {
    IconData icon;
    switch (label) {
      case 'Electrical':
        icon = Icons.bolt;
        break;
      case 'Plumbing':
        icon = Icons.water_drop;
        break;
      case 'ICT':
        icon = Icons.computer;
        break;
      default:
        icon = Icons.build;
    }
    return Chip(
      avatar: Icon(icon, size: 18, color: AppColors.primaryBlue),
      label: Text(_getLocalizedCategory(context, label)),
      backgroundColor: AppColors.white,
      side: const BorderSide(color: Color(0xFFE2E8F0)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
  }

  Widget _buildServiceCard(String title, IconData icon, String category) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TechnicianListPage(category: category),
            ),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 14),
            Text(
              _getLocalizedCategory(context, title),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.successGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                l10n?.verified ?? 'Verified',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.successGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicianPromoCard() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.heroOverlay],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.areYouATechnician ?? 'Are You a Technician?',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n?.joinAsTechnicianDesc ?? "Join Tanzania's fastest-growing platform for professionals.",
            style: TextStyle(
              fontSize: 14,
              color: AppColors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _goToTechnicianRegistration,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.primaryBlue,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 0,
            ),
            child: Text(
              l10n?.registerAsTechnician ?? 'Register as Technician',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

}