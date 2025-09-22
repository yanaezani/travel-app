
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

                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) => StyleSelectionPage(
                        //       name: widget.name,
                        //       password: widget.password,
                        //       selectedInterests: selectedInterests,
                        //     ),
                        //   ),
                        // );
                        Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => StyleSelectionPage(
                            name: widget.name,
                            password: widget.password,
                            selectedInterests: selectedInterests,
                          ),
                        ),
                      ).then((_) {
                        // Clear the selection when coming back
                        setState(() {
                          selectedIndexes.clear();
                        });
                      });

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
              const SizedBox(height: 10),
            ],
          ),
          )
        ),
        )
    );
  }
}
