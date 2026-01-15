import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/employee.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.11.109:8080/api';

  // ========== JWT TOKEN MANAGEMENT ==========

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ========== LOGIN ==========

  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await saveToken(data['token']);
        return data;
      } else {
        throw Exception('Invalid username or password');
      }
    } catch (e) {
      print('Login error: $e');
      throw Exception('Login failed: $e');
    }
  }

  // ========== GOOGLE OAUTH LOGIN ==========
  static Future<Map<String, dynamic>> googleLogin(String idToken) async {
    try {
      print('🔵 Google login attempt with idToken...');
      final response = await http.post(
        Uri.parse('$baseUrl/auth/google-login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'idToken': idToken}),
      );

      print('🔵 Google login status: ${response.statusCode}');
      print('🔵 Google login response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await saveToken(data['token']);
        return data;
      } else {
        throw Exception('Google login failed: ${response.statusCode}');
      }
    } catch (e) {
      print('🔴 Google login error: $e');
      throw Exception('Google login failed: $e');
    }
  }

  // ========== EMPLOYEES ==========

  static Future<List<Employee>> getEmployees() async {
    try {
      final headers = await getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/employees'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Employee.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load employees: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching employees: $e');
      throw Exception('Could not connect to server');
    }
  }

  static Future<Employee> getEmployee(int id) async {
    try {
      final headers = await getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/employees/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return Employee.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load employee');
      }
    } catch (e) {
      print('Error fetching employee: $e');
      throw Exception('Could not connect to server');
    }
  }

  static Future<Employee> createEmployee(Map<String, dynamic> employeeData) async {
    try {
      print('🔵 Attempting to create employee...');
      print('🔵 URL: $baseUrl/employees');
      print('🔵 Data: $employeeData');

      final headers = await getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/employees'),
        headers: headers,
        body: json.encode(employeeData),
      );

      print('🔵 Employee Response status: ${response.statusCode}');
      print('🔵 Employee Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Employee.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create employee: ${response.statusCode}');
      }
    } catch (e) {
      print('🔴 Error creating employee: $e');
      throw Exception('Could not create employee: $e');
    }
  }

  static Future<Employee> updateEmployee(int id, Map<String, dynamic> employeeData) async {
    try {
      final headers = await getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/employees/$id'),
        headers: headers,
        body: json.encode(employeeData),
      );

      if (response.statusCode == 200) {
        return Employee.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update employee: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updating employee: $e');
      throw Exception('Could not update employee');
    }
  }

  static Future<void> deleteEmployee(int id) async {
    try {
      final headers = await getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/employees/$id'),
        headers: headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete employee: ${response.statusCode}');
      }
    } catch (e) {
      print('Error deleting employee: $e');
      throw Exception('Could not delete employee');
    }
  }

  // ========== USERS ==========

  static Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData) async {
    try {
      print('🔵 Attempting to create user...');
      print('🔵 URL: $baseUrl/users');
      print('🔵 Data: $userData');

      final headers = await getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/users'),
        headers: headers,
        body: json.encode(userData),
      );

      print('🔵 Response status: ${response.statusCode}');
      print('🔵 Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to create user: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('🔴 Error creating user: $e');
      throw Exception('Could not create user: $e');
    }
  }

  // ========== DEPARTMENTS ==========

  static Future<List<Department>> getDepartments() async {
    try {
      final headers = await getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/departments'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Department.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load departments');
      }
    } catch (e) {
      print('Error fetching departments: $e');
      throw Exception('Could not connect to server');
    }
  }

  static Future<Department> createDepartment(Map<String, dynamic> departmentData) async {
    try {
      final headers = await getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/departments'),
        headers: headers,
        body: json.encode(departmentData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Department.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create department: ${response.statusCode}');
      }
    } catch (e) {
      print('Error creating department: $e');
      throw Exception('Could not create department');
    }
  }

  static Future<Department> updateDepartment(int id, Map<String, dynamic> departmentData) async {
    try {
      final headers = await getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/departments/$id'),
        headers: headers,
        body: json.encode(departmentData),
      );

      if (response.statusCode == 200) {
        return Department.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update department: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updating department: $e');
      throw Exception('Could not update department');
    }
  }

  static Future<void> deleteDepartment(int id) async {
    try {
      final headers = await getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/departments/$id'),
        headers: headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete department: ${response.statusCode}');
      }
    } catch (e) {
      print('Error deleting department: $e');
      throw Exception('Could not delete department');
    }
  }

  // ========== PROJECTS ==========

  static Future<List<Project>> getProjects() async {
    try {
      final headers = await getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/projects'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Project.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load projects');
      }
    } catch (e) {
      print('Error fetching projects: $e');
      throw Exception('Could not connect to server');
    }
  }

  static Future<Project> createProject(Map<String, dynamic> projectData) async {
    try {
      final headers = await getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/projects'),
        headers: headers,
        body: json.encode(projectData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Project.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create project: ${response.statusCode}');
      }
    } catch (e) {
      print('Error creating project: $e');
      throw Exception('Could not create project');
    }
  }

  static Future<Project> updateProject(int id, Map<String, dynamic> projectData) async {
    try {
      final headers = await getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/projects/$id'),
        headers: headers,
        body: json.encode(projectData),
      );

      if (response.statusCode == 200) {
        return Project.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update project: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updating project: $e');
      throw Exception('Could not update project');
    }
  }

  static Future<void> deleteProject(int id) async {
    try {
      final headers = await getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/projects/$id'),
        headers: headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete project: ${response.statusCode}');
      }
    } catch (e) {
      print('Error deleting project: $e');
      throw Exception('Could not delete project');
    }
  }

  // ========== TASKS ==========

  static Future<List<Task>> getTasks() async {
    try {
      final headers = await getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/tasks'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Task.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load tasks');
      }
    } catch (e) {
      print('Error fetching tasks: $e');
      throw Exception('Could not connect to server');
    }
  }

  static Future<Task> createTask(Map<String, dynamic> taskData) async {
    try {
      final headers = await getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/tasks'),
        headers: headers,
        body: json.encode(taskData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Task.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create task: ${response.statusCode}');
      }
    } catch (e) {
      print('Error creating task: $e');
      throw Exception('Could not create task');
    }
  }

  static Future<Task> updateTask(int id, Map<String, dynamic> taskData) async {
    try {
      final headers = await getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/tasks/$id'),
        headers: headers,
        body: json.encode(taskData),
      );

      if (response.statusCode == 200) {
        return Task.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update task: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updating task: $e');
      throw Exception('Could not update task');
    }
  }

  static Future<void> deleteTask(int id) async {
    try {
      final headers = await getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/tasks/$id'),
        headers: headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete task: ${response.statusCode}');
      }
    } catch (e) {
      print('Error deleting task: $e');
      throw Exception('Could not delete task');
    }
  }
}
