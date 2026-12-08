/// Intensidade de exercício físico e a água extra somada à estimativa.
enum ExerciseLevel {
  sedentary('Sedentário', 0),
  light('Leve', 350),
  moderate('Moderado', 700),
  intense('Intenso', 1000);

  const ExerciseLevel(this.label, this.extraMl);

  final String label;
  final int extraMl;
}

/// Estimativa simples: 35 ml por kg, mais o extra do exercício,
/// arredondada para múltiplos de 50 ml. Não substitui orientação profissional.
int estimateGoalMl(double weightKg, ExerciseLevel level) {
  final total = weightKg * 35 + level.extraMl;
  return (total / 50).round() * 50;
}
