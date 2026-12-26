/// Picture quality of a video file, from lowest to highest.
enum VideoQuality {
  sd("480p"),
  hd("720p"),
  fullHd("1080p"),
  ultraHd("4K");

  const VideoQuality(this.label);
  final String label;
}

/// Subscription plans. Prices are for display only: the app takes no payment.
enum Plan {
  basic("Basic", "\$4.99", VideoQuality.sd, 1),
  standard("Standard", "\$9.99", VideoQuality.fullHd, 3),
  premium("Premium", "\$14.99", VideoQuality.ultraHd, 5);

  const Plan(this.label, this.monthlyPrice, this.maxQuality, this.maxProfiles);

  final String label;
  final String monthlyPrice;
  final VideoQuality maxQuality;
  final int maxProfiles;

  /// Whether this plan can watch a title that needs [required].
  bool includes(Plan required) => index >= required.index;

  List<String> get features => [
        "Picture up to ${maxQuality.label}",
        maxProfiles == 1 ? "1 profile" : "Up to $maxProfiles profiles",
        if (this == Plan.premium)
          "All free films, including Premium films"
        else
          "Free films and series",
      ];

  static Plan? fromName(Object? name) {
    for (final plan in Plan.values) {
      if (plan.name == name) return plan;
    }
    return null;
  }
}
