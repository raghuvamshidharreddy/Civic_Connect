import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/issue.dart';
import 'package:path/path.dart' as path;

final supabaseProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final issueRepositoryProvider = Provider<IssueRepository>((ref) {
  return IssueRepository(ref.watch(supabaseProvider));
});

final issuesListProvider = FutureProvider<List<Issue>>((ref) {
  return ref.watch(issueRepositoryProvider).getIssues();
});

class IssueRepository {
  final SupabaseClient _supabase;

  IssueRepository(this._supabase);

  // Fetch all issues
  Future<List<Issue>> getIssues() async {
    try {
      final data = await _supabase
          .from('issues')
          .select()
          .order('reported_at', ascending: false);

      return (data as List).map((json) => Issue.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching issues: $e');
      rethrow;
    }
  }

  // Upload image to Supabase Storage and return URL
  Future<String> uploadImage(File file) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${path.basename(file.path)}';

      await _supabase.storage.from('issue_images').upload(fileName, file);

      return _supabase.storage.from('issue_images').getPublicUrl(fileName);
    } catch (e) {
      debugPrint('Error uploading image: $e');
      rethrow;
    }
  }

  // Submit a new issue
  Future<void> submitIssue({
    required File image,
    required double latitude,
    required double longitude,
    required String description,
  }) async {
    try {
      // 1. Upload image
      final imageUrl = await uploadImage(image);

      // 2. Determine category (simulated ML categorization)
      final category = _simulateCategorization(description);

      // 3. Create issue object
      final newIssue = Issue(
        id: '', // Supabase will auto-generate if we leave it handled by DB or create a UUID here
        description: description,
        category: category,
        status: 'Pending',
        latitude: latitude,
        longitude: longitude,
        reportedAt: DateTime.now(),
        imageUrl: imageUrl,
      );

      // 4. Insert to database
      await _supabase.from('issues').insert(newIssue.toJson());
    } catch (e) {
      debugPrint('Error submitting issue: $e');
      rethrow;
    }
  }

  // Simple keyword-based categorization
  String _simulateCategorization(String description) {
    final lowerDesc = description.toLowerCase();
    if (lowerDesc.contains('pot hole') ||
        lowerDesc.contains('pothole') ||
        lowerDesc.contains('road')) {
      return 'Roads';
    } else if (lowerDesc.contains('water') ||
        lowerDesc.contains('pipe') ||
        lowerDesc.contains('leak')) {
      return 'Water';
    } else if (lowerDesc.contains('garbage') ||
        lowerDesc.contains('trash') ||
        lowerDesc.contains('waste')) {
      return 'Sanitation';
    } else if (lowerDesc.contains('light') ||
        lowerDesc.contains('electricity') ||
        lowerDesc.contains('wire')) {
      return 'Electricity';
    }
    return 'General';
  }
}
