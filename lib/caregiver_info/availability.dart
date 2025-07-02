import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:caremate/caregiver_info/background_check.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

enum DayPeriod { am, pm }

extension TimeOfDayExtension on TimeOfDay {
  int get hourOfPeriod {
    if (hour == 0) return 12;
    if (hour == 12) return 12;
    return hour % 12;
  }

  DayPeriod get period => hour < 12 ? DayPeriod.am : DayPeriod.pm;
}

class AvailabilityPage extends StatefulWidget {
  final String userUid;
  const AvailabilityPage({
    super.key,
    required this.userUid
  });

  @override
  State<AvailabilityPage> createState() => _AvailabilityPageState();
}

class _AvailabilityPageState extends State<AvailabilityPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _locationPreferenceController = TextEditingController();
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool? _travelWillingness;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Custom hour picker function
  Future<TimeOfDay?> _selectHour12(BuildContext context, TimeOfDay initialTime) async {
    // Convert to 12-hour format
    int initialHour12 = initialTime.hourOfPeriod;
    String initialPeriod = initialTime.hour < 12 ? 'AM' : 'PM';

    // Create state holders
    int selectedHour = initialHour12;
    String selectedPeriod = initialPeriod;

    TimeOfDay? result = await showDialog<TimeOfDay>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Center(child: Text("Select Hour")),
              content: SizedBox(
                width: double.maxFinite,
                height: 300,
                child: Column(
                  children: [
                    // AM/PM Toggle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            setStateDialog(() {
                              selectedPeriod = 'AM';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedPeriod == 'AM'
                                  ? const Color(0xFF53C4FE)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "AM",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: selectedPeriod == 'AM'
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        InkWell(
                          onTap: () {
                            setStateDialog(() {
                              selectedPeriod = 'PM';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedPeriod == 'PM'
                                  ? const Color(0xFF53C4FE)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "PM",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: selectedPeriod == 'PM'
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Hour Grid
                    Expanded(
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.5,
                        ),
                        itemCount: 12,
                        itemBuilder: (context, index) {
                          final hour = index + 1;
                          final isSelected = hour == selectedHour;
                          return InkWell(
                            onTap: () {
                              setStateDialog(() {
                                selectedHour = hour;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF53C4FE)
                                    : Colors.lightBlue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  hour.toString(),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
                ),
                TextButton(
                  onPressed: () {
                    // Convert back to 24-hour format
                    int hour24 = selectedPeriod == 'AM'
                        ? (selectedHour == 12 ? 0 : selectedHour)
                        : (selectedHour == 12 ? 12 : selectedHour + 12);

                    Navigator.pop(context, TimeOfDay(hour: hour24, minute: 0));
                  },
                  child: const Text("OK", style: TextStyle(color: Color(0xFF53C4FE))),
                ),
              ],
            );
          },
        );
      },
    );

    return result;
  }

  // Format time for display
  String _formatTime12(TimeOfDay time) {
    final hour = time.hourOfPeriod;
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour $period';
  }

  // Select start time
  void _selectStartTime() async {
    final picked = await _selectHour12(
        context,
        _startTime ?? const TimeOfDay(hour: 9, minute: 0)
    );
    if (picked != null) setState(() => _startTime = picked);
  }

  // Select end time
  void _selectEndTime() async {
    final picked = await _selectHour12(
        context,
        _endTime ?? const TimeOfDay(hour: 17, minute: 0)
    );
    if (picked != null) setState(() => _endTime = picked);
  }

  Future<void> _loadUserData() async {
    var box = await Hive.openBox('userData_${widget.userUid}');
    final userData = Map<String, dynamic>.from(box.get('availabilityData', defaultValue: {}));
    if (userData.isNotEmpty) {
      setState(() {
        if (userData['workingHours'] != null) {
          final start = userData['workingHours']['start_time'];
          final end = userData['workingHours']['end_time'];

          // Parse time and set minutes to 0
          _startTime = TimeOfDay(
            hour: int.parse(start.split(':')[0]),
            minute: 0,
          );
          _endTime = TimeOfDay(
            hour: int.parse(end.split(':')[0]),
            minute: 0,
          );
        }

        _locationPreferenceController.text = userData['locationPreferences'] ?? '';
        _travelWillingness = userData['travelWillingness'] == 'true';
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> saveAvailabilityData() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      var box = await Hive.openBox('userData_${widget.userUid}');

      Map<String, dynamic> availabilityData = {
        'workingHours': (_startTime != null && _endTime != null)
            ? {
          // Save time with minutes set to 00
          'start_time': '${_startTime!.hour}:00',
          'end_time': '${_endTime!.hour}:00'
        }
            : '',
        'locationPreferences': _locationPreferenceController.text,
        'travelWillingness': _travelWillingness.toString(),
      };

      await box.put('availabilityData', availabilityData);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BackgroundChecksPage(userUid: widget.userUid),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        )),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Availability'),
        surfaceTintColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Step 3 of 7",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Provide details about your availability.",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),

                // Working Hours Section - Updated with custom hour picker
                const Text(
                  "Working Hours",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Start Time", style: TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: _selectStartTime,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time, size: 20, color: Colors.grey),
                                  const SizedBox(width: 3),
                                  Text(
                                    _startTime != null
                                        ? _formatTime12(_startTime!)
                                        : "Select Time",
                                    style: TextStyle(
                                      color: _startTime != null ? Colors.black : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("End Time", style: TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: _selectEndTime,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time, size: 20, color: Colors.grey),
                                  const SizedBox(width: 3),
                                  Text(
                                    _endTime != null
                                        ? _formatTime12(_endTime!)
                                        : "Select Time",
                                    style: TextStyle(
                                      color: _endTime != null ? Colors.black : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Location Preference
                const Text(
                  "Location Preference",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                FormField<String>(
                  initialValue: _locationPreferenceController.text.isEmpty
                      ? 'none'
                      : _locationPreferenceController.text,
                  validator: (value) {
                    if (value == null || value == 'none' || value.isEmpty) {
                      return 'Please select a location preference';
                    }
                    return null;
                  },
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownMenu(
                        controller: _locationPreferenceController,
                        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        width: MediaQuery.of(context).size.width - 30,
                        initialSelection: field.value,
                        dropdownMenuEntries: const [
                          DropdownMenuEntry(value: "none", label: 'Select Location'),
                          DropdownMenuEntry(value: "Nearby", label: 'Nearby'),
                          DropdownMenuEntry(value: "Within City", label: 'Within City'),
                          DropdownMenuEntry(value: "Anywhere", label: 'Anywhere'),
                        ],
                        onSelected: (value) {
                          field.didChange(value);
                        },
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            field.errorText!,
                            style: TextStyle(color: Colors.red[700], fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Travel Willingness
                const Text(
                  "Travel Willingness",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                FormField<bool>(
                  initialValue: _travelWillingness ?? false,
                  validator: (value) {
                    if (value != true) {
                      return 'Travel willingness is required';
                    }
                    return null;
                  },
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: field.value,
                            activeColor: const Color(0xFF53C4FE),
                            onChanged: (val) {
                              field.didChange(val);
                              setState(() => _travelWillingness = val);
                            },
                          ),
                          const Text('Willing to Travel'),
                        ],
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            field.errorText!,
                            style: TextStyle(color: Colors.red[700], fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Next Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saveAvailabilityData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF53C4FE),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}