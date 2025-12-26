import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

class NlpClassifier {
  static const int maxLen = 20;
  late Interpreter _categoryInterpreter;
  late Interpreter _priorityInterpreter;

  late Map<String, dynamic> _wordIndex;
  late Map<String, dynamic> _categoryLabelMap;
  late Map<String, dynamic> _priorityLabelMap;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  Future<void> init() async {
    try {
      // 1) Load models with options
      final options = InterpreterOptions();
      
      _categoryInterpreter = await Interpreter.fromAsset(
        'data/models/todo_category.tflite',
        options: options,
      );
      
      _priorityInterpreter = await Interpreter.fromAsset(
        'data/models/todo_priority.tflite',
        options: options,
      );

      // Allocate tensors explicitly
      _categoryInterpreter.allocateTensors();
      _priorityInterpreter.allocateTensors();

      log('Category input shape: ${_categoryInterpreter.getInputTensor(0).shape}');
      log('Category output shape: ${_categoryInterpreter.getOutputTensor(0).shape}');
      log('Priority input shape: ${_priorityInterpreter.getInputTensor(0).shape}');
      log('Priority output shape: ${_priorityInterpreter.getOutputTensor(0).shape}');

      // 2) Load JSON configs
      final wordIndexJson =
          await rootBundle.loadString('data/config/word_index.json');
      _wordIndex = json.decode(wordIndexJson);

      final categoryLabelJson =
          await rootBundle.loadString('data/config/category_label_map.json');
      _categoryLabelMap = json.decode(categoryLabelJson);

      final priorityLabelJson =
          await rootBundle.loadString('data/config/priority_label_map.json');
      _priorityLabelMap = json.decode(priorityLabelJson);

      _initialized = true;
      log('NlpClassifier initialized successfully');
    } catch (e) {
      log('Error initializing NlpClassifier: $e');
      rethrow;
    }
  }

  List<int> _textToSequence(String text) {
    final cleaned = text.toLowerCase();
    final tokens =
        cleaned.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();

    final oovId = _wordIndex['<OOV>'] ?? 1;

    List<int> seq = [];
    for (final token in tokens) {
      final id = _wordIndex[token];

      if (id is int) {
        seq.add(id);
      } else if (id is double) {
        seq.add(id.toInt());
      } else {
        seq.add(oovId is int ? oovId : 1);
      }

      if (seq.length >= maxLen) break;
    }

    while (seq.length < maxLen) {
      seq.add(0);
    }

    return seq;
  }

  int _argMax(List<double> array) {
    var maxVal = array[0];
    var maxIdx = 0;
    for (var i = 1; i < array.length; i++) {
      if (array[i] > maxVal) {
        maxVal = array[i];
        maxIdx = i;
      }
    }
    return maxIdx;
  }

  Map<int, String> _invertLabelMap(Map<String, dynamic> labelMap) {
    final Map<int, String> result = {};
    labelMap.forEach((key, value) {
      if (value is int) {
        result[value] = key;
      } else if (value is double) {
        result[value.toInt()] = key;
      }
    });
    return result;
  }

  String predictCategory(String text) {
    if (!_initialized) {
      throw Exception('NlpClassifier not initialized. Call init() first.');
    }

    try {
      final inputSeq = _textToSequence(text);
      log('Category input sequence: $inputSeq');

      // Prepare input as 2D list [1, 20]
      var input = [inputSeq.map((e) => e.toDouble()).toList()];

      // Prepare output buffer [1, 7]
      var output = [List<double>.filled(7, 0.0)];

      // Run inference
      _categoryInterpreter.run(input, output);

      final probs = output[0];
      final idx = _argMax(probs);
      
      log('Category probs for "$text": $probs');
      log('Category argmax index: $idx');

      final inverted = _invertLabelMap(_categoryLabelMap);
      return inverted[idx] ?? 'unknown';
    } catch (e) {
      log('Error in predictCategory: $e');
      return 'error';
    }
  }

  String predictPriority(String text) {
    if (!_initialized) {
      throw Exception('NlpClassifier not initialized. Call init() first.');
    }

    try {
      final inputSeq = _textToSequence(text);
      log('Priority input sequence: $inputSeq');

      // Check interpreter state
      log('Priority interpreter input shape: ${_priorityInterpreter.getInputTensor(0).shape}');
      log('Priority interpreter output shape: ${_priorityInterpreter.getOutputTensor(0).shape}');

      // Prepare input as 2D list [1, 20]
      var input = [inputSeq.map((e) => e.toDouble()).toList()];

      // Prepare output buffer [1, 4]
      var output = [List<double>.filled(4, 0.0)];

      // Run inference
      _priorityInterpreter.run(input, output);

      final probs = output[0];
      final idx = _argMax(probs);
      
      log('Priority probs for "$text": $probs');
      log('Priority argmax index: $idx');

      final inverted = _invertLabelMap(_priorityLabelMap);
      return inverted[idx] ?? 'unknown';
    } catch (e, stackTrace) {
      log('Error in predictPriority: $e');
      log('Stack trace: $stackTrace');
      return 'error';
    }
  }

  void close() {
    _categoryInterpreter.close();
    _priorityInterpreter.close();
  }
}
