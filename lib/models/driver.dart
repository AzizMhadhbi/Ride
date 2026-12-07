/// Immutable [Driver] model.
///
/// A driver is embedded inside every [Ride] and is never mutated after
/// creation, so widgets can safely share the same instance (and `const`
/// constructors stay possible).
class Driver {
  const Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.avatarAsset,
    required this.university,
    required this.rating,
    required this.isVerified,
  });

  /// Stable identifier, e.g. `"d01"`.
  final String id;

  /// Full display name, e.g. `"Ahmed Ben Salah"`.
  final String name;

  /// International phone number WITHOUT spaces, e.g. `"+21620123456"`.
  /// This exact format is what `tel:`, `sms:` and `wa.me` links need.
  final String phone;

  /// Path of the avatar inside `assets/images/`, e.g. `"assets/images/avatar_1.png"`.
  final String avatarAsset;

  /// University or higher-education institute the driver studies/works at.
  final String university;

  /// Average rating from 0.0 to 5.0 (one decimal).
  final double rating;

  /// Whether the driver's student card was verified by the app team.
  final bool isVerified;

  /// Creates a [Driver] from one entry of `assets/data/rides.json`.
  ///
  /// `as num` (instead of `as double`) is used for numbers because JSON has no
  /// int/double distinction: `5` and `5.0` both arrive as `num`.
  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      avatarAsset: json['avatarAsset'] as String,
      university: json['university'] as String,
      rating: (json['rating'] as num).toDouble(),
      isVerified: json['isVerified'] as bool,
    );
  }

  /// Converts the driver back to a JSON map (mirror of [fromJson]).
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'phone': phone,
      'avatarAsset': avatarAsset,
      'university': university,
      'rating': rating,
      'isVerified': isVerified,
    };
  }

  /// Returns a copy where only the given fields are replaced.
  Driver copyWith({
    String? id,
    String? name,
    String? phone,
    String? avatarAsset,
    String? university,
    double? rating,
    bool? isVerified,
  }) {
    return Driver(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      university: university ?? this.university,
      rating: rating ?? this.rating,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
