class SignUpData {
  final String username;
  final String email;
  final String password;
  final DateTime birthDate;
  final String city;
  final bool isLawyer;
  final String? phoneNumber;
  final String? whatsappNumber;
  final String? specialization;
  final String? address;

  SignUpData({
    required this.username,
    required this.email,
    required this.password,
    required this.birthDate,
    required this.city,
    required this.isLawyer,
    this.phoneNumber,
    this.whatsappNumber,
    this.specialization,
    this.address,
  }) : assert(
          !isLawyer ||
              (phoneNumber != null &&
                  whatsappNumber != null &&
                  specialization != null &&
                  address != null),
          'Lawyer must provide all additional fields',
        );
}