class Contact {
  final int? id;
  final String name;
  final String company;
  final String jobTitle;
  final String phone;
  final String email;
  final String address;
  final String website;
  final String rawText;

  Contact({
    this.id,
    required this.name,
    this.company = '',
    this.jobTitle = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.website = '',
    this.rawText = '',
  });

  factory Contact.fromJson(Map<String, dynamic> j) => Contact(
        id: j['id'] as int?,
        name: (j['name'] ?? '') as String,
        company: (j['company'] ?? '') as String,
        jobTitle: (j['job_title'] ?? '') as String,
        phone: (j['phone'] ?? '') as String,
        email: (j['email'] ?? '') as String,
        address: (j['address'] ?? '') as String,
        website: (j['website'] ?? '') as String,
        rawText: (j['raw_text'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'company': company,
        'job_title': jobTitle,
        'phone': phone,
        'email': email,
        'address': address,
        'website': website,
        'raw_text': rawText,
      };
}