// coverage:ignore-file
import 'package:logger/logger.dart';

final appLogger = Logger(
  printer: PrettyPrinter(methodCount: 3, errorMethodCount: 10, lineLength: 100),
);
