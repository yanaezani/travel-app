import 'dart:convert';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:mobile_travel_app/widgets/custome_drop_down.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../core/app_export.dart';
import '../../widgets/custom_edit_text.dart';
class AddDestinationPage extends StatefulWidget {
  const AddDestinationPage({Key? key}) : super(key: key);

  @override
  State<AddDestinationPage> createState() => _AddDestinationPageState();
}

class _AddDestinationPageState extends State<AddDestinationPage> {
  final _formKey = GlobalKey<FormState>();

  final Map<String, dynamic> formData = {
    "name": "",
    "description": "",
    "interest": "",
    "budget": "low",
    "category": "",
    "address": "",
    "wifiAvailable": false,
    "parkingAvailable": false,
    "petFriendly": false,
    "publicTransportAccess": false,
    "breakfastIncluded": false,
    "lunchIncluded": false,
    "dinnerIncluded": false,
    "tubAvailable": false,
    "swimmingPool": false,
    "latitude": "",
    "longitude": "",
  };

  final List<String> yesNoOptions = ['true', 'false'];
  final List<String> budgetOptions = ['low', 'medium', 'high'];

  List<DropdownMenuItem<String>> get yesNoDropdownItems {
    return yesNoOptions
        .map((option) => DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            ))
        .toList();
  }

  List<DropdownMenuItem<String>> get budgetDropdownItems {
    return budgetOptions
        .map((option) => DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            ))
        .toList();
  }

  Future<void> _submitDestination() async {
    if (!_formKey.currentState!.validate()) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    final url = Uri.parse('http://167.172.73.168:8081/api/location/create');
    print('🔐 Token: $token');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Cookie': 'token=$token',
      },
      body: jsonEncode({'data': formData}),
    );

    print('📤 Sent data: ${jsonEncode(formData)}');
    print('✅ Status: ${response.statusCode}');
    print('🔁 Response: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.rightSlide,
        title: 'Success',
        desc: 'Destination added successfully! ',
        btnOkOnPress: () {
          Navigator.pop(context);
        },
      ).show();
      
    } else {
      print("Body: ${response.body}");
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.rightSlide,
        title: 'Registration Failed',
        desc: 'Failed to add destination. Please try again.',
        btnOkOnPress: () {
           Navigator.pop(context);
        },
      ).show();
    }
  }

  Widget buildDropdownField({
    required String label,
    required String keyName,
  }) {
    return CustomDropdownFormField<String>(
      value: formData[keyName].toString(),
      items: yesNoDropdownItems,
      hintText: label,
      onChanged: (value) {
        setState(() {
          formData[keyName] = value == 'true';
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appTheme.colorFFFFFF,
      appBar: AppBar(
        backgroundColor: appTheme.colorFF0F4C,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Add Destination',
        style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.h),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Row(
                children: [
                  Icon(Icons.place_outlined, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text(
                    'Place Name ',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              CustomEditText(
                hintText: 'Name',
                textInputType: TextInputType.text,
                onChanged: (val) => formData['name'] = val,
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.description_outlined, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text(
                    'Description',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                ],
              ),
              CustomEditText(
                hintText: 'Description',
                textInputType: TextInputType.text,
                onChanged: (val) => formData['description'] = val,
              ),
              Row(
              children: [
                Icon(Icons.interests_outlined, color: Colors.blueGrey),
                SizedBox(width: 8),
                Text(
                  'Interest',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
              ],
            ),
              SizedBox(height: 16.h),
              CustomEditText(
                hintText: 'e.g. "Beach", "Nature", "City"',
                textInputType: TextInputType.text,
                onChanged: (val) => formData['interest'] = val,
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.category_outlined, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text(
                    'Category ',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                ],
              ),
              CustomEditText(
                hintText: 'e.g. "Hotel", "Attraction", "Museum"',
                textInputType: TextInputType.text,
                onChanged: (val) => formData['category'] = val,
              ),
              SizedBox(height: 16.h),
              Row(
  children: [
    Icon(Icons.location_on_outlined, color: Colors.blueGrey),
    SizedBox(width: 8),
    Text(
      'Address (Full location with city)',
      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87),
    ),
  ],
),

              CustomEditText(
                hintText: 'Address',
                textInputType: TextInputType.text,
                onChanged: (val) => formData['address'] = val,
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.attach_money_outlined, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text(
                    'Budget',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                ],
              ),

              CustomDropdownFormField<String>(
                value: formData['budget'],
                items: budgetDropdownItems,
                hintText: ' low / medium / high ',
                onChanged: (val) => setState(() => formData['budget'] = val),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.wifi, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('WiFi Available', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              buildDropdownField(label: 'WiFi Available', keyName: 'wifiAvailable'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.local_parking, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Parking Available', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              buildDropdownField(label: 'Parking Available', keyName: 'parkingAvailable'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.pets, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Pet Friendly', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              buildDropdownField(label: 'Pet Friendly', keyName: 'petFriendly'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.directions_bus_outlined, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Public Transport Access', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              buildDropdownField(label: 'Public Transport Access', keyName: 'publicTransportAccess'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.breakfast_dining, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Breakfast Included', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              buildDropdownField(label: 'Breakfast Included', keyName: 'breakfastIncluded'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.lunch_dining, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Lunch Included', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              buildDropdownField(label: 'Lunch Included', keyName: 'lunchIncluded'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.dinner_dining, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Dinner Included', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              buildDropdownField(label: 'Dinner Included', keyName: 'dinnerIncluded'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.hot_tub_outlined, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Tub Available', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              buildDropdownField(label: 'Tub Available', keyName: 'tubAvailable'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.pool_outlined, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Swimming Pool', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              buildDropdownField(label: 'Swimming Pool', keyName: 'swimmingPool'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.explore_outlined, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Latitude (e.g. 3.1390)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              CustomEditText(
                hintText: 'Latitude',
                textInputType: TextInputType.number,
                onChanged: (val) => formData['latitude'] = double.tryParse(val) ?? 0.0,
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.explore, color: Colors.blueGrey),
                  SizedBox(width: 8),
                  Text('Longitude (e.g. 101.6869)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black87)),
                ],
              ),
              CustomEditText(
                hintText: 'Longitude',
                textInputType: TextInputType.number,
                onChanged: (val) => formData['longitude'] = double.tryParse(val) ?? 0.0,
              ),
              SizedBox(height: 28.h),
              GestureDetector(
                onTap: _submitDestination,
                child: Container(
                  width: 328.h,
                  height: 51.h,
                  decoration: BoxDecoration(
                    color: appTheme.colorFF0F4C,
                    borderRadius: BorderRadius.circular(25.h),
                  ),
                  child: Center(
                    child: Text(
                      'Submit',
                      style: TextStyleHelper.instance.title16SemiBoldInter.copyWith(
                        color: appTheme.colorFFFFFF,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }
}
