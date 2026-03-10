import 'package:practical_test/models/weather_data.dart';

import '../core/network/api_service.dart';
import '../models/item_model.dart';

class ItemRepository {
  final ApiService _apiService;

  ItemRepository({required ApiService apiService}) : _apiService = apiService;

  Future<List<ItemModel>> getItems() async {
    final response = await _apiService.get('/items');
    final List<dynamic> data = response as List<dynamic>;
    return data.map((json) => ItemModel.fromJson(json)).toList();
  }

  Future<ItemModel> getItemById(int id) async {
    final response = await _apiService.get('/items/$id');
    return ItemModel.fromJson(response);
  }

  Future<ItemModel> createItem(ItemModel item) async {
    final response = await _apiService.post('/items', body: item.toJson());
    return ItemModel.fromJson(response);
  }

  Future<ItemModel> updateItem(ItemModel item) async {
    final response = await _apiService.put(
      '/items/${item.id}',
      body: item.toJson(),
    );
    return ItemModel.fromJson(response);
  }

  Future<void> deleteItem(int id) async {
    await _apiService.delete('/items/$id');
  }

  Future<WeatherData> getWeatherDetail(String city) async{
    final response = await _apiService.get('?q=$city&appid=d7b950541d7264a3b3df80a8b6f2cbf7');
    return WeatherData.fromJson(response);
  }
}
