import 'package:flutter/material.dart';

class MultiSelectDropdown extends StatefulWidget {
  final List<Map<String, String>> options;
  final String selectOption;
  final TextEditingController textController;
  final String allSelected; // comma-separated values

  const MultiSelectDropdown({
    required this.options,
    required this.selectOption,
    required this.textController,
    required this.allSelected,
    Key? key,
  }) : super(key: key);

  @override
  _MultiSelectDropdownState createState() => _MultiSelectDropdownState();
}

class _MultiSelectDropdownState extends State<MultiSelectDropdown> {
  final List<String> _selectedValues = [];

  @override
  void initState() {
    super.initState();
    // Parse initial selections from allSelected
    if (widget.allSelected.isNotEmpty) {
      _selectedValues.addAll(widget.allSelected
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty));
    }
    // Initialize textController
    widget.textController.text = _selectedValues.join(", ");
  }

  void _showMultiSelectDialog() {
    // Temporary list to store selected values during dialog interaction
    List<String> tempSelectedValues = List.from(_selectedValues);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Options'),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return SingleChildScrollView(
                child: Column(
                  children: widget.options.map((item) {
                    return CheckboxListTile(
                      title: Text(item['label']!),
                      value: tempSelectedValues.contains(item['value']),
                      onChanged: (bool? checked) {
                        setDialogState(() {
                          if (checked == true) {
                            tempSelectedValues.add(item['value']!);
                          } else {
                            tempSelectedValues.remove(item['value']!);
                          }
                        });
                      },
                      activeColor: Colors.lightBlue,
                    );
                  }).toList(),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedValues
                    ..clear()
                    ..addAll(tempSelectedValues);
                  widget.textController.text = _selectedValues.join(", ");
                });
                Navigator.of(context).pop();
              },
              child: const Text('OK', style: TextStyle(color: Colors.lightBlue)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Display the current selections
        RichText(
          text: TextSpan(
            text: 'Selected: ',
            style: const TextStyle(color: Colors.black),
            children: _selectedValues.map((value) {
              final label = widget.options
                  .firstWhere((item) => item['value'] == value)['label'];
              return TextSpan(
                text: '$label, ',
                style: const TextStyle(
                  color: Colors.lightBlue,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _showMultiSelectDialog,
          style: ElevatedButton.styleFrom(
            side: const BorderSide(color: Colors.blue, width: 2),
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
          ),
          child: Text(widget.selectOption),
        ),
      ],
    );
  }
}