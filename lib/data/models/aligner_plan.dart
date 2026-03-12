/// Model for aligner treatment plan tracking
/// 
/// Handles calculations for current aligner number, next change date,
/// and days remaining until next change.
/// 
/// Note: This model is NOT stored directly in Hive. It's used as a
/// calculation helper by UserSettings which stores the primitive fields.
class AlignerPlan {
  final int currentAlignerNumber;
  final int daysPerAligner;
  final DateTime treatmentStartDate;

  /// Total number of aligners in treatment (null if unknown)
  final int? totalAligners;

  AlignerPlan({
    required this.currentAlignerNumber,
    required this.daysPerAligner,
    required this.treatmentStartDate,
    this.totalAligners,
  }) {
    // Validate inputs
    if (currentAlignerNumber < 1) {
      throw ArgumentError('Current aligner number must be >= 1');
    }
    if (daysPerAligner < 1) {
      throw ArgumentError('Days per aligner must be >= 1');
    }
  }

  /// Create default plan for new user
  factory AlignerPlan.defaultPlan() {
    return AlignerPlan(
      currentAlignerNumber: 1,
      daysPerAligner: 14,
      treatmentStartDate: DateTime.now(),
    );
  }

  /// Total days elapsed since treatment start (as of [referenceDate])
  int daysSinceStart(DateTime referenceDate) {
    final start = DateTime(
      treatmentStartDate.year,
      treatmentStartDate.month,
      treatmentStartDate.day,
    );
    final ref = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    return ref.difference(start).inDays;
  }

  /// Days elapsed in current aligner cycle (0 to daysPerAligner - 1)
  int daysInCurrentAligner(DateTime referenceDate) {
    final totalDays = daysSinceStart(referenceDate);
    return totalDays % daysPerAligner;
  }

  /// Days until next aligner change (1 to daysPerAligner)
  int daysUntilNextChange(DateTime referenceDate) {
    final daysInCurrent = daysInCurrentAligner(referenceDate);
    return daysPerAligner - daysInCurrent;
  }

  /// Date of next aligner change
  DateTime nextChangeDate(DateTime referenceDate) {
    final daysUntil = daysUntilNextChange(referenceDate);
    final ref = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    return ref.add(Duration(days: daysUntil));
  }

  /// Progress percentage in current aligner (0.0 to 1.0)
  double currentAlignerProgress(DateTime referenceDate) {
    final daysInCurrent = daysInCurrentAligner(referenceDate);
    return daysInCurrent / daysPerAligner;
  }

  /// Estimated total treatment days (null if totalAligners is unknown)
  int? get estimatedTotalDays {
    if (totalAligners == null) return null;
    return totalAligners! * daysPerAligner;
  }

  /// Days remaining in entire treatment (null if totalAligners is unknown)
  int? daysRemainingInTreatment(DateTime referenceDate) {
    if (totalAligners == null) return null;
    final totalDays = daysSinceStart(referenceDate);
    final estimated = estimatedTotalDays;
    if (estimated == null) return null;
    return estimated - totalDays;
  }

  /// Move to next aligner (manual change by user)
  /// Adjusts treatment start date so that current date is start of new aligner
  /// Create a new plan for the next aligner
  /// 
  /// Adjusts treatment start date so that [referenceDate] is day 0 of new aligner
  AlignerPlan moveToNextAligner(DateTime referenceDate) {
    final daysInCurrent = daysInCurrentAligner(referenceDate);
    
    // Adjust start date: move forward by the days remaining in current aligner
    final newStartDate = treatmentStartDate.add(Duration(days: daysPerAligner - daysInCurrent));
    
    return AlignerPlan(
      currentAlignerNumber: currentAlignerNumber + 1,
      daysPerAligner: daysPerAligner,
      treatmentStartDate: newStartDate,
      totalAligners: totalAligners,
    );
  }

  /// Check if aligner change is due (on or after change date)
  bool isChangeDue(DateTime referenceDate) {
    return daysInCurrentAligner(referenceDate) >= daysPerAligner;
  }

  AlignerPlan copyWith({
    int? currentAlignerNumber,
    int? daysPerAligner,
    DateTime? treatmentStartDate,
    int? totalAligners,
  }) {
    return AlignerPlan(
      currentAlignerNumber: currentAlignerNumber ?? this.currentAlignerNumber,
      daysPerAligner: daysPerAligner ?? this.daysPerAligner,
      treatmentStartDate: treatmentStartDate ?? this.treatmentStartDate,
      totalAligners: totalAligners ?? this.totalAligners,
    );
  }
}
