import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:image_picker/image_picker.dart';


class ImageClassificationview extends StatefulWidget {
  const ImageClassificationview({super.key, required this.title});

  final String title;

  @override
  State<ImageClassificationview> createState() => _ImageClassificationviewState();
}

class _ImageClassificationviewState extends State<ImageClassificationview> {
  File? image;
  late ImagePicker imagePicker;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    imagePicker = ImagePicker();
    final ImageLabelerOptions options = ImageLabelerOptions(confidenceThreshold: 0.5);
    final imageLabeler = ImageLabeler(options: options);
  }

  chooseImage() async {
    XFile? selectedImage = await imagePicker.pickImage(source: ImageSource.gallery);
    if(selectedImage != null){
      image = File(selectedImage.path);
      performImageLabelling();
      setState(() {
        image;
      });
    }
  }

  captureImage() async {
    XFile? selectedImage = await imagePicker.pickImage(source: ImageSource.camera);
    if(selectedImage != null){
      image = File(selectedImage.path);
      performImageLabelling();
      setState(() {
        image;
      });
    }
  }

  String results = " ";

  performImageLabelling()async{
    results = "";
    InputImage inputImage =InputImage.fromFile(image!);

    final ImageLabelerOptions options = ImageLabelerOptions(confidenceThreshold: 0.5);
    final imageLabeler = ImageLabeler(options: options);

    final List<ImageLabel> labels = await imageLabeler.processImage(inputImage);

    for (ImageLabel label in labels) {
      final String text = label.label;
      final int index = label.index;
      final double confidence = label.confidence;
      print(text + "  "+ confidence.toString());
      results+= text + " "+confidence.toStringAsFixed(2)+ "\n";
    }

    setState(() {
      results;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              image == null
                  ? Icon(
                Icons.image_outlined,
                size: 150,
              )
                  : Image.file(image!),
              ElevatedButton(onPressed: () {
                chooseImage();
              },onLongPress: (){
                captureImage();
              }, child: Text('Choose/Capture')),
              Text(results)
            ],
          ),
        ),
      ),
    );
  }
}