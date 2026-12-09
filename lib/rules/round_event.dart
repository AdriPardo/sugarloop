/// Last thing that happened in a round, for sound, haptics, and the HUD.
///
/// - [merge]: two sweets merged.
/// - [overflow]: the jar spilled and a life was lost.
/// - [gameOver]: the last life was lost.
/// - [dissolved]: a licorice dissolved.
/// - [drop]: the player dropped a sweet.
enum RoundEvent { none, drop, merge, overflow, gameOver, dissolved }

/// What a novelty announcement is about.
enum RoundUnlock { none, novelty }
