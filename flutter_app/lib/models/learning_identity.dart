// Reviewed same-sense pairs only. Never infer identity from Korean spelling.
// Persisted card IDs, answers and individual review records remain unchanged.
const sharedLearningPairs = <String, String>{
  'sign:coffee': 'coffee',
  'sign:takeaway': 'takeaway',
  'sign:gimbap': 'gimbap',
  'sign:menu': 'menu',
  'sign:pharmacy': 'pharmacy',
  'sign:open': 'open',
  'sign:store': 'store',
  'sign:checkout': 'checkout',
  'sign:exit': 'exit',
  'sign:parking': 'parking',
};

String learningIdentity(String id) => sharedLearningPairs[id] ?? id;

T? sharedLearningValue<T>(String id, Map<String, T> values) {
  for (final candidate in sharedLearningIds(id)) {
    if (values[candidate] != null) return values[candidate];
  }
  return null;
}

Iterable<String> sharedLearningIds(String id) sync* {
  // A card's own saved state takes priority over its paired presentation.
  yield id;
  final paired = sharedLearningPairs[id];
  if (paired != null) {
    yield paired;
  } else {
    for (final entry in sharedLearningPairs.entries) {
      if (entry.value == id) yield entry.key;
    }
  }
}
