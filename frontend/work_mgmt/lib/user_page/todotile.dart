import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TodoTile extends StatefulWidget {
  final Map<String, dynamic> task;
  final bool taskcompleted;
  final Function(bool?)? onChanged;
  final VoidCallback? summary;

  const TodoTile({
    super.key,
    required this.task,
    required this.taskcompleted,
    required this.onChanged,
    required this.summary,
  });

  @override
  State<TodoTile> createState() => _TodoTileState();
}

class _TodoTileState extends State<TodoTile> {
  bool showSummaries = false;

  @override
  Widget build(BuildContext context) {
    String title = widget.task['title'] ?? '';
    String time = widget.task['time'] ?? '';
    String date = widget.task['date'] ?? '';
    String dueDate = widget.task['dueDate'] ?? '';

    String formattedDate = '';
    String formattedDueDate = '';

    try {
      formattedDate = DateFormat.yMMMd().format(
        DateFormat('dd-MM-yyyy').parse(date),
      );
    } catch (_) {}

    try {
      formattedDueDate = DateFormat.yMMMd().format(
        DateFormat('dd-MM-yyyy').parse(dueDate),
      );
    } catch (_) {}

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffFCFFC1),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: widget.taskcompleted,
              onChanged: widget.onChanged,
              activeColor: Colors.black,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text("Date: $formattedDate"),
                  Text("Time: $time"),
                  Text("Due Date: $formattedDueDate"),
                  if (showSummaries &&
                      (widget.task['summaries'] ?? []).isNotEmpty) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'Summaries:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    ...((widget.task['summaries'] ?? []) as List).map<Widget>((
                      summary,
                    ) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          '📅 ${summary['date']} - ${summary['text']}',
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  onPressed: widget.summary,
                  icon: const Icon(Icons.summarize),
                  color: Colors.black87,
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      showSummaries = !showSummaries;
                    });
                  },
                  icon: Icon(
                    showSummaries ? Icons.visibility_off : Icons.remove_red_eye,
                  ),
                  color: Colors.black,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
