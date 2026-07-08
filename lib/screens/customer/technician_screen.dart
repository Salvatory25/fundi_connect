import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/technician_provider.dart';
import '../../../widgets/technician_card.dart';
import '../../../utils/app_colors.dart';
import 'technician_details.dart';
import 'technician_map_screen.dart';

class TechniciansScreen extends StatefulWidget {
  final String? initialCategory;
  final String? initialSearchQuery;
  final String? initialRegion;
  final String? initialDistrict;

  const TechniciansScreen({
    super.key,
    this.initialCategory,
    this.initialSearchQuery,
    this.initialRegion,
    this.initialDistrict,
  });

  @override
  State<TechniciansScreen> createState() => _TechniciansScreenState();
}

class _TechniciansScreenState extends State<TechniciansScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  final List<String> _categories = const [
    'All',
    'Electrical',
    'Plumbing',
    'Carpentry',
    'Mechanical',
    'ICT',
    'Electronics',
    'Solar',
    'HVAC',
    'Construction',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) {
      _selectedCategory = widget.initialCategory!;
    }
    if (widget.initialSearchQuery != null && widget.initialSearchQuery!.isNotEmpty) {
      _isSearching = true;
      _searchController.text = widget.initialSearchQuery!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchData() {
    Provider.of<TechnicianProvider>(context, listen: false).fetchTechnicians(
      category: _selectedCategory == 'All' ? null : _selectedCategory,
      searchQuery: _searchController.text,
      region: widget.initialRegion,
      district: widget.initialDistrict,
    );
  }

  String _buildTitle() {
    final parts = <String>[];
    if (_selectedCategory != 'All') parts.add(_selectedCategory);
    if (widget.initialRegion != null && widget.initialRegion!.isNotEmpty) {
      parts.add(widget.initialRegion!);
    }
    if (widget.initialDistrict != null && widget.initialDistrict!.isNotEmpty) {
      parts.add(widget.initialDistrict!);
    }
    return parts.isEmpty ? 'All Technicians' : parts.join(' · ');
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter by Specialization',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = cat == _selectedCategory;
                    return ListTile(
                      leading: Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: AppColors.primaryBlue,
                      ),
                      title: Text(
                        cat,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedCategory = cat;
                        });
                        _fetchData();
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search technicians...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                autofocus: true,
                onChanged: (_) => _fetchData(),
              )
            : Text(_buildTitle()),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
        actions: [
          if (_isSearching)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                _fetchData();
              },
            ),
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _fetchData();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TechnicianMapScreen(
                    category: _selectedCategory,
                    searchQuery: _searchController.text,
                    region: widget.initialRegion,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<TechnicianProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.technicians.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: AppColors.grayText),
                  const SizedBox(height: 16),
                  Text('Error: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _fetchData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (provider.technicians.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 64, color: AppColors.grayText),
                  SizedBox(height: 16),
                  Text('No technicians found'),
                  SizedBox(height: 8),
                  Text('Try adapting your search or filter'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: provider.technicians.length,
            itemBuilder: (context, index) {
              final tech = provider.technicians[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TechnicianCard(
                  technician: tech,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TechnicianDetailsScreen(technician: tech),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

