import 'dart:io';

import 'package:ecom_app/base/utils/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/widgets/app_double_text.dart';
import '../../base/widgets/primary_button.dart';
import '../../base/widgets/primary_input.dart';
import '../controllers/profile_controller.dart';

class ProfileUpdateScreen extends StatefulWidget {
  const ProfileUpdateScreen({super.key});

  @override
  State<ProfileUpdateScreen> createState() => _ProfileUpdateScreenState();
}

class _ProfileUpdateScreenState extends State<ProfileUpdateScreen> {
  final ProfileController controller = Get.find<ProfileController>();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController countryController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String? selectedGender;
  XFile? selectedImage;

  @override
  void initState() {
    super.initState();
    // Populate fields with current user data
    final user = controller.userProfile.value;
    if (user != null) {
      firstNameController.text = user.firstName ?? '';
      lastNameController.text = user.lastName ?? '';
      phoneController.text = user.phone ?? '';
      cityController.text = user.city ?? '';
      stateController.text = user.state ?? '';
      countryController.text = user.country ?? '';
      if (user.gender == 'Male' || user.gender == 'Female') {
        selectedGender = user.gender;
      }
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    cityController.dispose();
    stateController.dispose();
    countryController.dispose();

    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          selectedImage = image;
        });
      }
    } catch (e) {
      String er = 'Failed to pick image: $e';
      showFailureSnackbar(er);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        backgroundColor: AppStyles.bgColor,
        elevation: 0,
        title: Text("Update Profile", style: AppStyles.headLineStyle2),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Get.back();
          },
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
              child: CircularProgressIndicator(color: AppStyles.primaryColor));
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          shrinkWrap: true,
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Text("Complete your profile",
                      style: AppStyles.headLineStyle1),
                  const SizedBox(height: 15),
                  Text(
                    "Don't worry, only you can see your personal data. No one else will be able to see it",
                    style: AppStyles.textStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Builder(builder: (_) {
                        final user = controller.userProfile.value;
                        final photo = user?.profilePicture;
                        final ImageProvider? image = selectedImage != null
                            ? FileImage(File(selectedImage!.path))
                            : (photo != null && photo.isNotEmpty)
                                ? NetworkImage(photo)
                                : null;
                        final initials = [user?.firstName, user?.lastName]
                            .whereType<String>()
                            .where((n) => n.trim().isNotEmpty)
                            .map((n) => n.trim()[0].toUpperCase())
                            .join();
                        // Initials show when there's no photo or it fails.
                        return CircleAvatar(
                          radius: 80,
                          backgroundColor:
                              AppStyles.primaryColor.withValues(alpha: .18),
                          foregroundImage: image,
                          onForegroundImageError:
                              image == null ? null : (_, __) {},
                          child: Text(initials.isEmpty ? '?' : initials,
                              style: AppStyles.headLineStyle1.copyWith(
                                  fontSize: 40,
                                  color: AppStyles.primaryColor)),
                        );
                      }),
                      GestureDetector(
                        onTap: _pickImage,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: AppStyles.primaryColor,
                          child: Icon(Icons.edit,
                              size: 16, color: AppStyles.whiteColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const AppDoubleText(bigText: 'First Name'),
                  const SizedBox(height: 10),
                  PrimaryInput(
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your first name';
                      }
                      if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
                        return 'Name must contain only letters';
                      }
                      return null;
                    },
                    controller: firstNameController,
                    hintText: "John",
                  ),
                  const SizedBox(height: 20),
                  const AppDoubleText(bigText: 'Last Name'),
                  const SizedBox(height: 10),
                  PrimaryInput(
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your last name';
                      }
                      if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
                        return 'Name must contain only letters';
                      }
                      return null;
                    },
                    controller: lastNameController,
                    hintText: "Doe",
                  ),
                  const SizedBox(height: 20),
                  const AppDoubleText(bigText: 'Phone Number'),
                  const SizedBox(height: 10),
                  PrimaryInput(
                    validator: (value) {
                      if (value != null &&
                          value.isNotEmpty &&
                          !RegExp(r'^\+?\d{10,15}$').hasMatch(value)) {
                        return 'Enter a valid phone number (10-15 digits)';
                      }
                      return null;
                    },
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    hintText: "+1234567890",
                  ),
                  const SizedBox(height: 20),
                  const AppDoubleText(bigText: 'City'),
                  const SizedBox(height: 10),
                  PrimaryInput(
                    controller: cityController,
                    hintText: "San Francisco",
                  ),
                  const SizedBox(height: 20),
                  const AppDoubleText(bigText: 'State'),
                  const SizedBox(height: 10),
                  PrimaryInput(
                    controller: stateController,
                    hintText: "CA",
                  ),
                  const SizedBox(height: 20),
                  const AppDoubleText(bigText: 'Country'),
                  const SizedBox(height: 10),
                  PrimaryInput(
                    controller: countryController,
                    hintText: "USA",
                  ),
                  const SizedBox(height: 20),
                  const AppDoubleText(bigText: 'Gender'),
                  const SizedBox(height: 10),
                  ButtonTheme(
                    alignedDropdown: true,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      decoration: InputDecoration(
                        // labelText: 'Gender',
                        labelStyle: const TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 16,
                            color: Colors.black54,
                            fontWeight: FontWeight.w600),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(
                                color: AppStyles.primaryColor, width: 0.5)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(
                                color: AppStyles.primaryColor, width: 0.5)),
                        disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(
                                color: AppStyles.primaryColor, width: 0.5)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(
                                color: AppStyles.primaryColor, width: 0.5)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(
                                color: AppStyles.primaryColor, width: 0.5)),
                        filled: true,
                        fillColor: AppStyles.bgColor,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 10),
                      ),
                      style: AppStyles.textStyle,
                      dropdownColor: AppStyles.bgColor,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: AppStyles
                            .primaryColor, // Changes the color of the dropdown icon
                        size: 28, // Changes the size of the dropdown icon
                      ),
                      iconSize: 28, // Further controls the size of the icon
                      value: selectedGender,
                      items: [
                        DropdownMenuItem(
                          value: 'Male',
                          child: Text(
                            'Male',
                            style: AppStyles.textStyle,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'Female',
                          child: Text(
                            'Female',
                            style: AppStyles.textStyle,
                          ),
                        ),
                      ],
                      onChanged: (String? value) {
                        setState(() {
                          selectedGender = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a gender';
                        }
                        return null;
                      },
                    ),
                  ),
                  if (controller.errorMessage.value.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      controller.errorMessage.value,
                      style: AppStyles.textStyle.copyWith(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      }),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: PrimaryButton(
          isLoading: controller.isLoading.value,
          text: "Update Profile",
          onTap: () async {
            if (_formKey.currentState!.validate()) {
              final success = await controller.updateUserProfile(
                firstName: firstNameController.text,
                lastName: lastNameController.text,
                phone: phoneController.text,
                city: cityController.text,
                state: stateController.text,
                gender: selectedGender,
                country: countryController.text,
                profilePictureFile: selectedImage,
              );
              if (success) {
                showSuccessSnackbar('Profile updated');
                Get.back();
              } else {
                showFailureSnackbar(controller.errorMessage.value);
              }
            }
          },
          horizontalPadding: 10,
        ),
      ),
    );
  }
}
