import 'dart:io';
import 'package:aub_tue_wed/book_module/book_login_logic.dart';
import 'package:aub_tue_wed/book_module/book_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'book_service.dart';
import 'image_book_model.dart'; // Import the new model
import 'logged_user_model.dart';
import 'message_util.dart';

class BookForm extends StatefulWidget {
  final Datum? item;
  final bool editMode;

  BookForm({this.item, this.editMode = false});

  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  bool _changed = false;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _titleCtrl;
  late TextEditingController _authorCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _publishedYearCtrl;
  late TextEditingController _pagesCtrl;
  late TextEditingController _languageCtrl;
  late TextEditingController _descriptionCtrl;
  late TextEditingController _stockCtrl;
  late TextEditingController _priceCtrl;

  late LoggedUserModel _user;
  String _output = "";
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.editMode) {
      _titleCtrl = TextEditingController(text: widget.item!.title);
      _authorCtrl = TextEditingController(text: widget.item!.author);
      _categoryCtrl = TextEditingController(text: widget.item!.category);
      _publishedYearCtrl =
          TextEditingController(text: widget.item!.publishedYear.toString());
      _pagesCtrl = TextEditingController(text: widget.item!.pages.toString());
      _languageCtrl = TextEditingController(text: widget.item!.language);
      _descriptionCtrl = TextEditingController(text: widget.item!.description);
      _stockCtrl = TextEditingController(text: widget.item!.stock.toString());
      _priceCtrl = TextEditingController(text: widget.item!.price);
    } else {
      _titleCtrl = TextEditingController();
      _authorCtrl = TextEditingController();
      _categoryCtrl = TextEditingController();
      _publishedYearCtrl = TextEditingController();
      _pagesCtrl = TextEditingController();
      _languageCtrl = TextEditingController();
      _descriptionCtrl = TextEditingController();
      _stockCtrl = TextEditingController();
      _priceCtrl = TextEditingController();
    }
  }

  @override
  Widget build(BuildContext context) {
    _user = context.watch<BookLoginLogic>().loggedUser;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.of(context).pop(_changed);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              Navigator.of(context).pop(_changed);
            },
            icon: Icon(Icons.arrow_back_ios),
          ),
          title: Text(widget.editMode ? "Edit Book" : "Add Book"),
          actions: [widget.editMode ? _buildDeleteButton() : SizedBox()],
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return IconButton(
      onPressed: () async {
        bool? deleted = await showDeleteDialog(context);
        if (deleted ?? false) {
          BookService.delete(widget.item!.id, _user.token).then((value) {
            _changed = value;
            Navigator.of(context).pop(_changed);
          }).onError((e, s) {
            setState(() {
              _output = e.toString();
            });
          });
        }
      },
      icon: Icon(Icons.delete),
    );
  }

  Widget _buildBody() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.all(10),
        children: [
          _buildTextField(_titleCtrl, "Title"),
          _buildTextField(_authorCtrl, "Author"),
          _buildTextField(_categoryCtrl, "Category"),
          _buildTextField(_publishedYearCtrl, "Published Year",
              keyboardType: TextInputType.number),
          _buildTextField(_pagesCtrl, "Pages",
              keyboardType: TextInputType.number),
          _buildTextField(_languageCtrl, "Language"),
          _buildImageSelector(),
          _buildTextField(_descriptionCtrl, "Description", maxLines: 5),
          _buildTextField(_stockCtrl, "Stock",
              keyboardType: TextInputType.number),
          _buildTextField(_priceCtrl, "Price"),
          SizedBox(height: 20),
          _buildButton(),
          SizedBox(height: 10),
          _buildOutput(),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Widget _buildImageSelector() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElevatedButton.icon(
            onPressed: _pickImage,
            icon: Icon(Icons.image),
            label: Text("Select an Image"),
          ),
          SizedBox(height: 10),
          if (_selectedImage != null)
            Image.file(
              _selectedImage!,
              height: 100,
              fit: BoxFit.cover,
            )
          else if (widget.editMode && widget.item!.imageUrl != null)
            Image.network(
              widget.item!.imageUrl!,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Text('No image found'),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hintText,
      {TextInputType keyboardType = TextInputType.text, int? maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          border: OutlineInputBorder(),
          hintText: hintText,
        ),
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$hintText is required';
          }
          if (keyboardType == TextInputType.number) {
            if (int.tryParse(value) == null) {
              return 'Please enter a valid number';
            }
          }
          return null;
        },
      ),
    );
  }

  Widget _buildButton() {
    return ElevatedButton(
      onPressed: () {
        if (_formKey.currentState!.validate()) {
          if (widget.editMode) {
            _onUpdateBook();
          } else {
            _onAddBook();
          }
        }
      },
      child: Text("Save Book"),
    );
  }

  void _onAddBook() {
    ImageBookModel item = ImageBookModel(
      id: 0,
      title: _titleCtrl.text.trim(),
      author: _authorCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      publishedYear: int.tryParse(_publishedYearCtrl.text.trim()) ?? 0,
      pages: int.tryParse(_pagesCtrl.text.trim()) ?? 0,
      language: _languageCtrl.text.trim(),
      imageFile: _selectedImage,
      description: _descriptionCtrl.text.trim(),
      stock: int.tryParse(_stockCtrl.text.trim()) ?? 0,
      price: _priceCtrl.text.trim(),
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );

    BookService.insert(item, _user.token).then((value) {
      _changed = value;
      Navigator.of(context).pop(_changed);
    }).onError((e, s) {
      setState(() {
        _output = e.toString();
      });
    });
  }

 void _onUpdateBook() {
  ImageBookModel item = ImageBookModel(
    id: widget.item!.id,
    title: _titleCtrl.text.trim(),
    author: _authorCtrl.text.trim(),
    category: _categoryCtrl.text.trim(),
    publishedYear: int.tryParse(_publishedYearCtrl.text.trim()) ?? 0,
    pages: int.tryParse(_pagesCtrl.text.trim()) ?? 0,
    language: _languageCtrl.text.trim(),
    imageFile: _selectedImage,
    description: _descriptionCtrl.text.trim(),
    stock: int.tryParse(_stockCtrl.text.trim()) ?? 0,
    price: _priceCtrl.text.trim(),
    createdAt: widget.item!.createdAt ?? DateTime.now().toIso8601String(),
    updatedAt: DateTime.now().toIso8601String(),
  );

  BookService.update(item, _user.token).then((value) {
    _changed = value;
    Navigator.of(context).pop(_changed);
  }).onError((e, s) {
    setState(() {
      _output = e.toString();
    });
  });
}


  Widget _buildOutput() {
    return Text(_output);
  }
}
