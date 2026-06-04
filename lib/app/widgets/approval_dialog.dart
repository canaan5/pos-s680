import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:kashpay_pos/app/utils/app.dart'; // Correct import for AppUtil
import 'package:dio/dio.dart';

class ApprovalDialog extends StatefulWidget {
  final Map<String, dynamic> data;

  const ApprovalDialog({Key? key, required this.data}) : super(key: key);

  @override
  _ApprovalDialogState createState() => _ApprovalDialogState();
}

class _ApprovalDialogState extends State<ApprovalDialog> {
  bool _isLoading = false;

  Future<void> _respond(bool approved) async {
    setState(() => _isLoading = true);

    try {
      final dio = GetIt.I<Dio>();
      final requestId = widget.data['request_id'];

      await dio.post(
        '/v1/approval-requests/$requestId/respond',
        data: {'approved': approved},
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              approved ? 'Request approved successfully' : 'Request denied',
            ),
            backgroundColor: approved ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      AppUtil.log('Error responding to request: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to process response: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Prevent dismissing without responding
      child: AlertDialog(
        title: Row(
          children: [
            Icon(Icons.security, color: Colors.blue),
            SizedBox(width: 10),
            Text('Terminal Access Request'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Someone is trying to ${widget.data['request_type']} with this terminal.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            _buildInfoRow('Phone:', widget.data['phone']),
            if (widget.data['email'] != null &&
                widget.data['email'].toString().isNotEmpty)
              _buildInfoRow('Email:', widget.data['email']),
            if (widget.data['device_info'] != null)
              _buildInfoRow('Device:', widget.data['device_info']),

            SizedBox(height: 16),
            Text(
              'Is this you?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          if (_isLoading)
            Center(child: CircularProgressIndicator())
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: () => _respond(false),
                  child: Text('NO, DENY'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: () => _respond(true),
                  child: Text('YES, APPROVE'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
