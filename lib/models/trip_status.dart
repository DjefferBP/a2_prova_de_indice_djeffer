enum TripStatus {
  pronta('PRONTA'),
  emAndamento('EM_ANDAMENTO'),
  concluida('CONCLUÍDA'),
  cancelada('CANCELADA');

  final String label;
  const TripStatus(this.label);

  static TripStatus fromLabel(String label) =>
      TripStatus.values.firstWhere((e) => e.label == label);
}
