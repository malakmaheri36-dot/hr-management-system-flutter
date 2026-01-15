import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/employee.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task; // null = Add, not null = Edit

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dueDateController = TextEditingController();

  String _selectedStatus = 'TODO';
  String _selectedPriority = 'MEDIUM';

  List<Employee> _employees = [];
  Employee? _selectedEmployee;

  List<Project> _projects = [];
  Project? _selectedProject;

  bool _isLoading = false;
  bool _isLoadingEmployees = true;
  bool _isLoadingProjects = true;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _loadProjects();

    if (widget.task != null) {
      _nameController.text = widget.task!.taskName;
      _descriptionController.text = widget.task!.description;
      _dueDateController.text = widget.task!.dueDate;
      _selectedStatus = widget.task!.status;
      _selectedEmployee = widget.task!.assignedEmployee;
      _selectedPriority = widget.task!.priority ?? 'MEDIUM';
      _selectedProject = widget.task!.project;
    } else {
      _dueDateController.text = DateTime.now().add(const Duration(days: 7)).toString().split(' ')[0];
    }
  }

  Future<void> _loadEmployees() async {
    try {
      final employees = await ApiService.getEmployees();
      setState(() {
        _employees = employees;
        _isLoadingEmployees = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingEmployees = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading employees: $e')),
        );
      }
    }
  }

  Future<void> _loadProjects() async {
    try {
      final projects = await ApiService.getProjects();
      setState(() {
        _projects = projects;
        _isLoadingProjects = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingProjects = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading projects: $e')),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dueDateController.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final taskData = {
        'taskName': _nameController.text,
        'description': _descriptionController.text,
        'status': _selectedStatus,
        'dueDate': _dueDateController.text,
        'priority': _selectedPriority,
        'assignedEmployee': _selectedEmployee != null
            ? {'employeeId': _selectedEmployee!.employeeId}
            : null,
        'project': _selectedProject != null
            ? {'projectId': _selectedProject!.projectId}
            : null,
      };

      if (widget.task == null) {
        await ApiService.createTask(taskData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Task added successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await ApiService.updateTask(widget.task!.taskId, taskData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Task updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.task != null;
    final isLoading = _isLoadingEmployees || _isLoadingProjects;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Task' : 'Add Task'),
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Task Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Task Name',
                  prefixIcon: Icon(Icons.task),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter task name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Due Date
              TextFormField(
                controller: _dueDateController,
                decoration: const InputDecoration(
                  labelText: 'Due Date',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
                onTap: _selectDate,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select due date';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Priority Dropdown
              DropdownButtonFormField<String>(
                value: _selectedPriority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  prefixIcon: Icon(Icons.flag),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'LOW', child: Text('Low')),
                  DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                  DropdownMenuItem(value: 'HIGH', child: Text('High')),
                ],
                onChanged: (String? value) {
                  setState(() {
                    _selectedPriority = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Status Dropdown
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  prefixIcon: Icon(Icons.info),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'TODO', child: Text('To Do')),
                  DropdownMenuItem(value: 'IN_PROGRESS', child: Text('In Progress')),
                  DropdownMenuItem(value: 'DONE', child: Text('Done')),
                ],
                onChanged: (String? value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Assign to Project (Optional)
              DropdownButtonFormField<int>(
                value: _selectedProject?.projectId,
                decoration: const InputDecoration(
                  labelText: 'Assign to Project (Optional)',
                  prefixIcon: Icon(Icons.folder),
                  border: OutlineInputBorder(),
                ),
                items: _projects.map((project) {
                  return DropdownMenuItem<int>(
                    value: project.projectId,
                    child: Text(project.projectName),
                  );
                }).toList(),
                onChanged: (int? value) {
                  setState(() {
                    if (value != null) {
                      _selectedProject = _projects.firstWhere(
                            (project) => project.projectId == value,
                      );
                    } else {
                      _selectedProject = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 16),

              // Assign to Employee (Optional)
              DropdownButtonFormField<int>(
                value: _selectedEmployee?.employeeId,
                decoration: const InputDecoration(
                  labelText: 'Assign to Employee (Optional)',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                items: _employees.map((emp) {
                  return DropdownMenuItem<int>(
                    value: emp.employeeId,
                    child: Text(emp.fullName),
                  );
                }).toList(),
                onChanged: (int? value) {
                  setState(() {
                    if (value != null) {
                      _selectedEmployee = _employees.firstWhere(
                            (emp) => emp.employeeId == value,
                      );
                    } else {
                      _selectedEmployee = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                    isEdit ? 'Update Task' : 'Add Task',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
