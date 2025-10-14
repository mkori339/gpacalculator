// widgets/add_edit_course_dialog.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AddEditCourseDialog extends StatefulWidget {
  final bool isEdit;
  final String? courseName;
  final double? creditValue;
  final int? gradeValue;
  final Function(String, double, int) onSave;

  const AddEditCourseDialog({
    Key? key,
    required this.isEdit,
    this.courseName,
    this.creditValue,
    this.gradeValue,
    required this.onSave,
  }) : super(key: key);

  @override
  _AddEditCourseDialogState createState() => _AddEditCourseDialogState();
}

class _AddEditCourseDialogState extends State<AddEditCourseDialog> {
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
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      elevation: 10,
      title: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15),
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const FaIcon(FontAwesomeIcons.bookOpen, color: Colors.white, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.isEdit ? 'Edit Course' : 'Add New Course to Calculator',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
      titlePadding: EdgeInsets.zero,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextFormField(
                label: 'Course Name',
                icon: FontAwesomeIcons.pencilAlt,
                initialValue: _courseName,
                onSaved: (value) => _courseName = value!,
              ),
              const SizedBox(height: 16),
              _buildNumberFormField(
                label: 'Credit Value',
                icon: FontAwesomeIcons.balanceScale,
                initialValue: _creditValue,
                onSaved: (value) => _creditValue = double.parse(value!),
              ),
                const SizedBox(height: 16),
              _buildGradeDropdown(),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.all(16),
      actions: [
        Center(
          child: ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _formKey.currentState!.save();
                widget.onSave(_courseName, _creditValue, _gradeValue);
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FaIcon(
                  widget.isEdit ? FontAwesomeIcons.save : FontAwesomeIcons.plusCircle,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.isEdit ? 'Update Course' : 'Add Course',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextFormField({
    required String label,
    required IconData icon,
    required String initialValue,
    required Function(String?) onSaved,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: FaIcon(icon, color: Theme.of(context).primaryColor, size: 20),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a course name';
        }
        return null;
      },
      onSaved: onSaved,
    );
  }

  Widget _buildNumberFormField({
    required String label,
    required IconData icon,
    required double initialValue,
    required Function(String?) onSaved,
  }) {
    return TextFormField(
      initialValue: initialValue.toStringAsFixed(0),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: FaIcon(icon, color: Theme.of(context).primaryColor, size: 20),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty || double.tryParse(value) == null) {
          return 'Please enter a valid credit value';
        }
        if (double.parse(value) <= 0) {
          return 'Credit value must be positive';
        }
        return null;
      },
      onSaved: onSaved,
    );
  }

  Widget _buildGradeDropdown() {
    return DropdownButtonFormField<int>(
      value: _gradeValue,
      decoration: InputDecoration(
        labelText: 'Select Grade',
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: FaIcon(FontAwesomeIcons.graduationCap, color: Theme.of(context).primaryColor, size: 20),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
        ),
      ),
      items: const [
        DropdownMenuItem(value: 5, child: Text('A')),
        DropdownMenuItem(value: 4, child: Text('B+')),
        DropdownMenuItem(value: 3, child: Text('B')),
        DropdownMenuItem(value: 2, child: Text('C')),
        DropdownMenuItem(value: 1, child: Text('D')),
        DropdownMenuItem(value: 0, child: Text('E')),
      ],
      onChanged: (value) {
        setState(() {
          _gradeValue = value!;
        });
      },
    );
  }
}