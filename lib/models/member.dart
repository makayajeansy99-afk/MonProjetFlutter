class Member {
  final String id, name, phone;
  final int contribution;
  const Member({required this.id, required this.name, required this.phone, required this.contribution});
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone, 'contribution': contribution};
  factory Member.fromJson(Map<String, dynamic> json) => Member(id: json['id'], name: json['name'], phone: json['phone'], contribution: json['contribution']);
}
