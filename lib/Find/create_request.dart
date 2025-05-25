// ignore_for_file: prefer_const_constructors, file_names
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:caremate/Widget/textfields.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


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
  final List<String> weekDays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

  // Variables for time selection with initial values
  TimeOfDay _fromTime = TimeOfDay(hour: 17, minute: 30);
  TimeOfDay _toTime = TimeOfDay(hour: 18, minute: 0);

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
          const SnackBar(content: Text('You must be logged in to submit a request.')),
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
        DocumentReference requestRef = await FirebaseFirestore.instance.collection('requests').add({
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

      // Navigate to RequestManagerScreen after successful request submission
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RequestManagerScreen(requestId: requestId)),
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
              hourMinuteTextColor: WidgetStateColor.resolveWith((states) =>
              states.contains(MaterialState.selected)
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
              hourMinuteTextColor: WidgetStateColor.resolveWith((states) =>
              states.contains(MaterialState.selected)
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
        future:  FirebaseFirestore
            .instance.collection('requests').where('senderUid', isEqualTo: currentUser!.uid)
          .where('receiverUid', isEqualTo: widget.receiverUid)
          .get() ,
        builder: (context, snapshot)
    {
      if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
        return Center(child: CircularProgressIndicator(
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
              top: MediaQuery
                  .of(context)
                  .padding
                  .top + 20,
              bottom: MediaQuery
                  .of(context)
                  .padding
                  .bottom + 16,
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
                        style: Theme
                            .of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                            fontSize: 12,
                            color: Theme
                                .of(context)
                                .primaryColor,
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
                          style: Theme
                              .of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(fontSize: 12)),
                      SizedBox(height: 10),
                      Text("Setup a Request",
                          style: Theme
                              .of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 30),
                      Text(
                        "Preferred Days of the Week",
                        style: Theme
                            .of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                          fontSize: 12,
                          color: Theme
                              .of(context)
                              .disabledColor,
                        ),
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          InkWell(
                            onTap: _showDaysSelection,
                            child: Image.asset(
                              ConstanceData.h42,
                              height: 25,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            selectedDays.isEmpty
                                ? "Select Days"
                                : selectedDays.join(', '),
                            style: Theme
                                .of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(fontSize: 14),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "From",
                                  style: Theme
                                      .of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                    fontSize: 12,
                                    color: Theme
                                        .of(context)
                                        .disabledColor,
                                  ),
                                ),
                                SizedBox(height: 10),
                                InkWell(
                                  onTap: _selectFromTime,
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        ConstanceData.b5,
                                        height: 20,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        _fromTime.format(context),
                                        style: Theme
                                            .of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(fontSize: 14),
                                      ),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "To",
                                  style: Theme
                                      .of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                    fontSize: 12,
                                    color: Theme
                                        .of(context)
                                        .disabledColor,
                                  ),
                                ),
                                SizedBox(height: 10),
                                InkWell(
                                  onTap: _selectToTime,
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        ConstanceData.b5,
                                        height: 20,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        _toTime.format(context),
                                        style: Theme
                                            .of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(fontSize: 14),
                                      ),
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
                        style: Theme
                            .of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                          fontSize: 12,
                          color: Theme
                              .of(context)
                              .disabledColor,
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
              color: Theme
                  .of(context)
                  .cardColor,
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
                          style: Theme
                              .of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 14, fontWeight: FontWeight.bold)),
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
    onTap: isSubmitting ? null : _submitRequest, // Prevents multiple taps
    child: Container(
    height: 45,
    width: 130,
    decoration: BoxDecoration(
    color: isSubmitting ? Colors.grey : Theme.of(context).primaryColor,
    borderRadius: const BorderRadius.all(Radius.circular(15)),
    ),
    child: Center(
    child: isSubmitting
    ? const CircularProgressIndicator(color: Colors.white) // Show loading indicator
        : Text(
    "Submit",
    style: Theme.of(context).textTheme.displayLarge!.copyWith(
    fontSize: 12,
    color: Colors.white,
    fontWeight: FontWeight.bold,
    ),
    ),
    ),
    ),
    ),
                  /*InkWell(
                    onTap: () async {


                      if (currentUser == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(
                              'You must be logged in to submit a request.')),
                        );
                        return;
                      }

                      String requestDescription = _descriptionController.text
                          .trim();

                      if (selectedDays.isEmpty || requestDescription.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(
                              'Please fill in all required fields.')),
                        );
                        return;
                      }


                      try {


                        String requestId;
                        if (existingRef.docs.isNotEmpty) {
                          // If a request already exists, return early
                          DocumentReference requestRef = existingRef.docs.first
                              .reference;
                          requestId = requestRef.id;
                        } else {
                          DocumentReference requestRef = await FirebaseFirestore
                              .instance.collection('requests').add({
                            'preferredDays': selectedDays,
                            'fromTime': '${_fromTime.hour}:${_fromTime.minute}',
                            'toTime': '${_toTime.hour}:${_toTime.minute}',
                            'description': requestDescription,
                            'senderUid': currentUser!.uid,
                            'receiverUid': widget.receiverUid,
                            'active': true,
                            'status': 'pending',
                            'createdAt': FieldValue.serverTimestamp(),
                          });
                          requestId = requestRef.id;
                        }

                        /*ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Request submitted successfully!')),
                        );*/

                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) =>
                              RequestManagerScreen(requestId: requestId)),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(
                              'Failed to submit request: $e')),
                        );
                      }
                    },
                    child: Container(
                      height: 45,
                      width: 130,
                      decoration: BoxDecoration(
                        color: Theme
                            .of(context)
                            .primaryColor,
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      child: Center(
                        child: Text("Submit",
                            style: Theme
                                .of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),*/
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
