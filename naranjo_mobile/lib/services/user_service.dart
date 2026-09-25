import 'dart:convert';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../models/user.dart' as model;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

ValueNotifier<UserService> userService = ValueNotifier(UserService());

// Enhancement 1: UserService Functions
class UserService {
  Map<String, dynamic> data = {};

  Future<Map<String, dynamic>> loginUser(String username, String password) async {
    final response = await post(
      Uri.parse('$host/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'expiresInMins': 60,
      }),
    );

    if (response.statusCode == 200) {
      data = jsonDecode(response.body);
      await saveUserData(data);
      return data;
    } else {
      throw Exception(response.body);
    }
  }

  /// **Save User Data to SharedPreferences**
  /// Save user data from API response based on User model
  Future<void> saveUserData(Map<String, dynamic> userData, {String loginType = 'dummyjson'}) async {
    final prefs = await SharedPreferences.getInstance();
    final user = model.User.fromJson(userData);

    await prefs.setString('loginType', loginType);
    await prefs.setInt('id', user.id);
    await prefs.setString('username', user.username);
    await prefs.setString('email', user.email);
    await prefs.setString('firstName', user.firstName);
    await prefs.setString('lastName', user.lastName);
    await prefs.setString('gender', user.gender);
    await prefs.setString('image', user.image);
    await prefs.setString('accessToken', user.accessToken);
    await prefs.setString('refreshToken', user.refreshToken);

    if (userData.containsKey('age')) {
      await prefs.setInt('age', (userData['age'] as num?)?.toInt() ?? 0);
    }
    if (userData.containsKey('phone') || userData.containsKey('contactNo')) {
      await prefs.setString('contactNo', userData['phone'] ?? userData['contactNo'] ?? '');
    }

    // Support generic token key if present in API response
    if (userData.containsKey('token')) {
      await prefs.setString('token', userData['token'] ?? '');
    } else if (user.accessToken.isNotEmpty) {
      await prefs.setString('token', user.accessToken);
    }
  }

  /// **Enhancement 2: Save Firebase User Data to SharedPreferences & Cloud Firestore**
  Future<void> saveFirebaseUserData({
    required User user,
    String? fName,
    String? lName,
    int? age,
    String? contactNo,
    String? username,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('loginType', 'firebase');
    await prefs.setString('uid', user.uid);
    await prefs.setString('email', user.email ?? '');
    await prefs.setString('token', user.uid);
    await prefs.setString('accessToken', user.uid);
    
    final computedUsername = (username != null && username.isNotEmpty)
        ? username
        : (user.displayName != null && user.displayName!.isNotEmpty)
            ? user.displayName!
            : (user.email != null ? user.email!.split('@').first : '');
    await prefs.setString('username', computedUsername);
    if (fName != null) await prefs.setString('firstName', fName);
    if (lName != null) await prefs.setString('lastName', lName);
    if (age != null) await prefs.setInt('age', age);
    if (contactNo != null) await prefs.setString('contactNo', contactNo);
    if (user.photoURL != null) await prefs.setString('image', user.photoURL!);

    // Also persist user document in Cloud Firestore Users collection
    try {
      await FirebaseFirestore.instance.collection('Users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email ?? '',
        'firstName': fName ?? (user.displayName?.split(' ').first ?? ''),
        'lastName': lName ?? (user.displayName != null && user.displayName!.contains(' ') ? user.displayName!.split(' ').sublist(1).join(' ') : ''),
        'username': computedUsername,
        'age': age ?? 0,
        'contactNo': contactNo ?? '',
        'image': user.photoURL ?? '',
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore Users sync note: $e');
    }
  }

  /// **Enhancement 3: Get current LoginType ('dummyjson' or 'firebase')**
  Future<String> getLoginType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('loginType') ?? (firebaseAuth.currentUser != null ? 'firebase' : 'dummyjson');
  }

  /// **Enhancement 3: Retrieve user data from SharedPreferences via UserService().getUserData()**
  Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final loginType = prefs.getString('loginType') ?? (firebaseAuth.currentUser != null ? 'firebase' : 'dummyjson');
    final firebaseUser = firebaseAuth.currentUser;
    final uid = prefs.getString('uid') ?? prefs.getString('token') ?? (firebaseUser?.uid ?? '');

    return {
      'uid': uid,
      'id': prefs.getInt('id') ?? 0,
      'username': prefs.getString('username') ?? (firebaseUser?.displayName ?? ''),
      'email': prefs.getString('email') ?? (firebaseUser?.email ?? ''),
      'firstName': prefs.getString('firstName') ?? (firebaseUser?.displayName?.split(' ').first ?? ''),
      'lastName': prefs.getString('lastName') ?? (firebaseUser?.displayName != null && firebaseUser!.displayName!.contains(' ') ? firebaseUser.displayName!.split(' ').sublist(1).join(' ') : ''),
      'gender': prefs.getString('gender') ?? '',
      'image': prefs.getString('image') ?? (firebaseUser?.photoURL ?? ''),
      'accessToken': prefs.getString('accessToken') ?? '',
      'refreshToken': prefs.getString('refreshToken') ?? '',
      'token': prefs.getString('token') ?? prefs.getString('accessToken') ?? uid,
      'age': prefs.getInt('age') ?? 0,
      'contactNo': prefs.getString('contactNo') ?? (firebaseUser?.phoneNumber ?? ''),
      'loginType': loginType,
    };
  }

  /// Retrieve User model from SharedPreferences
  Future<model.User> getUser() async {
    final userData = await getUserData();
    return model.User.fromJson(userData);
  }

  /// **Check if User is Logged In**
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? prefs.getString('token');
    return (token != null && token.isNotEmpty) || firebaseAuth.currentUser != null;
  }

  /// **Enhancement 1: Logout and Clear User Data**
  /// Clears session/token and signs out from Firebase, redirecting to login.
  Future<void> logout() async {
    try {
      await signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      throw Exception('Failed to log out: $e');
    }
  }

  // ===========================================================================
  // Enhancement 1: UserService Functions
  // Implementation of signIn, createAccount, signOut, updateUsername,
  // deleteAccount, and resetPasswordFromCurrentPassword using FirebaseAuth SDK.
  // ===========================================================================

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  User? get currentUser => firebaseAuth.currentUser;

  Stream<User?> get authStateChanges => firebaseAuth.authStateChanges();

  /// **Enhancement 1: signIn with email and password via FirebaseAuth**
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// **Enhancement 1: createAccount with email and password via FirebaseAuth**
  Future<UserCredential> createAccount({
    required String email,
    required String password,
  }) async {
    return await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// **Enhancement 1: signOut from Firebase**
  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }

  /// **Enhancement 1: updateUsername for currentUser**
  Future<void> updateUsername({required String username}) async {
    await currentUser!.updateDisplayName(username);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
  }

  /// **Enhancement 1: deleteAccount with reauthentication**
  Future<void> deleteAccount({
    required String email,
    required String password,
  }) async {
    AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    await currentUser!.reauthenticateWithCredential(credential);
    await currentUser!.delete();
    await firebaseAuth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /// **Enhancement 1: resetPasswordFromCurrentPassword with reauthentication**
  Future<void> resetPasswordFromCurrentPassword({
    required String currentPassword,
    required String newPassword,
    required String email,
  }) async {
    AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await currentUser!.reauthenticateWithCredential(credential);
    await currentUser!.updatePassword(newPassword);
  }
}
