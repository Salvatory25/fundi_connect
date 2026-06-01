import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/technician_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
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

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _selectedIndex = 0;
  String _selectedService = 'Electrical';
  String _selectedRegion = 'Arusha';

  final List<String> _regions = const [
    'Arusha',
    'Dar es Salaam',
    'Kilimanjaro',
    'Mwanza',
    'Tanga',
    'Mbeya',
    'Morogoro',
    'Zanzibar',
  ];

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
        ),
      ),
    );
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
    final isSwahili = Provider.of<LocaleProvider>(context).locale.languageCode == 'sw';
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: Icon(Icons.handyman, color: AppColors.white, size: 28),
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
              const PopupMenuItem(value: 'Services', child: Text('📋 Services')),
              const PopupMenuItem(value: 'HowItWorks', child: Text('❓ How It Works')),
              const PopupMenuItem(value: 'Technicians', child: Text('🔧 Technicians')),
              const PopupMenuItem(value: 'About', child: Text('ℹ️ About')),
              const PopupMenuItem(value: 'HelpCenter', child: Text('🆘 Help Center')),
              const PopupMenuItem(value: 'Safety', child: Text('🛡️ Safety')),
              const PopupMenuItem(value: 'Terms', child: Text('📜 Terms')),
              const PopupMenuItem(value: 'Privacy', child: Text('🔒 Privacy')),
              const PopupMenuItem(value: 'Careers', child: Text('💼 Careers')),
              const PopupMenuItem(value: 'Contact', child: Text('📞 Contact Us')),
              const PopupMenuItem(value: 'Stories', child: Text('📖 Success Stories')),
            ],
          ),
          Stack(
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
                  child: const Text('2', style: TextStyle(color: Colors.white, fontSize: 8), textAlign: TextAlign.center),
                ),
              ),
            ],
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
              icon: const Icon(Icons.chat_bubble_outline), label: isSwahili ? 'Meseji' : 'Messages'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline), label: l10n?.profile ?? 'Profile'),
        ],
      ),
    );
  }

  Widget _buildHomeScreen() {
    final l10n = AppLocalizations.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final user = authProvider.currentUser;
    final isPendingTechnician = user != null && user.role == 'technician' && user.status == 'pending';
    final isActiveTechnician = user != null && user.role == 'technician' && user.status == 'active';
    final isRejectedTechnician = user != null && user.role == 'technician' && user.status == 'rejected';
    final isSwahili = localeProvider.locale.languageCode == 'sw';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPendingTechnician) ...[
            const SizedBox(height: 20),
            _buildPendingVerificationBanner(isSwahili),
          ],
          if (isActiveTechnician) ...[
            const SizedBox(height: 20),
            _buildActiveTechnicianBanner(isSwahili),
          ],
          if (isRejectedTechnician) ...[
            const SizedBox(height: 20),
            _buildRejectedTechnicianBanner(isSwahili),
          ],
          const SizedBox(height: 20),
          Text(
            l10n?.findSkilledTechnicians ?? 'Find Skilled Technicians Near You, Instantly',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isSwahili
                ? 'Ungana na wataalamu waliothibitishwa kote Tanzania.'
                : 'Connect with verified experts across Tanzania.',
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
          const Text(
            'Popular Services:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 12),
          _buildPopularChips(),
          const SizedBox(height: 28),

          // Our Services heading
          const Text(
            'All Services',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'One Platform for All Technical Needs',
            style: TextStyle(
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

  Widget _buildPendingVerificationBanner(bool isSwahili) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        border: Border.all(color: Colors.amber.shade400, width: 1.5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.shade100.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.hourglass_empty_rounded, color: Colors.amber.shade800, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSwahili ? 'Kusubiri Uhakiki wa Msimamizi' : 'Awaiting Admin Verification',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isSwahili 
                      ? 'Wasifu wako wa ufundi unakaguliwa na msimamizi. Unaweza kutumia programu hii kama mteja kwa sasa. Tutakujulisha ukishaidhinishwa!' 
                      : 'Your technician profile is currently under review by our admin. You can use the app as a client in the meantime. We will notify you once approved!',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.amber.shade900,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTechnicianBanner(bool isSwahili) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        border: Border.all(color: Colors.green.shade400, width: 1.5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade100.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_rounded, color: Colors.green.shade700, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSwahili ? 'Uhakiki Umekamilika!' : 'Verification Approved!',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isSwahili
                      ? 'Wasifu wako wa ufundi sasa umeidhinishwa kikamilifu! Bonyeza hapa kuingia kwenye Kituo chako cha Kazi cha Mafundi.'
                      : 'Your technician profile has been fully verified and approved! Tap below to switch to your Technician Dashboard.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.green.shade900,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/technician');
                  },
                  icon: const Icon(Icons.dashboard, size: 16),
                  label: Text(
                    isSwahili ? 'Nenda Kituo cha Mafundi' : 'Switch to Tech Dashboard',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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

  Widget _buildRejectedTechnicianBanner(bool isSwahili) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade400, width: 1.5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.red.shade100.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.gpp_bad_rounded, color: Colors.red.shade700, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSwahili ? 'Uhakiki wa Ufundi Umekataliwa' : 'Verification Rejected',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isSwahili
                      ? 'Uthibitishaji wa wasifu wako wa ufundi umekataliwa na msimamizi. Tafadhali wasiliana na msaada kwa wateja kwa maelezo zaidi.'
                      : 'Your technician profile verification has been declined by the administrator. Please contact customer support for details.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.red.shade900,
                    height: 1.4,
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
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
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
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.borderGray.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderGray),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedService,
                isExpanded: true,
                items: _servicesGrid.map((service) {
                  return DropdownMenuItem<String>(
                    value: service['category'] as String,
                    child: Text(service['category'] as String),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedService = value);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderGray),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedRegion,
                isExpanded: true,
                items: _regions.map((region) {
                  return DropdownMenuItem<String>(
                      value: region, child: Text(region));
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedRegion = value);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _performSearch,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Search',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
      label: Text(label),
      backgroundColor: AppColors.white,
      side: const BorderSide(color: AppColors.borderGray),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
  }

  Widget _buildServiceCard(String title, IconData icon, String category) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TechnicianListPage(category: category),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 38, color: AppColors.primaryBlue),
            const SizedBox(height: 10),
            Text(
              title,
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
                color: AppColors.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Verified',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicianPromoCard() {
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
          const Text(
            'Are You a Technician?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Join Tanzania's fastest-growing platform for professionals.",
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
            ),
            child: const Text(
              'Register as Technician',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

}