import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateSearchField extends StatefulWidget {
  final Function(String) onDateSelected;
  final Function() onClear;
  final bool isSearching;

  const DateSearchField({
    Key? key,
    required this.onDateSelected,
    required this.onClear,
    required this.isSearching,
  }) : super(key: key);

  @override
  _DateSearchFieldState createState() => _DateSearchFieldState();
}

class _DateSearchFieldState extends State<DateSearchField> {
  final TextEditingController _controller = TextEditingController();

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2222),
    );

    if (picked != null) {
      String formattedDate = DateFormat('dd-MM-yyyy').format(picked);
      _controller.text = formattedDate;
      widget.onDateSelected(formattedDate);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      readOnly: true,
      onTap: _pickDate,
      decoration: InputDecoration(
        labelText: 'Search by Date',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: widget.isSearching
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _controller.clear();
                  widget.onClear();
                },
              )
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
      ),
    );
  }
}
