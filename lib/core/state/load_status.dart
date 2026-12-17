/// Where a screen's data stands. One shared enum, so every loaded screen and
/// its loading/error UI speak the same states (plan §8).
enum LoadStatus { loading, ready, failure }
