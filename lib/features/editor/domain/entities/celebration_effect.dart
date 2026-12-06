import 'package:equatable/equatable.dart';

enum CelebrationType {
  confetti('Confetti', '🎉'),
  sparkles('Sparkles', '✨'),
  hearts('Hearts', '💖');

  const CelebrationType(this.label, this.icon);
  final String label;
  final String icon;
}

class CelebrationStamp extends Equatable {
  const CelebrationStamp({
    required this.id,
    required this.type,
    required this.seed,
  });

  final String id;
  final CelebrationType type;
  final int seed;

  @override
  List<Object?> get props => [id, type, seed];
}
