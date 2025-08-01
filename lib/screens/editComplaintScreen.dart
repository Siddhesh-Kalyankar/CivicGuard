import 'package:flutter/material.dart';
import '../models/complaint_model.dart';
import '../services/api_service.dart';

class EditComplaintScreen extends StatefulWidget {
  final Complaint complaint;

  const EditComplaintScreen({Key? key, required this.complaint})
    : super(key: key);

  @override
  State<EditComplaintScreen> createState() => _EditComplaintScreenState();
}

class _EditComplaintScreenState extends State<EditComplaintScreen> {
  late TextEditingController _descriptionController;
  late TextEditingController _locationController;
  String _selectedStatus = 'Pending';

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(
      text: widget.complaint.description,
    );
    _locationController = TextEditingController(
      text: widget.complaint.location,
    );
    _selectedStatus = widget.complaint.status;
  }

  void _updateComplaint() async {
    if (_formKey.currentState!.validate()) {
      final updatedComplaint = {
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim(),
        'status': _selectedStatus,
      };

      final success = await ApiService.updateComplaintDetails(
        widget.complaint.id,
        updatedComplaint,
      );

      if (success) {
        Navigator.pop(context, true); // return success
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Failed to update complaint")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Complaint")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 2,
                validator:
                    (value) =>
                        value == null || value.isEmpty
                            ? 'Enter description'
                            : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location'),
                validator:
                    (value) =>
                        value == null || value.isEmpty
                            ? 'Enter location'
                            : null,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                items:
                    ['Pending', 'In Progress', 'Resolved']
                        .map(
                          (status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ),
                        )
                        .toList(),
                onChanged: (value) => setState(() => _selectedStatus = value!),
                decoration: const InputDecoration(labelText: 'Status'),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save Changes'),
                onPressed: _updateComplaint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
