import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ai_schedule_service.dart';

class RecommendationScreen extends StatelessWidget {
  const RecommendationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final aiService = Provider.of<AiScheduleService>(context);
    final analysis = aiService.currentAnalysis;

    // 1. ADDED: Show a loading spinner if the AI is still thinking
    if (aiService.isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('AI is analyzing your schedule...',
                  style: TextStyle(fontStyle: FontStyle.italic)),
            ],
          ),
        ),
      );
    }

    // 2. Handle Error State
    if (aiService.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(aiService.errorMessage!)),
      );
    }

    if (analysis == null) {
      return const Scaffold(body: Center(child: Text('No Analysis Data available.')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('AI Schedule Recommendation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSection(context, 'Detected Conflicts', analysis.conflicts,
                Colors.red.shade100, Icons.warning_amber_rounded),
            const SizedBox(height: 16),
            _buildSection(context, 'Ranked Tasks', analysis.rankedTasks,
                Colors.blue.shade100, Icons.format_list_numbered),
            const SizedBox(height: 16),
            _buildSection(
                context, 'Recommended Schedule', analysis.recommendedSchedule,
                Colors.green.shade100, Icons.calendar_today),
            const SizedBox(height: 16),
            _buildSection(context, 'Explanation', analysis.explanation,
                Colors.orange.shade100, Icons.lightbulb_outline),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content,
      Color bgColor, IconData icon) {

    // 3. IMPROVED: Check for placeholder/template strings
    // We clean the content here in case asterisks were missed by the service
    String displayContent = content.replaceAll('*', '').trim();

    bool isPlaceholderError = displayContent.contains('\${') ||
        displayContent.contains('placeholder');

    return Card(
      color: bgColor,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 28, color: Colors.black87),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(),
            Text(
              isPlaceholderError
                  ? "The AI received incomplete time data. Please make sure your tasks have specific start and end times."
                  : (displayContent.isEmpty ? "No information provided." : displayContent),
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: isPlaceholderError ? Colors.red.shade900 : Colors.black87,
                fontWeight: isPlaceholderError ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}