import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

void main() {
  // declaration
  String? name;
  late String language;
  language = 'tamil';
  // inilize
  name = 'pathu';
  int? number;
  number = 100;
  double int2double = number.toDouble() + 0.8;
  int? doubletoInt = int2double.toInt();
  // variable example
  // var  checkvar = 'ffgfghgvfhvg' ;

  // checkvar = 'ujyheihjgeutjgbhf';

  // final example
  // final int  value = 0;
  // value = 10;

  //const example
  // const String conststr = 'http/main';

  // List example
  List<String> fruits = [
    'apple', // String
    // int
    'banana', // String
  ];

  // set example
  Set<int> sampleset = {
    5,
    6,
    //  set
  };
  // Map example
  Map<String, dynamic> samplemap = {
    'test': "test",
    "1": ['test'],
  };
  fruits.add('watermelon'); //List adding
  fruits.remove('apple'); //List remove
  fruits.clear(); // List clear
  fruits.add('watermelon'); //List add
  if (kDebugMode) {
    // print(conststr);
    print(int2double.runtimeType);
    // print("$conststr/login");
    print(doubletoInt.runtimeType);
    print(name);
    print(fruits);
    print('$name study flutter $int2double');
    print('$name study double int $doubletoInt');
  }
}
