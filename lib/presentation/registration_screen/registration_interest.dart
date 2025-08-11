
import 'package:flutter/material.dart';
import 'package:mobile_travel_app/core/app_export.dart'; 

import 'package:mobile_travel_app/presentation/registration_screen/registration_style.dart';


class RegistrationInterest extends StatefulWidget {
  final String name;
  final String password;

  RegistrationInterest({
    Key? key,
    required this.name, 
    required this.password,
  }) : super(key: key);

  @override
  _RegistrationInterestState createState() => _RegistrationInterestState();
}

class _RegistrationInterestState extends State<RegistrationInterest> {

  String selectedBudget = '';
  String selectedInterest = '';
  double exactBudget = 0;
  double sliderMin = 0;
  double sliderMax = 0;
  bool showSlider = false;

  // Future<void> submitRegistration({
  //   required String name,
  //   // required String email,
  //   required String password,
  //   required String interest,
  //   required String budget,
  // }) async {
  //   final url = Uri.parse('http://167.172.73.168:8081/api/account/sign-up');

  //   final body = jsonEncode({
  //     "data": {
  //       "username": name, // Assuming `name` is the username
  //       "password": password,
  //       "role": "USER",
  //       "status": "active",
  //       "interests": interest,
  //       "budgetAmount": exactBudget
  //     }
  //   });


  // print('📤 Sending data to server:');
  // print('URL: $url');
  // print('📩 Response body: $body');

  // final response = await http.post(
  // url,
  // headers: {'Content-Type': 'application/json'},
  // body: body,
  // );
  //   if (response.statusCode == 200 || response.statusCode == 201) {
  //     AwesomeDialog(
  //       context: context,
  //       dialogType: DialogType.success,
  //       animType: AnimType.rightSlide,
  //       title: 'Success',
  //       desc: 'Registration successful! ',
  //       btnOkOnPress: () {
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => LoginScreen()),
  //         );
  //       },
  //     ).show();
  //   } else {
  //     print("❌ Registration failed: ${response.statusCode}");
  //     print("Body: ${response.body}");
  //     AwesomeDialog(
  //       context: context,
  //       dialogType: DialogType.error,
  //       animType: AnimType.rightSlide,
  //       title: 'Registration Failed',
  //       desc: 'Registration failed. Please try again.',
  //       btnOkOnPress: () {},
  //     ).show();

  //   }
  // }

  final List<Map<String, String>> interests = [
    {
      'title': 'Nature',
      'image': 'assets/images/nature.jpg', // Replace with your asset paths
    },
    {
      'title': 'Historical',
      'image': 'assets/images/history.jpg',
    },
    {
      'title': 'Leisure',
      'image': 'assets/images/leisure.jpg',
    },
    {
      'title': 'Urban',
      'image': 'assets/images/urban.jpg',
    },
  ];

  final Set<int> selectedIndexes = {};

  void toggleSelection(int index) {
    setState(() {
      if (selectedIndexes.contains(index)) {
        selectedIndexes.remove(index);
      } else {
        selectedIndexes.add(index);
      }
    });
  }

  // final List<String> budgetOptions = [
  //     'budget',     // e.g., < RM500
  //     'mid-range',  // RM500–RM1500
  //     'luxury',     // > RM1500
  //   ];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Select your interests',
                  style: TextStyleHelper.instance.headline30SemiBoldInter
                            .copyWith(height: 1.23),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
              height: MediaQuery.of(context).size.height * 0.9, // adjust as needed
              child: GridView.builder(
                padding: EdgeInsets.zero,
                itemCount: interests.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.52,
                ),
                itemBuilder: (context, index) {
                  final item = interests[index];
                  final isSelected = selectedIndexes.contains(index);

                  return GestureDetector(
                    onTap: () {
                      toggleSelection(index);

                      if (selectedIndexes.isNotEmpty) {
                        final selectedInterests = selectedIndexes
                            .map((i) => interests[i]['title']!)
                            .toList();

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StyleSelectionPage(
                              name: widget.name,
                              password: widget.password,
                              selectedInterests: selectedInterests,
                            ),
                          ),
                        );
                      }
                    },
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            item['image']!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                        if (isSelected)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                            ),
                            width: double.infinity,
                            child: Text(
                              item['title']!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),

              // GridView.builder(
              //   shrinkWrap: true,
              //   physics: NeverScrollableScrollPhysics(),
              //     itemCount: interests.length,
              //     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              //       crossAxisCount: 2,
              //       mainAxisSpacing: 16,
              //       crossAxisSpacing: 16,
              //       childAspectRatio: 0.52,
              //     ),
              //     itemBuilder: (context, index) {
              //       final item = interests[index];
              //       final isSelected = selectedIndexes.contains(index);

              //       return GestureDetector(
                      // onTap: () => toggleSelection(index),
                      // child: Stack(
                      //   children: [
                      //     ClipRRect(
                      //       borderRadius: BorderRadius.circular(16),
                      //       child: Image.asset(
                      //         item['image']!,
                      //         fit: BoxFit.cover,
                      //         width: double.infinity,
                      //         height: double.infinity,
                      //       ),
                      //     ),
                      //     if (isSelected)
                      //     Container(
                      //         decoration: BoxDecoration(
                      //           color: Colors.black.withOpacity(0.4),
                      //           borderRadius: BorderRadius.circular(16),
                      //         ),
                      //       ),
                      //     Align(
                      //       alignment: Alignment.bottomCenter,
                      //       child: Container(
                      //         padding: const EdgeInsets.symmetric(
                      //           vertical: 8,
                      //           horizontal: 12,
                      //         ),
                      //         decoration: BoxDecoration(
                      //           color: Colors.black.withOpacity(0.6),
                      //           borderRadius: const BorderRadius.only(
                      //             bottomLeft: Radius.circular(16),
                      //             bottomRight: Radius.circular(16),
                      //           ),
                      //         ),
                      //         width: double.infinity,
                      //         child: Text(
                      //           item['title']!,
                      //           textAlign: TextAlign.center,
                      //           style: TextStyle(
                      //             color: Colors.white,
                      //             fontWeight: FontWeight.w600,
                      //           ),
                      //         ),
                      //       ),
                      //     )
                      //   ],
                      // ),

                //       onTap: () {
                //         toggleSelection(index);

                //         // If user is done selecting (e.g., 1 or more selected), you can navigate
                //         // You can also have a separate 'Continue' button for navigation if preferred
                //         if (selectedIndexes.isNotEmpty) {
                //           final selectedInterests = selectedIndexes
                //               .map((i) => interests[i]['title']!)
                //               .toList();

                //           Navigator.push(
                //             context,
                //             MaterialPageRoute(
                //               builder: (context) => StyleSelectionPage(
                //                 name: widget.name,
                //                 password: widget.password,
                //                 selectedInterests: selectedInterests,
                //               ),
                //             ),
                //           );
                //         }
                //       },

                //     );
                //   },
                // ),
              // const SizedBox(height: 10),
              // Text(
              //   'Select your budget',
              //   style: TextStyleHelper.instance.title16SemiBoldInter,
              // ),
              // const SizedBox(height: 8),
              // DropdownButtonFormField<String>(
              //   value: selectedBudget.isNotEmpty ? selectedBudget : null,
              //   decoration: InputDecoration(
              //     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              //     contentPadding: EdgeInsets.symmetric(horizontal: 12),
              //   ),
              //   items: budgetOptions.map((String value) {
              //     return DropdownMenuItem<String>(
              //       value: value,
              //       child: Text(value),
              //     );
              //   }).toList(),
              //   onChanged: (value) {
              //     setState(() {
              //       selectedBudget = value ?? '';
              //       // Remove slider logic
              //     });
              //   },
              // ),

              // DropdownButtonFormField<String>(
              //   value: selectedBudget.isNotEmpty ? selectedBudget : null,
              //   decoration: InputDecoration(
              //     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              //     contentPadding: EdgeInsets.symmetric(horizontal: 12),
              //   ),
              //   items: [
              //     'Below RM500',
              //     'RM500 - RM1000',
              //     'RM1000 - RM2000',
              //     'Above RM2000',
              //   ].map((String value) {
              //     return DropdownMenuItem<String>(
              //       value: value,
              //       child: Text(value),
              //     );
              //   }).toList(),
              //   onChanged: (value) {
              //     setState(() {
              //       selectedBudget = value ?? '';
              //       showSlider = true;

              //       // Set slider range based on selection
              //       switch (selectedBudget) {
              //         case 'Below RM500':
              //           sliderMin = 0;
              //           sliderMax = 500;
              //           break;
              //         case 'RM500 - RM1000':
              //           sliderMin = 500;
              //           sliderMax = 1000;
              //           break;
              //         case 'RM1000 - RM2000':
              //           sliderMin = 1000;
              //           sliderMax = 2000;
              //           break;
              //         case 'Above RM2000':
              //           sliderMin = 2000;
              //           sliderMax = 10000; // Set a practical upper limit
              //           break;
              //         default:
              //           sliderMin = 0;
              //           sliderMax = 0;
              //       }

              //       exactBudget = sliderMin; // Reset slider to min
              //     });
              //   },
              // ),
              // if (showSlider)
              //   Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       const SizedBox(height: 16),
              //       Text(
              //         'Select exact budget (RM):',
              //         style: TextStyleHelper.instance.title16SemiBoldInter,
              //       ),
              //       Slider(
              //         value: exactBudget,
              //         min: sliderMin,
              //         max: sliderMax,
              //         divisions: ((sliderMax - sliderMin) / 100).round(),
              //         label: 'RM ${exactBudget.toInt()}',
              //         onChanged: (value) {
              //           setState(() {
              //             exactBudget = value;
              //           });
              //         },
              //       ),
              //       Center(
              //         child: Text(
              //           'RM ${exactBudget.toInt()}',
              //           style: TextStyle(fontWeight: FontWeight.bold),
              //         ),
              //       ),
              //     ],
              //   ),

              const SizedBox(height: 10),
              // SizedBox(
              //   width: double.infinity,
              //   height: 50,
              //   child: GestureDetector(
              //     onTap: () async {
              //       if (selectedIndexes.isEmpty || selectedBudget.isEmpty) {
              //         ScaffoldMessenger.of(context).showSnackBar(
              //           SnackBar(content: Text('Please select your interest and budget')),
              //         );
              //         return;
              //       }

              //       final selectedTitles = selectedIndexes
              //           .map((index) => interests[index]['title'])
              //           .whereType<String>()
              //           .toList();

              //       selectedInterest = selectedTitles.join(', ');

                  // // ✅ Navigate to style selection
                  //   final selectedStyle = await Navigator.push(
                  //     context,
                  //     MaterialPageRoute(
                  //       builder: (context) => StyleSelectionPage(
                  //         selectedInterests: selectedTitles,
                  //         selectedBudget: selectedBudget,
                  //         name: widget.name,
                  //         password: widget.password,
                  //       ),
                  //     ),
                  //   );
                  //   if (selectedStyle != null) {
                  //     try {
                  //       await submitRegistration(
                  //         name: widget.name,
                  //         // email: widget.email,
                  //         password: widget.password,
                  //         interest: selectedInterest,
                  //         budget: selectedBudget,
                  //       );

                  //     } catch (e) {
                  //       ScaffoldMessenger.of(context).showSnackBar(
                  //         SnackBar(content: Text('Registration failed, please try again')),
                  //       );
                  //     }
                  //   }
                  // },
                  // child: Container(
                  //   width: 328.h,
                  //   height: 51.h,
                  //   decoration: BoxDecoration(
                  //     color: appTheme.colorFF0F4C,
                  //     borderRadius: BorderRadius.circular(25.h),
                  //   ),
                  //   alignment: Alignment.center,
                  //   child: Text(
                  //     'Choose',
                  //     style: TextStyleHelper.instance.title16SemiBoldInter.copyWith(
                  //       color: appTheme.colorFFFFFF,
                  //       height: 1.25,
                  //     ),
                  //   ),
                  // ),
                // ),
              // ),
            ],
          ),
          )
        ),
        )
    );
  }
}
