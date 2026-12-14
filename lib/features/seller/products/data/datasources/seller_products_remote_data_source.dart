import 'package:dio/dio.dart';

import '../../../../../core/config/api_endpoints.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/network/exceptions/api_exception.dart';
import '../../../../../core/network/models/api_response_model.dart';
import '../models/seller_product_model.dart';

typedef MultipartFileFactory = Future<MultipartFile> Function(String filePath);

/// Remote API contract for Seller product management (`/products`).
abstract class SellerProductsRemoteDataSource {
  Future<ApiPaginatedList<SellerProductModel>> fetchMyProducts({
    required int page,
    required int limit,
    String? inventory,
  });

  Future<SellerProductModel> fetchMyProductById(String productId);

  Future<SellerProductModel> createProduct({
    required String name,
    required double price,
    required int stock,
    required String imageFilePath,
  });

  Future<SellerProductModel> updateProduct({
    required String productId,
    String? name,
    double? price,
    int? stock,
    String? imageFilePath,
  });

  Future<void> deleteProduct(String productId);
}

/// Dio-backed implementation of [SellerProductsRemoteDataSource].
class SellerProductsRemoteDataSourceImpl
    implements SellerProductsRemoteDataSource {
  const SellerProductsRemoteDataSourceImpl(
    this._client, {
    MultipartFileFactory? multipartFactory,
  }) : _multipartFactory = multipartFactory;

  final DioClient _client;
  final MultipartFileFactory? _multipartFactory;

  @override
  Future<ApiPaginatedList<SellerProductModel>> fetchMyProducts({
    required int page,
    required int limit,
    String? inventory,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (inventory != null && inventory.isNotEmpty) 'inventory': inventory,
    };

    final response = await _client.get(
      ApiEndpoints.products,
      queryParameters: query,
    );

    return ApiResponseModel.parsePaginatedList(
      response,
      SellerProductModel.fromJson,
      fallbackPage: page,
      fallbackLimit: limit,
    );
  }

  @override
  Future<SellerProductModel> fetchMyProductById(String productId) async {
    final response = await _client.get(ApiEndpoints.productById(productId));
    return _unwrapProduct(response);
  }

  @override
  Future<SellerProductModel> createProduct({
    required String name,
    required double price,
    required int stock,
    required String imageFilePath,
  }) async {
    final imageFile = await _buildMultipartFile(imageFilePath);
    final formData = FormData.fromMap({
      'name': name,
      'price': price.toStringAsFixed(2),
      'stock': stock.toString(),
      'image': imageFile,
    });

    final response = await _client.post(
      ApiEndpoints.products,
      data: formData,
    );
    return _unwrapProduct(response);
  }

  @override
  Future<SellerProductModel> updateProduct({
    required String productId,
    String? name,
    double? price,
    int? stock,
    String? imageFilePath,
  }) async {
    final fields = <String, dynamic>{
      if (name != null) 'name': name,
      if (price != null) 'price': price.toStringAsFixed(2),
      if (stock != null) 'stock': stock.toString(),
      if (imageFilePath != null && imageFilePath.isNotEmpty)
        'image': await _buildMultipartFile(imageFilePath),
    };

    final formData = FormData.fromMap(fields);
    final response = await _client.patch(
      ApiEndpoints.productById(productId),
      data: formData,
    );
    return _unwrapProduct(response);
  }

  @override
  Future<void> deleteProduct(String productId) async {
    final response = await _client.delete(ApiEndpoints.productById(productId));
    final body = response.data;
    if (body == null) {
      throw ApiException(
        message: 'Empty response from server.',
        statusCode: response.statusCode,
      );
    }
    final parsed = ApiResponseModel<dynamic>.fromJson(body, null);
    if (!parsed.success) {
      throw ApiException(
        message: parsed.message.isNotEmpty ? parsed.message : 'Delete failed.',
        statusCode: parsed.statusCode ?? response.statusCode,
      );
    }
  }

  Future<MultipartFile> _buildMultipartFile(String path) {
    final override = _multipartFactory;
    if (override != null) {
      return override(path);
    }
    return MultipartFile.fromFile(path);
  }

  SellerProductModel _unwrapProduct(Response<Map<String, dynamic>> response) {
    final body = response.data;
    if (body == null) {
      throw ApiException(
        message: 'Empty response from server.',
        statusCode: response.statusCode,
      );
    }

    final envelope = ApiResponseModel<SellerProductModel>.fromJson(
      body,
      (rawData) {
        if (rawData is Map<String, dynamic>) {
          return SellerProductModel.fromJson(rawData);
        }
        throw const ApiException(message: 'Unexpected product payload.');
      },
    );

    if (!envelope.success) {
      throw ApiException(
        message:
            envelope.message.isNotEmpty ? envelope.message : 'Request failed.',
        statusCode: envelope.statusCode ?? response.statusCode,
      );
    }
    final data = envelope.data;
    if (data == null) {
      throw ApiException(
        message: 'Missing product data in response.',
        statusCode: envelope.statusCode ?? response.statusCode,
      );
    }
    return data;
  }
}
