// ignore_for_file: prefer_const_constructors, file_names
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
enum DayPeriod { am, pm}
extension TimeOfDayExtension on TimeOfDay {
  int get hourOfPeriod {
    if (hour == 0) return 12;
    if (hour == 12) return 12;
    return hour % 12;
  }

  DayPeriod get period => hour < 12 ? DayPeriod.am : DayPeriod.pm;
}
class RequestinterviewStep1PlanScreen extends StatefulWidget {
  final String receiverUid; // Add this to accept recipient's UID


  const RequestinterviewStep1PlanScreen({super.key, required this.receiverUid});

  @override
  State<RequestinterviewStep1PlanScreen> createState() =>
      _RequestinterviewStep1PlanScreenState();
}

class _RequestinterviewStep1PlanScreenState
    extends State<RequestinterviewStep1PlanScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  User? currentUser = FirebaseAuth.instance.currentUser;
  bool isSubmitting = false;

  // State to keep track of selected days
  List<String> selectedDays = [];
  final List<String> weekDays = [
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun"
  ];

  // Variables for time selection with initial values
  TimeOfDay _fromTime = TimeOfDay(hour: 17, minute: 30);
  TimeOfDay _toTime = TimeOfDay(hour: 18, minute: 0);
/* OLD TIME PICKER WITH HOUR AND MINUTES
  Future<TimeOfDay?> _selectTime(BuildContext context, TimeOfDay initialTime) async {
    return await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: Colors.lightBlue,
            onPrimary: Colors.white,
            surface: Colors.white70,
          ),
          timePickerTheme: TimePickerThemeData(
            dialBackgroundColor: Colors.lightBlue.shade50,
            hourMinuteTextColor: WidgetStateColor.resolveWith(
                  (states) => states.contains(MaterialState.selected)
                  ? Colors.black
                  : Colors.black,
            ),
          ),
        ),
        child: child!,
      ),
    );
  }
*/

  Future<TimeOfDay?> _selectHour(BuildContext context, TimeOfDay initialTime) async {
    TimeOfDay? selectedTime;
    await showDialog(
      context: context,
      builder: (context) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF53C4FE),
              onPrimary: Colors.white,
              surface: Colors.white70,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: AlertDialog(
            title: Text("Select Hour"),
            content: Container(
              width: double.maxFinite,
              height: 300,
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.5,
                ),
                itemCount: 24,
                itemBuilder: (context, index) {
                  final hour = index;
                  final isSelected = hour == initialTime.hour;
                  return InkWell(
                    onTap: () {
                      selectedTime = TimeOfDay(hour: hour, minute: 0);
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? Color(0xFF53C4FE) : Colors.lightBlue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          hour.toString().padLeft(2, '0'),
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
          ),
        );
      },
    );
    return selectedTime;
  }

  void _selectFromTimeHour() async {
    final picked = await _selectHour(context, _fromTime);
    if (picked != null) setState(() => _fromTime = picked);
  }

  void _selectToTimeHour() async {
    final picked = await _selectHour(context, _toTime);
    if (picked != null) setState(() => _toTime = picked);
  }


  Widget _buildPeriodToggle(Function setState, String period, String selectedPeriod) {
    bool isSelected = period == selectedPeriod;
    return ChoiceChip(
      label: Text(period),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => selectedPeriod = period);
      },
      selectedColor: const Color(0xFF53C4FE),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
        fontWeight: FontWeight.bold,
      ),
    );
  }


  // Replace your _selectHour12 function with this corrected version
// Replace your _selectHour12 function with this corrected version
  Future<TimeOfDay?> _selectHour12(BuildContext context, TimeOfDay initialTime) async {
    // Convert to 12-hour format
    int initialHour12 = initialTime.hourOfPeriod;
    String initialPeriod = initialTime.hour < 12 ? 'AM' : 'PM'; // Use direct comparison

    // Create state holders
    int selectedHour = initialHour12;
    String selectedPeriod = initialPeriod;

    TimeOfDay? result = await showDialog<TimeOfDay>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Center(child: Text("Select Hour")),
              content: Container(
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
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedPeriod == 'AM'
                                  ? Color(0xFF53C4FE)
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
                        SizedBox(width: 20),
                        InkWell(
                          onTap: () {
                            setStateDialog(() {
                              selectedPeriod = 'PM';
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedPeriod == 'PM'
                                  ? Color(0xFF53C4FE)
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
                    SizedBox(height: 20),

                    // Hour Grid
                    Expanded(
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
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
                                    ? Color(0xFF53C4FE)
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
                  child: Text("Cancel", style: TextStyle(color: Colors.grey)),
                ),
                TextButton(
                  onPressed: () {
                    // Convert back to 24-hour format
                    int hour24 = selectedPeriod == 'AM'
                        ? (selectedHour == 12 ? 0 : selectedHour)
                        : (selectedHour == 12 ? 12 : selectedHour + 12);

                    Navigator.pop(context, TimeOfDay(hour: hour24, minute: 0));
                  },
                  child: Text("OK", style: TextStyle(color: Color(0xFF53C4FE))),
                ),
              ],
            );
          },
        );
      },
    );

    return result;
  }

// Usage remains the same
void _selectFromTimeHour12() async {
  final picked = await _selectHour12(context, _fromTime);
  if (picked != null) setState(() => _fromTime = picked);
}

void _selectToTimeHour12() async {
  final picked = await _selectHour12(context, _toTime);
  if (picked != null) setState(() => _toTime = picked);
}


String _formatTime12(TimeOfDay time) {
    final hour = time.hourOfPeriod;
    final period = time.hour < 12 ? 'AM' : 'PM'; // Use direct hour comparison
    return '$hour $period';
  }

  void _showDaysSelection() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: EdgeInsets.all(16),
              height: 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Select Preferred Days",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    children: weekDays.map((day) {
                      bool isSelected = selectedDays.contains(day);
                      return ChoiceChip(
                        label: Text(day),
                        selected: isSelected,
                        onSelected: (selected) {
                          setModalState(() {
                            if (selected) {
                              selectedDays.add(day);
                            } else {
                              selectedDays.remove(day);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          setState(() {});
                        },
                        child: Container(
                          height: 45,
                          width: 130,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Center(
                            child: Text("OK",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        fontSize: 12,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submitRequest() async {
    if (isSubmitting) return; // Prevent double tap
    setState(() => isSubmitting = true);

    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('You must be logged in to submit a request.')),
        );
        setState(() => isSubmitting = false);
        return;
      }

      String requestDescription = _descriptionController.text.trim();
      if (selectedDays.isEmpty || requestDescription.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all required fields.')),
        );
        setState(() => isSubmitting = false);
        return;
      }

      // Check if a request already exists
      QuerySnapshot existingRef = await FirebaseFirestore.instance
          .collection('requests')
          .where('senderUid', isEqualTo: currentUser.uid)
          .where('receiverUid', isEqualTo: widget.receiverUid)
          .limit(1)
          .get();

      String requestId;
      if (existingRef.docs.isNotEmpty) {
        requestId = existingRef.docs.first.id;
      } else {
        DocumentReference requestRef =
            await FirebaseFirestore.instance.collection('requests').add({
          'preferredDays': selectedDays,
          'fromTime': '${_fromTime.hour}:${_fromTime.minute}',
          'toTime': '${_toTime.hour}:${_toTime.minute}',
          'description': requestDescription,
          'senderUid': currentUser.uid,
          'receiverUid': widget.receiverUid,
          'active': true,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
        requestId = requestRef.id;
      }
      String note = "You just created a request for a caregiver";
      createNotification(userId: currentUser.uid, note: note, page:"manage_request");
      note = "You have been requested by a customer.";
      createNotification(userId: widget.receiverUid, note: note, page:"manage_request");
      // Navigate to RequestManagerScreen after successful request submission
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => RequestManagerScreen(requestId: requestId)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit request: $e')),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Future<void> _selectFromTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _fromTime,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.lightBlue, // Button color
              onPrimary: Colors.white, // Text color on button
              surface: Colors.white70, // Background color for dialog
            ),
            timePickerTheme: TimePickerThemeData(
              dialBackgroundColor: Colors.lightBlue.shade50,
              hourMinuteTextColor: WidgetStateColor.resolveWith(
                  (states) => states.contains(MaterialState.selected)
                      ? Colors.black // Selected time color
                      : Colors.black),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _fromTime) {
      setState(() {
        _fromTime = picked;
      });
    }
  }

  Future<void> createNotification({
    required String userId,
    required String note,
    required String page,
    Map<String, dynamic>? others,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('notifications').add({
        'user_id': userId,
        'note': note,
        'page': page,
        'others': others ?? {},
        'created_at': Timestamp.now(),
        'seen': false,
      });
      print("Notification created successfully");
    } catch (e) {
      print("Failed to create notification: $e");
    }
  }

  Future<void> _selectToTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _toTime,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.lightBlue, // Button color
              onPrimary: Colors.white, // Text color on button
              surface: Colors.white70, // Background color for dialog
            ),
            timePickerTheme: TimePickerThemeData(
              dialBackgroundColor: Colors.lightBlue.shade50,
              hourMinuteTextColor: WidgetStateColor.resolveWith(
                  (states) => states.contains(MaterialState.selected)
                      ? Colors.black // Selected time color
                      : Colors.black),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _toTime) {
      setState(() {
        _toTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
          future: FirebaseFirestore.instance
              .collection('requests')
              .where('senderUid', isEqualTo: currentUser!.uid)
              .where('receiverUid', isEqualTo: widget.receiverUid)
              .get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return Center(
                  child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ));
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(child: Text("Error loading data"));
            }

            var existingRef = snapshot.data!;

            return Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: MediaQuery.of(context).padding.top + 20,
                    bottom: MediaQuery.of(context).padding.bottom + 16,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Image.asset(
                              AppTheme.isLightTheme
                                  ? ConstanceData.h31
                                  : ConstanceData.dh31,
                              height: 25,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Text(
                              "Cancel",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 30),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            Text("Create request",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(fontSize: 12)),
                            SizedBox(height: 10),
                            Text("Setup a Request",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                            SizedBox(height: 30),
                            Text(
                              "Preferred Days of the Week",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor,
                                  ),
                            ),
                            SizedBox(height: 10),
                            Row(
                              children: [
                                InkWell(
                                  onTap: _showDaysSelection,
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        ConstanceData.h42,
                                        height: 25,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        selectedDays.isEmpty
                                            ? "Select Days"
                                            : selectedDays.join(', '),
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(fontSize: 14),
                                      ),
                                    ]
                                  ),
                                ),

                              ],
                            ),
                            SizedBox(height: 5),
                            Divider(),
                            SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "From",
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(
                                              fontSize: 12,
                                              color: Theme.of(context)
                                                  .disabledColor,
                                            ),
                                      ),
                                      SizedBox(height: 10),
                                      InkWell(
                                        onTap: _selectFromTimeHour12,
                                        child: Row(
                                          children: [
                                            Image.asset(ConstanceData.b5, height: 20),
                                            SizedBox(width: 10),
                                            Text(_formatTime12(_fromTime)),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 5),
                                      Divider(),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "To",
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(
                                              fontSize: 12,
                                              color: Theme.of(context)
                                                  .disabledColor,
                                            ),
                                      ),
                                      SizedBox(height: 10),
                                      InkWell(
                                        onTap: _selectToTimeHour12,
                                        child: Row(
                                          children: [
                                            Image.asset(ConstanceData.b5, height: 20),
                                            SizedBox(width: 10),
                                            Text(_formatTime12(_toTime)),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 5),
                                      Divider(),
                                    ],
                                  ),
                                )
                              ],
                            ),
                            SizedBox(height: 15),
                            Text(
                              "Request Description",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor,
                                  ),
                            ),
                            SizedBox(height: 8),
                            MyTextCustomField(
                              controller: _descriptionController,
                              click: () {},
                              height: 100,
                              maxLines: 10,
                              labelText: 'Description about request',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please tell us briefly about request.';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10),
                    ],
                  ),
                ),
                Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.isLightTheme
                            ? Color.fromARGB(255, 231, 231, 231)
                            : Colors.transparent,
                        blurRadius: 6.0,
                        spreadRadius: 2.0,
                        offset: Offset(0.0, 0.0),
                      )
                    ],
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        /*Image.asset(
                    ConstanceData.h23,
                    height: 49,
                  ),*/
                        SizedBox(width: 10),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Edith Johnson",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold)),
                            SizedBox(height: 5),
                            /*Text("\$15-\$20/hr",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 12,
                              color: Theme.of(context).disabledColor))*/
                          ],
                        ),
                        Spacer(),
                        InkWell(
                          onTap: isSubmitting
                              ? null
                              : _submitRequest, // Prevents multiple taps
                          child: Container(
                            height: 45,
                            width: 130,
                            decoration: BoxDecoration(
                              color: isSubmitting
                                  ? Colors.grey
                                  : Theme.of(context).primaryColor,
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(15)),
                            ),
                            child: Center(
                              child: isSubmitting
                                  ? const CircularProgressIndicator(
                                      color: Colors
                                          .white) // Show loading indicator
                                  : Text(
                                      "Submit",
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                            fontSize: 12,
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 10),
              ],
            );
          }),
    );
  }
}
