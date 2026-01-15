class Employee {
  final int employeeId;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String position;
  final double salary;
  final String hireDate;
  final Department? department;
  final User? user;

  Employee({
    required this.employeeId,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.position,
    required this.salary,
    required this.hireDate,
    this.department,
    this.user,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      employeeId: json['employeeId'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      phoneNumber: json['phoneNumber'],
      position: json['position'],
      salary: (json['salary'] as num).toDouble(),
      hireDate: json['hireDate'],
      department: json['department'] != null
          ? Department.fromJson(json['department'])
          : null,
      user: json['user'] != null
          ? User.fromJson(json['user'])
          : null,
    );
  }

  String get fullName => '$firstName $lastName';
}

class User {
  final int userId;
  final String username;
  final String email;
  final String userType;

  User({
    required this.userId,
    required this.username,
    required this.email,
    required this.userType,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'],
      username: json['username'],
      email: json['email'],
      userType: json['userType'],
    );
  }
}

class Department {
  final int departmentId;
  final String departmentName;
  final String? description;

  Department({
    required this.departmentId,
    required this.departmentName,
    this.description,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      departmentId: json['departmentId'],
      departmentName: json['departmentName'],
      description: json['description'],
    );
  }
}

class Project {
  final int projectId;
  final String projectName;
  final String description;
  final String startDate;
  final String endDate;
  final String status;

  Project({
    required this.projectId,
    required this.projectName,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      projectId: json['projectId'],
      projectName: json['projectName'],
      description: json['description'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      status: json['status'],
    );
  }
}

class Task {
  final int taskId;
  final String taskName;
  final String description;
  final String status;
  final String dueDate;
  final String? priority;
  final Employee? assignedEmployee;
  final Project? project;

  Task({
    required this.taskId,
    required this.taskName,
    required this.description,
    required this.status,
    required this.dueDate,
    this.priority,
    this.assignedEmployee,
    this.project,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      taskId: json['taskId'],
      taskName: json['taskName'],
      description: json['description'],
      status: json['status'],
      dueDate: json['dueDate'],
      priority: json['priority'],
      assignedEmployee: json['assignedEmployee'] != null
          ? Employee.fromJson(json['assignedEmployee'])
          : null,
      project: json['project'] != null
          ? Project.fromJson(json['project'])
          : null,
    );
  }
}
