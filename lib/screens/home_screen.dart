// screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Removed: import 'package:sweet_alert_dialog/sweet_alert_dialog.dart';
import '../providers/gpa_provider.dart';
import '../widgets/add_edit_course_dialog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final gpaProvider = Provider.of<GpaProvider>(context);

    return Scaffold(
      appBar:AppBar(
  elevation: 0,
  backgroundColor: Colors.transparent,
  flexibleSpace: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF0D6EFD), Color(0xFF0DCaf0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  ),
  title: const Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.school, color: Colors.white, size: 28),
      SizedBox(width: 10),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GRADE POINT AVERAGE (CLT)',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          Text(
            'Academic Dashboard',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ],
  ),
),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            Container(
               width: MediaQuery.of(context).size.width*0.5,
  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(20.0),
    gradient: const LinearGradient(
      colors: [Color(0xFF0D6EFD), Color(0xFF0DCaf0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 10,
        offset: const Offset(0, 5),
      ),
    ],
  ),
  child: Center(
    child: Text(
      'you gpa : ${gpaProvider.gpa.toStringAsFixed(2)}',
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 18,
      ),
      
    ),
  ),
),
            const SizedBox(height: 20),
            Expanded(
              child: gpaProvider.hasCourses
                  ? _buildCourseTable(context, gpaProvider)
                  : _buildEmptyState(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(
          context: context,
          builder: (context) => AddEditCourseDialog(
            isEdit: false,
            onSave: (name, credit, grade) {
              gpaProvider.addCourse(name, credit, grade);
            },
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // Widget _buildHeaderCard(BuildContext context) {
  //   return Card(
  //     elevation: 5,
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
  //     child: Container(
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(15.0),
  //         gradient: LinearGradient(
  //           colors: [Theme.of(context).primaryColor, Theme.of(context).hintColor],
  //           begin: Alignment.topLeft,
  //           end: Alignment.bottomRight,
  //         ),
  //       ),
  //       padding: const EdgeInsets.all(20),
  //       child: const Center(
  //         child: Text(
  //           'GPA Calculator - UDOM',
  //           style: TextStyle(
  //             fontSize: 22,
  //             fontWeight: FontWeight.bold,
  //             color: Colors.white,
  //             letterSpacing: 1.2,
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildCourseTable(BuildContext context, GpaProvider gpaProvider) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: const {
            0: FlexColumnWidth(0.5),
            1: FlexColumnWidth(2.5),
            2: FlexColumnWidth(1.0),
            3: FlexColumnWidth(1.0),
            4: FlexColumnWidth(2.0),
          },
          children: [
            _buildTableHeader(),
            ...List.generate(gpaProvider.courses.length, (index) {
              final course = gpaProvider.courses[index];
              return _buildTableRow(
                context,
                index + 1,
                course.name,
                course.credit.toStringAsFixed(1),
                course.gradeLetter,
                () => _handleEdit(context, index, gpaProvider),
                () => _handleDelete(context, index, course.name, gpaProvider),
              );
            }),
          ],
        ),
      ),
    );
  }

  TableRow _buildTableHeader() {
    return TableRow(
      decoration: const BoxDecoration(
        color: Color(0xFF0D6EFD),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      children: [
        _tableCellHeader('N'),
        _tableCellHeader('Course'),
        _tableCellHeader('Credit'),
        _tableCellHeader('Grade'),
        _tableCellHeader('Action'),
      ],
    );
  }

  static Widget _tableCellHeader(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.only(top: 12.0, bottom: 12.0,left: 3,right: 3),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  TableRow _buildTableRow(BuildContext context, int sn, String name, String credit, String grade, VoidCallback onEdit, VoidCallback onDelete) {
    return TableRow(
      decoration: BoxDecoration(
        color: sn % 2 == 0 ? Colors.white : Colors.blue.withOpacity(0.05),
      ),
      children: [
        _tableCell(sn.toString()),
        _tableCell(name.toUpperCase()),
        _tableCell(credit),
        _tableCell(grade),
        TableCell(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: onEdit,
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: onDelete,
                  tooltip: 'Delete',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Widget _tableCell(String text) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
  padding: const EdgeInsets.all(20.0),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15.0),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 10,
        offset: const Offset(0, 5),
      ),
    ],
  ),
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      // Instructions Section
      Icon(Icons.school, size: 80, color: Color.fromARGB(255, 13, 110, 253)
            ),      const SizedBox(height: 20),
      Text(
        'Welcome to GPA Calculator!',
        style: TextStyle(
          color: const Color.fromARGB(255, 13, 110, 253),
          fontWeight: FontWeight.bold,
          fontSize: 26,
        ),
      ),
      const SizedBox(height: 10),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.0),
        child: Text(
          'Start adding your courses by clicking the plus button below. Then,  GPA will be displayed at the top view.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Colors.blueGrey,
          ),
        ),
      ),
      const SizedBox(height: 30),
      // Programmer Details Section
      Container(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        child: const Text(
          'Developed by Hafidhi Mkori::255785226584',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  ),
);

  }

  void _handleEdit(BuildContext context, int index, GpaProvider gpaProvider) {
    final course = gpaProvider.courses[index];
    showDialog(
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

  Future<void> _handleDelete(BuildContext context, int index, String name, GpaProvider gpaProvider) async {
    // Replaced SweetAlert with a standard AlertDialog
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Are you sure?'),
        content: Text('You want to delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.red,
            ),
            child: const Text('Yes, delete it!'),
          ),
        ],
      ),
    );

        if (result == true) {
          gpaProvider.removeCourse(index);
        }
      }
    }