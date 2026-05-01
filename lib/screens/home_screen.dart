import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/gpa_provider.dart';
import '../widgets/add_edit_course_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isReady = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final gpaProvider = context.watch<GpaProvider>();
    final totalCredits = gpaProvider.courses.fold<double>(
      0,
      (sum, course) => sum + course.credit,
    );
    final topGrade = gpaProvider.hasCourses
        ? gpaProvider.courses
              .reduce(
                (best, current) => current.grade > best.grade ? current : best,
              )
              .gradeLetter
        : '--';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: AnimatedScale(
          scale: _isReady ? 1 : 0.92,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutBack,
          child: FloatingActionButton.extended(
            onPressed: () => _showAddCourseDialog(context, gpaProvider),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Course'),
          ),
        ),
        body: Stack(
          children: [
            const Positioned.fill(child: _DashboardBackground()),
            Positioned(
              top: 180,
              right: -60,
              child: _GlowBubble(
                size: 220,
                color: colorScheme.primary.withValues(alpha: isDark ? 0.08 : 0.12),
              ),
            ),
            Positioned(
              top: 420,
              left: -90,
              child: _GlowBubble(
                size: 190,
                color: colorScheme.secondary.withValues(alpha: isDark ? 0.08 : 0.12),
              ),
            ),
            Positioned(
              bottom: 60,
              right: -70,
              child: _GlowBubble(
                size: 180,
                color: colorScheme.tertiary.withValues(alpha: isDark ? 0.08 : 0.13),
              ),
            ),
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _DashboardHeaderDelegate(
                    topPadding: MediaQuery.of(context).padding.top,
                    gpa: gpaProvider.gpa,
                    totalCredits: totalCredits,
                    courseCount: gpaProvider.courses.length,
                    topGrade: topGrade,
                    isReady: _isReady,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
                  sliver: SliverToBoxAdapter(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 450),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: gpaProvider.hasCourses
                          ? _buildCourseList(context, gpaProvider)
                          : _buildEmptyState(context),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseList(BuildContext context, GpaProvider gpaProvider) {
    return Column(
      key: const ValueKey('course-list'),
      children: [
        for (final entry in gpaProvider.courses.asMap().entries) ...[
          _buildCourseCard(context, entry.key, entry.value, gpaProvider),
          if (entry.key != gpaProvider.courses.length - 1)
            const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _buildCourseCard(
    BuildContext context,
    int index,
    Course course,
    GpaProvider gpaProvider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final gradeColor = _gradeColor(course.grade);

    return TweenAnimationBuilder<double>(
      key: ValueKey('${course.name}-$index-${course.grade}-${course.credit}'),
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: isDark ? 0.8 : 0.95),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: gradeColor.withValues(alpha: isDark ? 0.2 : 0.14),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black26 : const Color(0x0A000000),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [gradeColor, gradeColor.withValues(alpha: 0.72)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      _courseInitials(course.name),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.name.trim(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 17,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatCredit(course.credit)} credit unit${course.credit == 1 ? '' : 's'}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: gradeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    course.gradeLetter,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: gradeColor,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _DetailChip(
                  icon: Icons.tag_rounded,
                  label: 'Course ${index + 1}',
                ),
                _DetailChip(
                  icon: Icons.functions_rounded,
                  label:
                      'GP: ${(course.credit * course.grade).toStringAsFixed(1)}',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _handleEdit(context, index, gpaProvider),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () =>
                        _handleDelete(context, index, course.name, gpaProvider),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Delete'),
                    style: FilledButton.styleFrom(
                      foregroundColor: const Color(0xFFE05252),
                      backgroundColor: const Color(0xFFE05252).withValues(alpha: 0.1),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      key: const ValueKey('empty-state'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0A000000),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        colorScheme.primary.withValues(alpha: 0.1),
                        colorScheme.secondary.withValues(alpha: 0.1),
                      ]
                    : [
                        const Color(0xFFEAF1FF),
                        const Color(0xFFE6FFF6),
                        const Color(0xFFFFF3DD),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colorScheme.primary, colorScheme.secondary],
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.auto_graph_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('No courses yet', style: theme.textTheme.titleLarge?.copyWith(fontSize: 20)),
                const SizedBox(height: 8),
                Text(
                  'Start adding courses to track your GPA performance.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Getting Started', style: theme.textTheme.titleMedium?.copyWith(fontSize: 15)),
          const SizedBox(height: 12),
          const _ChecklistRow(
            icon: Icons.check_circle_rounded,
            text: 'Enter course name, credits, and grade.',
          ),
          const SizedBox(height: 10),
          const _ChecklistRow(
            icon: Icons.check_circle_rounded,
            text: 'Track your GPA updates in real-time.',
          ),
           const SizedBox(height: 10),
          const _ChecklistRow(
            icon: Icons.check_circle_rounded,
            text: 'enjoy the moment ...',
          ),
        ],
      ),
    );
  }

  Future<void> _showAddCourseDialog(
    BuildContext context,
    GpaProvider gpaProvider,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => AddEditCourseDialog(
        isEdit: false,
        onSave: (name, credit, grade) {
          gpaProvider.addCourse(name, credit, grade);
        },
      ),
    );
  }

  void _handleEdit(BuildContext context, int index, GpaProvider gpaProvider) {
    final course = gpaProvider.courses[index];
    showDialog<void>(
      context: context,
      builder: (context) => AddEditCourseDialog(
        isEdit: true,
        courseName: course.name,
        creditValue: course.credit,
        gradeValue: course.grade,
        onSave: (name, credit, grade) {
          gpaProvider.updateCourse(index, name, credit, grade);
        },
      ),
    );
  }

  Future<void> _handleDelete(
    BuildContext context,
    int index,
    String name,
    GpaProvider gpaProvider,
  ) async {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: EdgeInsets.zero,
          contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          title: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD14343), Color(0xFFFF9A6C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              children: [
                Container(
                  height: 38,
                  width: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Delete Course',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 17,
                    ),
                  ),
                ),
              ],
            ),
          ),
          content: Text(
            'Remove "$name"? This action cannot be undone.',
            style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFD14343),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (result == true) {
      gpaProvider.removeCourse(index);
    }
  }

  String _formatCredit(double value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);
  }

  String _courseInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      return 'CR';
    }

    if (parts.length == 1) {
      final single = parts.first;
      return single.length <= 2
          ? single.toUpperCase()
          : single.substring(0, 2).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Color _gradeColor(int grade) {
    switch (grade) {
      case 5:
        return const Color(0xFF18C29C);
      case 4:
        return const Color(0xFF1F6FEB);
      case 3:
        return const Color(0xFFFFA94D);
      case 2:
        return const Color(0xFFF97316);
      case 1:
        return const Color(0xFFE05252);
      case 0:
        return const Color(0xFF7B879D);
      default:
        return const Color(0xFF1F6FEB);
    }
  }
}

class _DashboardHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _DashboardHeaderDelegate({
    required this.topPadding,
    required this.gpa,
    required this.totalCredits,
    required this.courseCount,
    required this.topGrade,
    required this.isReady,
  });

  final double topPadding;
  final double gpa;
  final double totalCredits;
  final int courseCount;
  final String topGrade;
  final bool isReady;

  @override
  double get minExtent => topPadding + 172;

  @override
  double get maxExtent => topPadding + 172;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.fromLTRB(20, topPadding + 6, 20, 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark 
              ? [const Color(0xFF133C9A), const Color(0xFF1F6FEB)]
              : [const Color(0xFF133C9A), const Color(0xFF1F6FEB), const Color(0xFF18C29C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF133C9A).withValues(alpha: 0.2),
              blurRadius: 25,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: isReady ? 1 : 0),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            'GPA',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.84),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: gpa),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Text(
                              value.toStringAsFixed(2),
                              style: theme.textTheme.displaySmall?.copyWith(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Scale',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.76),
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          '5.00',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = (constraints.maxWidth - 20) / 3;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _MetricChip(
                          icon: Icons.menu_book_rounded,
                          label: 'Courses',
                          value: '$courseCount',
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _MetricChip(
                          icon: Icons.stacked_bar_chart_rounded,
                          label: 'Credits',
                          value: totalCredits % 1 == 0
                              ? totalCredits.toInt().toString()
                              : totalCredits.toStringAsFixed(1),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _MetricChip(
                          icon: Icons.workspace_premium_rounded,
                          label: 'Best',
                          value: topGrade,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _DashboardHeaderDelegate oldDelegate) {
    return topPadding != oldDelegate.topPadding ||
        gpa != oldDelegate.gpa ||
        totalCredits != oldDelegate.totalCredits ||
        courseCount != oldDelegate.courseCount ||
        topGrade != oldDelegate.topGrade ||
        isReady != oldDelegate.isReady;
  }
}

class _DashboardBackground extends StatelessWidget {
  const _DashboardBackground();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF181825), const Color(0xFF11111B)]
              : [const Color(0xFFF5F8FF), const Color(0xFFF2FBF7), const Color(0xFFFFF8EF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }
}

class _GlowBubble extends StatelessWidget {
  const _GlowBubble({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color, blurRadius: 80, spreadRadius: 24)],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.74),
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? theme.colorScheme.surface : const Color(0xFFF5F8FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: isDark ? theme.colorScheme.primary : const Color(0xFF5B6578)),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? theme.colorScheme.onSurface : const Color(0xFF42516C),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13)),
        ),
      ],
    );
  }
}
