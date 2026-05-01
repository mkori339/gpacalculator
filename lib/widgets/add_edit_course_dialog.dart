import 'package:flutter/material.dart';

class AddEditCourseDialog extends StatefulWidget {
  const AddEditCourseDialog({
    super.key,
    required this.isEdit,
    this.courseName,
    this.creditValue,
    this.gradeValue,
    required this.onSave,
  });

  final bool isEdit;
  final String? courseName;
  final double? creditValue;
  final int? gradeValue;
  final Function(String, double, int) onSave;

  @override
  State<AddEditCourseDialog> createState() => _AddEditCourseDialogState();
}

class _AddEditCourseDialogState extends State<AddEditCourseDialog> {
  static const Map<int, String> _gradeOptions = {
    5: 'A',
    4: 'B+',
    3: 'B',
    2: 'C',
    1: 'D',
    0: 'E',
  };

  final _formKey = GlobalKey<FormState>();
  late String _courseName;
  late double _creditValue;
  late int _gradeValue;

  @override
  void initState() {
    super.initState();
    _courseName = widget.courseName ?? '';
    _creditValue = widget.creditValue ?? 0;
    _gradeValue = widget.gradeValue ?? 5;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : const Color(0x1A000000),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.primary,
                        colorScheme.primary.withValues(alpha: 0.8),
                        colorScheme.secondary,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          widget.isEdit
                              ? Icons.edit_note_rounded
                              : Icons.library_add_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.isEdit ? 'Update Course' : 'Add Course',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextFormField(
                          context: context,
                          label: 'Course Name',
                          hintText: 'e.g. Data Structures',
                          icon: Icons.menu_book_rounded,
                          initialValue: _courseName,
                          onSaved: (value) => _courseName = value!.trim(),
                        ),
                        const SizedBox(height: 16),
                        _buildNumberFormField(
                          context: context,
                          label: 'Credit Value',
                          hintText: 'e.g. 3.0',
                          icon: Icons.calculate_rounded,
                          initialValue: _creditValue,
                          onSaved: (value) =>
                              _creditValue = double.parse(value!),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Grade',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _gradeOptions.entries.map((entry) {
                            final isSelected = _gradeValue == entry.key;
                            final gradeColor = _gradeColor(entry.key);

                            return ChoiceChip(
                              label: Text(entry.value),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() {
                                  _gradeValue = entry.key;
                                });
                              },
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? gradeColor
                                    : theme.textTheme.bodyMedium?.color,
                                fontWeight: FontWeight.w700,
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? gradeColor.withValues(alpha: 0.45)
                                    : colorScheme.outline,
                              ),
                              backgroundColor: isDark
                                  ? colorScheme.surface
                                  : const Color(0xFFF8FAFD),
                              selectedColor: gradeColor.withValues(alpha: 0.16),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _saveCourse,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                            widget.isEdit ? 'Update' : 'Save',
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
      ),
    );
  }

  Widget _buildTextFormField({
    required BuildContext context,
    required String label,
    required String hintText,
    required IconData icon,
    required String initialValue,
    required FormFieldSetter<String> onSaved,
  }) {
    final theme = Theme.of(context);
    return TextFormField(
      initialValue: initialValue,
      textCapitalization: TextCapitalization.words,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: theme.colorScheme.primary, size: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter a course name';
        }
        return null;
      },
      onSaved: onSaved,
    );
  }

  Widget _buildNumberFormField({
    required BuildContext context,
    required String label,
    required String hintText,
    required IconData icon,
    required double initialValue,
    required FormFieldSetter<String> onSaved,
  }) {
    final theme = Theme.of(context);
    final initialText = initialValue % 1 == 0
        ? initialValue.toInt().toString()
        : initialValue.toString();

    return TextFormField(
      initialValue: initialText == '0' ? '' : initialText,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: theme.colorScheme.primary, size: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter a credit value';
        }
        final parsed = double.tryParse(value);
        if (parsed == null) {
          return 'Please enter a valid number';
        }
        if (parsed <= 0) {
          return 'Credit value must be positive';
        }
        return null;
      },
      onSaved: onSaved,
    );
  }

  void _saveCourse() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    _formKey.currentState?.save();
    widget.onSave(_courseName, _creditValue, _gradeValue);
    Navigator.of(context).pop();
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
