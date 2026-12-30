class ApiEntityModel {
  final Map<String, dynamic> data;

  ApiEntityModel(Map<String, dynamic> json)
    : data = Map<String, dynamic>.unmodifiable(json);

  dynamic operator [](String key) => data[key];

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(data);
}
