import 'package:material_ui/material_ui.dart';

enum PassengerGender { male, female }

class PassengerModel {
  PassengerModel();

  final TextEditingController nameController = TextEditingController();
  PassengerGender? gender;

  void dispose() => nameController.dispose();
}
