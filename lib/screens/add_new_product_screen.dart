import 'dart:convert';
import 'package:crud_api_app/widgets/snacbar_messages.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class AddNewProductScreen extends StatefulWidget {
  const AddNewProductScreen({super.key});

  @override
  State<AddNewProductScreen> createState() => _AddNewProductScreenState();
}

class _AddNewProductScreenState extends State<AddNewProductScreen> {
  bool _addProductInProgress = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add New Product')),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'Product Name',
                    labelText: 'Product Name',
                  ),
                ),
                TextFormField(
                  controller: _codeController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: '54ek12I3',
                    labelText: 'Product Code',
                  ),
                ),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: '50',
                    labelText: 'Product Quantity',
                  ),
                ),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: '500',
                    labelText: 'Product Price',
                  ),
                ),
                TextFormField(
                  controller: _imageController,
                  decoration: InputDecoration(
                    hintText: 'Image URl',
                    labelText: 'Image URL',
                  ),
                ),
                SizedBox(height: 18),
                Visibility(
                  visible: _addProductInProgress == false,
                  replacement: Center(
                    child: CircularProgressIndicator(),
                  ),
                  child: FilledButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        await _onTapAddProductButton();
                      }
                    },
                    child: Text('Add Product'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onTapAddProductButton() async {
    _addProductInProgress = true;
    setState(() {

    });
    //prepare URI to request
    Uri uri = Uri.parse('http://35.73.30.144:2008/api/v1/CreateProduct');

    //prepare data
    int totalPrice =
        int.parse(_priceController.text) * int.parse(_quantityController.text);
    Map<String, dynamic> requestBody = {
      "ProductName": _nameController.text,
      "ProductCode": _codeController.text,
      "Img": _imageController.text,
      "Qty": int.parse(_quantityController.text),
      "UnitPrice": int.parse(_priceController.text),
      "TotalPrice": totalPrice,
    };

    // request with data

    Response response = await post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody));
    print(response.statusCode);
    print(response.body);

    if(response.statusCode == 200){
      final decodedJson = jsonDecode(response.body);
      if(decodedJson['status'] == 'success'){
        _clearTextFields();
        showSnackBarMessages(context,'Product Created Successfully');
      }else{
        String errorMessage = decodedJson['data'];

        showSnackBarMessages(context, errorMessage);
      }
    }

    _addProductInProgress = false;
    setState(() {

    });
  }

  void _clearTextFields(){
    _nameController.clear();
    _codeController.clear();
    _priceController.clear();
    _quantityController.clear();
    _imageController.clear();
  }


  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    super.dispose();
  }
}
