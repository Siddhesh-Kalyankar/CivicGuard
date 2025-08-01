import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/complaint_model.dart';

class UserComplaintsScreen extends StatefulWidget {
  const UserComplaintsScreen({Key? key}) : super(key: key);

  @override
  State<UserComplaintsScreen> createState() => _UserComplaintsScreenState();
}

class _UserComplaintsScreenState extends State<UserComplaintsScreen> {
  late Future<List<Complaint>> _complaintsFuture;
  List<Complaint> _allComplaints = [];
  String _selectedStatus = 'All';

  final Color bgColor = const Color(0xFF1A1A2E);

  @override
  void initState() {
    super.initState();
    _complaintsFuture = _loadComplaints();
  }

  Future<List<Complaint>> _loadComplaints() async {
    final complaints = await ApiService.getUserComplaints();
    _allComplaints = complaints;
    return complaints;
  }

  Future<void> _updateStatus(String complaintId, String newStatus) async {
    await ApiService.updateComplaintStatus(complaintId, newStatus);
    setState(() {
      _complaintsFuture = _loadComplaints();
    });
  }

  Future<void> _deleteComplaint(String complaintId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Confirm Delete"),
            content: const Text(
              "Are you sure you want to delete this complaint?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Delete"),
              ),
            ],
          ),
    );

    if (confirm == true) {
      await ApiService.deleteComplaint(complaintId);
      setState(() {
        _complaintsFuture = _loadComplaints();
      });
    }
  }

  List<Complaint> _filterComplaints() {
    if (_selectedStatus == 'All') return _allComplaints;
    return _allComplaints
        .where((c) => c.status.toLowerCase() == _selectedStatus.toLowerCase())
        .toList();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Colors.greenAccent;
      case 'pending':
        return Colors.orangeAccent;
      case 'in progress':
        return Colors.deepPurpleAccent;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          '📋 My Complaints',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<Complaint>>(
        future: _complaintsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.deepPurpleAccent),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "❌ Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "No complaints found.",
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final filteredComplaints = _filterComplaints();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  dropdownColor: bgColor,
                  decoration: InputDecoration(
                    labelText: "Filter by Status",
                    labelStyle: const TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Colors.deepPurpleAccent,
                      ),
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                  items:
                      ['All', 'Pending', 'In Progress', 'Resolved']
                          .map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(status),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedStatus = value);
                    }
                  },
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: filteredComplaints.length,
                  itemBuilder: (context, index) {
                    final complaint = filteredComplaints[index];
                    return Card(
                      color: const Color(0xFF222244),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  complaint.category,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(
                                      complaint.status,
                                    ).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    complaint.status,
                                    style: TextStyle(
                                      color: _getStatusColor(complaint.status),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              complaint.description,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "📍 ${complaint.location}",
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "🗓️ ${_formatDate(complaint.createdAt)}",
                              style: const TextStyle(
                                color: Colors.white30,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (complaint.status.toLowerCase() !=
                                    'resolved')
                                  PopupMenuButton<String>(
                                    icon: const Icon(
                                      Icons.more_vert,
                                      color: Colors.white70,
                                    ),
                                    color: Colors.grey[850],
                                    onSelected:
                                        (value) =>
                                            _updateStatus(complaint.id, value),
                                    itemBuilder:
                                        (context) => [
                                          if (complaint.status.toLowerCase() !=
                                              'in progress')
                                            const PopupMenuItem(
                                              value: 'In Progress',
                                              child: Text(
                                                'Mark as In Progress',
                                              ),
                                            ),
                                          const PopupMenuItem(
                                            value: 'Resolved',
                                            child: Text('Mark as Resolved'),
                                          ),
                                        ],
                                  ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed:
                                      () => _deleteComplaint(complaint.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
