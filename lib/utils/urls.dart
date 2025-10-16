class Urls {
  static const String _baseUrl = 'http://35.73.30.144:2008/api/v1';
  static const String getProductsUrl = '$_baseUrl/ReadProduct';
  static const String updateProductUrl = '$_baseUrl/UpdateProduct';
  static String deleteProductUrls(String id) => '$_baseUrl/DeleteProduct/$id';


}