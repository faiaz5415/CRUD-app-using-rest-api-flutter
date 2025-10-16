import 'package:flutter/material.dart';

void showSnackBarMessages(BuildContext context, String title){
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(title)));
}