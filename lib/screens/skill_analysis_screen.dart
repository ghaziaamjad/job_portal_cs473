import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/skill_provider.dart';
import '../providers/job_provider.dart';
import '../models/skill_model.dart';
import '../models/course_model.dart';

class SkillAnalysisScreen extends StatefulWidget {
  const SkillAnalysisScreen({super.key});

  @override
  State<SkillAnalysisScreen> createState() => _SkillAnalysisScreenState();
}

class _SkillAnalysisScreenState extends State<SkillAnalysisScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Analysis'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: true,
          tabs: const [
            Tab(text: 'My Skills'),
            Tab(text: 'Gap Analysis'),
            Tab(text: 'Recommendations'),
            Tab(text: 'Courses'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _MySkillsTab(),
          _GapAnalysisTab(),
          _RecommendationsTab(),
          _CoursesTab(),
        ],
      ),
    );
  }
}

class _MySkillsTab extends StatelessWidget {
  const _MySkillsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer2<SkillProvider, JobProvider>(
      builder: (context, skillProvider, jobProvider, _) {
        final userSkills = skillProvider.userSkills;
        final allSkills = skillProvider.allSkills;
        final userSkillIds = userSkills.map((s) => s.id).toSet();

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _infoItem('My Skills', userSkills.length.toString(),
                      Colors.blue),
                  _infoItem('Market Skills', allSkills.length.toString(),
                      Colors.green),
                  _infoItem(
                    'Avg Level',
                    userSkills.isEmpty
                        ? '0'
                        : (userSkills
                                    .map((s) => s.proficiencyLevel)
                                    .reduce((a, b) => a + b) /
                                userSkills.length)
                            .toStringAsFixed(1),
                    Colors.orange,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  const Text('My Skills',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...userSkills.map((skill) => _SkillTile(
                        skill: skill,
                        isUserSkill: true,
                        onRemove: () =>
                            skillProvider.removeUserSkill(skill.id),
                        onProficiencyChange: (level) =>
                            skillProvider.updateProficiency(skill.id, level),
                      )),
                  const SizedBox(height: 16),
                  const Text('Add More Skills',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...allSkills
                      .where((s) => !userSkillIds.contains(s.id))
                      .map((skill) => _SkillTile(
                            skill: skill,
                            isUserSkill: false,
                            onAdd: () => skillProvider.addUserSkill(skill),
                          )),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _infoItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _SkillTile extends StatelessWidget {
  final Skill skill;
  final bool isUserSkill;
  final VoidCallback? onRemove;
  final VoidCallback? onAdd;
  final Function(int)? onProficiencyChange;

  const _SkillTile({
    required this.skill,
    required this.isUserSkill,
    this.onRemove,
    this.onAdd,
    this.onProficiencyChange,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              isUserSkill ? Colors.blue.shade100 : Colors.grey.shade100,
          child: Text(
            skill.name[0],
            style: TextStyle(
                color: isUserSkill ? Colors.blue : Colors.grey,
                fontWeight: FontWeight.bold),
          ),
        ),
        title:
            Text(skill.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(skill.category, style: const TextStyle(fontSize: 12)),
            if (isUserSkill) ...[
              const SizedBox(height: 4),
              Row(
                children: List.generate(
                  5,
                  (i) => GestureDetector(
                    onTap: () => onProficiencyChange?.call(i + 1),
                    child: Icon(
                      i < skill.proficiencyLevel
                          ? Icons.star
                          : Icons.star_border,
                      color: Colors.amber,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: isUserSkill
            ? IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                onPressed: onRemove,
              )
            : IconButton(
                icon:
                    const Icon(Icons.add_circle_outline, color: Colors.green),
                onPressed: onAdd,
              ),
      ),
    );
  }
}

class _GapAnalysisTab extends StatelessWidget {
  const _GapAnalysisTab();

  @override
  Widget build(BuildContext context) {
    return Consumer2<SkillProvider, JobProvider>(
      builder: (context, skillProvider, jobProvider, _) {
        final jobs = jobProvider.jobs;
        final topMatches = skillProvider.getTopJobMatches(jobs);

        if (topMatches.isEmpty) {
          return const Center(child: Text('Load jobs first'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: topMatches.length,
          itemBuilder: (context, index) {
            final analysis = topMatches[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(analysis.jobTitle,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                              Text(analysis.company,
                                  style: TextStyle(
                                      color: Colors.grey[600], fontSize: 13)),
                            ],
                          ),
                        ),
                        CircularProgressWidget(
                            percentage: analysis.matchPercentage),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: analysis.matchPercentage / 100,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        analysis.matchPercentage >= 70
                            ? Colors.green
                            : analysis.matchPercentage >= 40
                                ? Colors.orange
                                : Colors.red,
                      ),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    if (analysis.missingSkills.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Missing: ${analysis.missingSkills.join(', ')}',
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class CircularProgressWidget extends StatelessWidget {
  final double percentage;
  const CircularProgressWidget({super.key, required this.percentage});

  @override
  Widget build(BuildContext context) {
    final color = percentage >= 70
        ? Colors.green
        : percentage >= 40
            ? Colors.orange
            : Colors.red;

    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: percentage / 100,
            strokeWidth: 5,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
          Text(
            '${percentage.toStringAsFixed(0)}%',
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

class _RecommendationsTab extends StatelessWidget {
  const _RecommendationsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer2<SkillProvider, JobProvider>(
      builder: (context, skillProvider, jobProvider, _) {
        final recommended =
            skillProvider.getRecommendedSkillsToLearn(jobProvider.jobs);
        final topSkills = jobProvider.topSkillsDemand;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              '🎯 Skills to Learn Next',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Based on job market demand and your current skill gaps',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            ...recommended.asMap().entries.map((e) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: Text('${e.key + 1}',
                        style: const TextStyle(
                            color: Colors.blue, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(e.value,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      size: 14, color: Colors.grey),
                )),
            const SizedBox(height: 24),
            const Text(
              '📈 Most In-Demand Skills',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...topSkills.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(e.key,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w500)),
                          Text('${e.value} jobs',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: e.value /
                            (topSkills.first.value == 0
                                ? 1
                                : topSkills.first.value),
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF1E88E5)),
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  ),
                )),
          ],
        );
      },
    );
  }
}

class _CoursesTab extends StatefulWidget {
  const _CoursesTab();

  @override
  State<_CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends State<_CoursesTab> {
  String? _selectedCategory;
  DifficultyLevel? _selectedDifficulty;

  Color _difficultyColor(DifficultyLevel d) {
    switch (d) {
      case DifficultyLevel.beginner:
        return Colors.green;
      case DifficultyLevel.intermediate:
        return Colors.orange;
      case DifficultyLevel.advanced:
        return Colors.red;
    }
  }

  String _difficultyLabel(DifficultyLevel d) {
    switch (d) {
      case DifficultyLevel.beginner:
        return 'Beginner';
      case DifficultyLevel.intermediate:
        return 'Intermediate';
      case DifficultyLevel.advanced:
        return 'Advanced';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SkillProvider>(
      builder: (context, provider, _) {
        if (provider.coursesLoading) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Fetching courses from Skills & Training API…'),
              ],
            ),
          );
        }

        if (provider.coursesError != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 12),
                Text(provider.coursesError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: provider.fetchAllCourses,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final courses = provider.filteredCourses;
        final categories = provider.courseCategories;

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: const Color(0xFF1565C0),
              child: Row(
                children: [
                  const Icon(Icons.hub, color: Colors.white70, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Skills & Training API  •  ${provider.allCourses.length} courses loaded',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh,
                        color: Colors.white70, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: provider.fetchAllCourses,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              color: Colors.grey.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _FilterChip(
                          label: 'All',
                          selected: _selectedCategory == null,
                          onTap: () {
                            setState(() => _selectedCategory = null);
                            provider.filterCourses(
                                category: null,
                                difficulty: _selectedDifficulty);
                          },
                        ),
                        ...categories.map((cat) => _FilterChip(
                              label: cat,
                              selected: _selectedCategory == cat,
                              onTap: () {
                                setState(() => _selectedCategory = cat);
                                provider.filterCourses(
                                    category: cat,
                                    difficulty: _selectedDifficulty);
                              },
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Text('Level: ',
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey)),
                      ...DifficultyLevel.values.map((d) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(_difficultyLabel(d),
                                  style: const TextStyle(fontSize: 11)),
                              selected: _selectedDifficulty == d,
                              selectedColor:
                                  _difficultyColor(d).withValues(alpha: 0.25),
                              onSelected: (sel) {
                                setState(() =>
                                    _selectedDifficulty = sel ? d : null);
                                provider.filterCourses(
                                    category: _selectedCategory,
                                    difficulty: sel ? d : null);
                              },
                            ),
                          )),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: courses.isEmpty
                  ? const Center(child: Text('No courses match this filter.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: courses.length,
                      itemBuilder: (ctx, i) =>
                          _CourseCard(course: courses[i]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CourseRecommendation course;
  const _CourseCard({required this.course});

  Color get _diffColor {
    switch (course.difficultyLevel) {
      case DifficultyLevel.beginner:
        return Colors.green;
      case DifficultyLevel.intermediate:
        return Colors.orange;
      case DifficultyLevel.advanced:
        return Colors.red;
    }
  }

  String get _diffLabel {
    switch (course.difficultyLevel) {
      case DifficultyLevel.beginner:
        return 'Beginner';
      case DifficultyLevel.intermediate:
        return 'Intermediate';
      case DifficultyLevel.advanced:
        return 'Advanced';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.code, size: 14, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            course.skillName,
                            style: const TextStyle(
                                fontSize: 13,
                                color: Colors.blue,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        course.recommendedCourse,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _diffColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _diffColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    _diffLabel,
                    style: TextStyle(
                        color: _diffColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _InfoChip(
                  icon: Icons.category_outlined,
                  label: course.skillCategory,
                  color: Colors.purple,
                ),
                _InfoChip(
                  icon: Icons.school_outlined,
                  label: course.courseProvider,
                  color: Colors.teal,
                ),
                _InfoChip(
                  icon: Icons.timer_outlined,
                  label: course.duration,
                  color: Colors.grey,
                ),
              ],
            ),
            if (course.courseUrl != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(course.courseUrl!);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Could not open URL')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.open_in_new, size: 14),
                  label: const Text('View Course',
                      style: TextStyle(fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    side: const BorderSide(color: Color(0xFF1E88E5)),
                    foregroundColor: const Color(0xFF1E88E5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 11, color: color, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Chip(
          label: Text(label, style: const TextStyle(fontSize: 11)),
          backgroundColor: selected
              ? const Color(0xFF1E88E5)
              : Colors.grey.shade200,
          labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.grey[700],
              fontWeight:
                  selected ? FontWeight.w600 : FontWeight.normal),
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}