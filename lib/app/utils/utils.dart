import 'dart:convert';

import 'package:change_case/change_case.dart';
import 'package:intl/intl.dart';

String getNameAbbrev(String name) {
  String abbreviation = name.substring(0, 2);

  var words = name.split(' ').where((word) => word.trim().isNotEmpty).toList();

  if ( words.length > 1 ) {
    abbreviation = '${words[0].substring(0, 1)}${words[1].substring(0, 1)}';
  }

  return abbreviation.toUpperCase();
}

String getNameAbbrev2(String accountName) {
  String abbr = '';
  String lastName = '';

  List names = accountName.split(' ');
  names.removeWhere((item) => item.isEmpty);
  String firstName = names[0];
  if ( names.length > 2 ) {
    lastName = names[2].substring(0, 1);
  } else {
    lastName = names[1].substring(0, 1);
  }

  abbr = '${firstName.replaceAll('Teqilla-', '').toCapitalCase()[0]}${lastName[0]}';
  return abbr;
}

String formatAccountName(String accountName) {
  String name = '';
  String lastName = '';

  List names = accountName.split(' ');
  names.removeWhere((item) => item.isEmpty);

  String firstName = names[0];
  if ( names.length > 2 ) {
    lastName = names[2].substring(0, 1);
  } else {
    lastName = names[1].substring(0, 1);
  }

  name = '${firstName.replaceAll('Teqilla-', '').toCapitalCase()} $lastName.';
  return name;
}

String parsePhone(String phoneNumber) {
  String phone = phoneNumber;

  if ( phoneNumber.startsWith('0') ) {
    phone = phoneNumber;
  }
  else if ( phoneNumber.startsWith('234') ) {
    phone = '0${phoneNumber.substring(3)}';
  }
  else if ( phoneNumber.startsWith('+234') ) {
    phone = '0${phoneNumber.substring(4)}';
  }
  else {
    phone = '0$phoneNumber';
  }

  if ( phone.length > 11 ) {
    return phone.substring(0, 11);
  }

  return phone;
}

String maskString(String input, {String maskChar = '*'}) {
  if (input.length <= 5) {
    return input;
  }

  final visibleStart = input.substring(0, 3);
  final visibleEnd = input.substring(input.length - 2);
  final maskedPart = maskChar * (input.length - 5); // Mask the middle part

  return '$visibleStart$maskedPart$visibleEnd';
}

String expiryDate(String input) {
  final a = input.substring(0,2);
  final b = input.substring(2);

  return '$a/$b';
}

String parseDate(String createdAt) {
  if (createdAt.endsWith('Z')) {
    return DateFormat('h:mm a - d/M/y').format(DateTime.parse(createdAt));
  } else if (createdAt.contains('+') || createdAt.contains('-')) {
    return DateFormat('yyyy-MM-dd HH:mm:ss')
        .format(DateTime.parse(createdAt).toLocal());
  } else {
    throw FormatException('Unexpected date format: $createdAt');
  }
}
