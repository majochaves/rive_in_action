/// What the potion is doing. The values of the Rive file's `PotionState`
/// enum, so the names must match.
enum PotionState {
  /// Resting: the liquid sways gently.
  idle,

  /// Bubbling away.
  brewing,

  /// Finished: the bottle hops and its glow swells, then it reports the reveal.
  done,
}

/// The liquid's colour. One file, several colours.
enum PotionColor {
  purple,
  teal,
  amber,
  rose;

  /// The number the Rive file's `color` property expects.
  ///
  /// An exhaustive switch rather than [index]: reordering the enum must
  /// never change what the file shows.
  int get riveValue => switch (this) {
    PotionColor.purple => 0,
    PotionColor.teal => 1,
    PotionColor.amber => 2,
    PotionColor.rose => 3,
  };
}
