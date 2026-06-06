import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/job_provider.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  String? _selectedJobType;
  String? _selectedExperience;
  String? _selectedCategory;
  final _locationController = TextEditingController();

  final _jobTypes = ['full-time', 'part-time', 'remote'];
  final _experienceLevels = ['junior', 'mid', 'senior'];

  @override
  void initState() {
    super.initState();
    final provider = context.read<JobProvider>();
    _selectedJobType = provider.selectedJobType;
    _selectedExperience = provider.selectedExperience;
    _selectedCategory = provider.selectedCategory;
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    context.read<JobProvider>().setFilter(
          jobType: _selectedJobType,
          experience: _selectedExperience,
          category: _selectedCategory,
          location: _locationController.text.isEmpty
              ? null
              : _locationController.text,
        );
    Navigator.pop(context);
  }

  void _clearFilters() {
    context.read<JobProvider>().clearFilters();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.read<JobProvider>().categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter Jobs'),
        actions: [
          TextButton(
            onPressed: _clearFilters,
            child: const Text('Clear All',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Job Type
          const Text('Job Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _jobTypes.map((type) {
              final selected = _selectedJobType == type;
              return FilterChip(
                label: Text(type),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _selectedJobType = selected ? null : type;
                  });
                },
                selectedColor: Colors.blue.shade100,
                checkmarkColor: Colors.blue,
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Experience Level
          const Text('Experience Level',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _experienceLevels.map((level) {
              final selected = _selectedExperience == level;
              return FilterChip(
                label: Text(level),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _selectedExperience = selected ? null : level;
                  });
                },
                selectedColor: Colors.purple.shade100,
                checkmarkColor: Colors.purple,
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Category
          const Text('Category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: categories.map((cat) {
              final selected = _selectedCategory == cat;
              return FilterChip(
                label: Text(cat, style: const TextStyle(fontSize: 12)),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _selectedCategory = selected ? null : cat;
                  });
                },
                selectedColor: Colors.green.shade100,
                checkmarkColor: Colors.green,
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Location
          const Text('Location',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _locationController,
            decoration: InputDecoration(
              hintText: 'e.g. Lahore, Karachi, Remote',
              prefixIcon: const Icon(Icons.location_on),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _applyFilters,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text('Apply Filters',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
