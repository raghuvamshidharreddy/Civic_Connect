import '../models/issue.dart';

List<Issue> get mockIssues => [
  Issue(
    id: 'iss-1',
    description: 'Pothole on Main St. causing traffic delay',
    category: 'Roads',
    status: 'Submitted',
    latitude: 23.3441, 
    longitude: 85.3094,
    reportedAt: DateTime.now().subtract(const Duration(hours: 2)),
    imageUrl: 'https://images.unsplash.com/photo-1515162816999-a0c47dc192f7?ixlib=rb-1.2.1&auto=format&fit=crop&w=500&q=60',
  ),
  Issue(
    id: 'iss-2',
    description: 'Streetlight broken near park',
    category: 'Electricity',
    status: 'In Progress',
    latitude: 23.35,
    longitude: 85.32,
    reportedAt: DateTime.now().subtract(const Duration(days: 1)),
    imageUrl: 'https://images.unsplash.com/photo-1506755490089-ce04d9c7c00e?ixlib=rb-1.2.1&auto=format&fit=crop&w=500&q=60',
  ),
  Issue(
    id: 'iss-3',
    description: 'Garbage dump overflowing outside school',
    category: 'Sanitation',
    status: 'Under Review',
    latitude: 23.36,
    longitude: 85.31,
    reportedAt: DateTime.now().subtract(const Duration(minutes: 30)),
    imageUrl: 'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?ixlib=rb-1.2.1&auto=format&fit=crop&w=500&q=60',
  ),
  Issue(
    id: 'iss-4',
    description: 'Water pipeline burst on circular road',
    category: 'Water',
    status: 'Resolved',
    latitude: 23.33,
    longitude: 85.34,
    reportedAt: DateTime.now().subtract(const Duration(days: 2)),
    imageUrl: 'https://images.unsplash.com/photo-1584985552327-040cb20e3aed?ixlib=rb-1.2.1&auto=format&fit=crop&w=500&q=60',
  ),
];
