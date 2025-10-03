import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Performance Service for monitoring and optimizing app performance
class PerformanceService {
  static final FirebasePerformance _performance = FirebasePerformance.instance;
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  static final Connectivity _connectivity = Connectivity();
  
  static final Map<String, Trace> _activeTraces = {};
  static final Map<String, HttpMetric> _activeHttpMetrics = {};
  static final List<PerformanceMetric> _metrics = [];
  
  static bool _isInitialized = false;
  static String? _deviceModel;
  static String? _osVersion;
  static String? _connectivityType;

  /// Initialize performance monitoring
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Enable performance monitoring
      await _performance.setPerformanceCollectionEnabled(true);
      
      // Get device information
      await _getDeviceInfo();
      
      // Monitor connectivity
      _monitorConnectivity();
      
      _isInitialized = true;
      debugPrint('Performance service initialized successfully');
    } catch (e) {
      debugPrint('Failed to initialize performance service: $e');
    }
  }

  /// Start a performance trace
  static Future<void> startTrace(String traceName) async {
    try {
      if (_activeTraces.containsKey(traceName)) {
        debugPrint('Trace $traceName already active');
        return;
      }

      final trace = _performance.newTrace(traceName);
      await trace.start();
      _activeTraces[traceName] = trace;
      
      debugPrint('Started trace: $traceName');
    } catch (e) {
      debugPrint('Failed to start trace $traceName: $e');
    }
  }

  /// Stop a performance trace
  static Future<void> stopTrace(String traceName) async {
    try {
      final trace = _activeTraces.remove(traceName);
      if (trace != null) {
        await trace.stop();
        debugPrint('Stopped trace: $traceName');
      }
    } catch (e) {
      debugPrint('Failed to stop trace $traceName: $e');
    }
  }

  /// Add metric to a trace
  static Future<void> addTraceMetric(String traceName, String metricName, int value) async {
    try {
      final trace = _activeTraces[traceName];
      if (trace != null) {
        trace.putAttribute(metricName, value.toString());
        debugPrint('Added metric $metricName to trace $traceName: $value');
      }
    } catch (e) {
      debugPrint('Failed to add metric to trace: $e');
    }
  }

  /// Add attribute to a trace
  static Future<void> addTraceAttribute(String traceName, String attributeName, String value) async {
    try {
      final trace = _activeTraces[traceName];
      if (trace != null) {
        trace.putAttribute(attributeName, value);
        debugPrint('Added attribute $attributeName to trace $traceName: $value');
      }
    } catch (e) {
      debugPrint('Failed to add attribute to trace: $e');
    }
  }

  /// Start HTTP metric tracking
  static Future<void> startHttpMetric(String url, String method) async {
    try {
      final metric = _performance.newHttpMetric(url, HttpMethod.values.firstWhere(
        (m) => m.toString().split('.').last.toUpperCase() == method.toUpperCase(),
        orElse: () => HttpMethod.Get,
      ));
      
      await metric.start();
      _activeHttpMetrics[url] = metric;
      
      debugPrint('Started HTTP metric for $method $url');
    } catch (e) {
      debugPrint('Failed to start HTTP metric: $e');
    }
  }

  /// Stop HTTP metric tracking
  static Future<void> stopHttpMetric(String url, int responseCode, int responseSize) async {
    try {
      final metric = _activeHttpMetrics.remove(url);
      if (metric != null) {
        // Note: responseCode is set when creating the HttpMetric, not as a setter
        metric.responsePayloadSize = responseSize;
        await metric.stop();
        
        debugPrint('Stopped HTTP metric for $url: $responseCode');
      }
    } catch (e) {
      debugPrint('Failed to stop HTTP metric: $e');
    }
  }

  /// Measure function execution time
  static Future<T> measureFunction<T>(
    String functionName,
    Future<T> Function() function,
  ) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      await startTrace('function_$functionName');
      final result = await function();
      stopwatch.stop();
      
      await addTraceMetric('function_$functionName', 'execution_time_ms', stopwatch.elapsedMilliseconds);
      await stopTrace('function_$functionName');
      
      _recordMetric(PerformanceMetric(
        name: 'function_execution_time',
        value: stopwatch.elapsedMilliseconds.toDouble(),
        unit: 'ms',
        tags: {'function': functionName},
        timestamp: DateTime.now(),
      ));
      
      return result;
    } catch (e) {
      stopwatch.stop();
      await addTraceMetric('function_$functionName', 'error', 1);
      await stopTrace('function_$functionName');
      rethrow;
    }
  }

  /// Measure widget build time
  static Future<T> measureWidgetBuild<T>(
    String widgetName,
    Future<T> Function() buildFunction,
  ) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      await startTrace('widget_build_$widgetName');
      final result = await buildFunction();
      stopwatch.stop();
      
      await addTraceMetric('widget_build_$widgetName', 'build_time_ms', stopwatch.elapsedMilliseconds);
      await stopTrace('widget_build_$widgetName');
      
      _recordMetric(PerformanceMetric(
        name: 'widget_build_time',
        value: stopwatch.elapsedMilliseconds.toDouble(),
        unit: 'ms',
        tags: {'widget': widgetName},
        timestamp: DateTime.now(),
      ));
      
      return result;
    } catch (e) {
      stopwatch.stop();
      await addTraceMetric('widget_build_$widgetName', 'error', 1);
      await stopTrace('widget_build_$widgetName');
      rethrow;
    }
  }

  /// Measure network request performance
  static Future<T> measureNetworkRequest<T>(
    String url,
    String method,
    Future<T> Function() requestFunction,
  ) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      await startHttpMetric(url, method);
      final result = await requestFunction();
      stopwatch.stop();
      
      await stopHttpMetric(url, 200, 0); // Assuming success
      
      _recordMetric(PerformanceMetric(
        name: 'network_request_time',
        value: stopwatch.elapsedMilliseconds.toDouble(),
        unit: 'ms',
        tags: {'url': url, 'method': method},
        timestamp: DateTime.now(),
      ));
      
      return result;
    } catch (e) {
      stopwatch.stop();
      await stopHttpMetric(url, 500, 0); // Assuming error
      rethrow;
    }
  }

  /// Monitor memory usage
  static Future<void> monitorMemoryUsage() async {
    try {
      final memoryInfo = await _getMemoryInfo();
      
      _recordMetric(PerformanceMetric(
        name: 'memory_usage',
        value: memoryInfo['used']?.toDouble() ?? 0,
        unit: 'MB',
        tags: {'type': 'used'},
        timestamp: DateTime.now(),
      ));
      
      _recordMetric(PerformanceMetric(
        name: 'memory_usage',
        value: memoryInfo['total']?.toDouble() ?? 0,
        unit: 'MB',
        tags: {'type': 'total'},
        timestamp: DateTime.now(),
      ));
      
      // Alert if memory usage is high
      final usedMemory = memoryInfo['used'] ?? 0;
      final totalMemory = memoryInfo['total'] ?? 1;
      final memoryPercentage = (usedMemory / totalMemory) * 100;
      
      if (memoryPercentage > 80) {
        debugPrint('High memory usage detected: ${memoryPercentage.toStringAsFixed(1)}%');
        await _recordHighMemoryUsage(memoryPercentage);
      }
    } catch (e) {
      debugPrint('Failed to monitor memory usage: $e');
    }
  }

  /// Monitor battery usage
  static Future<void> monitorBatteryUsage() async {
    try {
      final batteryInfo = await _getBatteryInfo();
      
      _recordMetric(PerformanceMetric(
        name: 'battery_level',
        value: batteryInfo['level']?.toDouble() ?? 0,
        unit: '%',
        tags: {'status': batteryInfo['status'] ?? 'unknown'},
        timestamp: DateTime.now(),
      ));
      
      // Alert if battery is low
      final batteryLevel = batteryInfo['level'] ?? 100;
      if (batteryLevel < 20) {
        debugPrint('Low battery detected: $batteryLevel%');
        await _recordLowBattery(batteryLevel);
      }
    } catch (e) {
      debugPrint('Failed to monitor battery usage: $e');
    }
  }

  /// Get performance metrics
  static List<PerformanceMetric> getMetrics() {
    return List.from(_metrics);
  }

  /// Clear old metrics
  static void clearOldMetrics({Duration? olderThan}) {
    final cutoff = olderThan ?? const Duration(hours: 24);
    final cutoffTime = DateTime.now().subtract(cutoff);
    
    _metrics.removeWhere((metric) => metric.timestamp.isBefore(cutoffTime));
    debugPrint('Cleared metrics older than $cutoff');
  }

  /// Get performance summary
  static Map<String, dynamic> getPerformanceSummary() {
    final now = DateTime.now();
    final lastHour = now.subtract(const Duration(hours: 1));
    final lastDay = now.subtract(const Duration(days: 1));
    
    final lastHourMetrics = _metrics.where((m) => m.timestamp.isAfter(lastHour)).toList();
    final lastDayMetrics = _metrics.where((m) => m.timestamp.isAfter(lastDay)).toList();
    
    return {
      'device_info': {
        'model': _deviceModel,
        'os_version': _osVersion,
        'connectivity': _connectivityType,
      },
      'metrics_count': {
        'total': _metrics.length,
        'last_hour': lastHourMetrics.length,
        'last_day': lastDayMetrics.length,
      },
      'performance_issues': _getPerformanceIssues(),
      'recommendations': _getPerformanceRecommendations(),
    };
  }

  // Private helper methods
  static Future<void> _getDeviceInfo() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        _deviceModel = androidInfo.model;
        _osVersion = 'Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        _deviceModel = iosInfo.model;
        _osVersion = 'iOS ${iosInfo.systemVersion}';
      }
    } catch (e) {
      debugPrint('Failed to get device info: $e');
    }
  }

  static void _monitorConnectivity() {
    _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      _connectivityType = result.toString();
      debugPrint('Connectivity changed: $_connectivityType');
    });
  }

  static void _recordMetric(PerformanceMetric metric) {
    _metrics.add(metric);
    
    // Keep only last 1000 metrics to prevent memory issues
    if (_metrics.length > 1000) {
      _metrics.removeAt(0);
    }
  }

  static Future<Map<String, int>> _getMemoryInfo() async {
    try {
      // This is a simplified implementation
      // In a real app, you'd use platform-specific code to get actual memory usage
      return {
        'used': 150, // MB
        'total': 2048, // MB
      };
    } catch (e) {
      debugPrint('Failed to get memory info: $e');
      return {'used': 0, 'total': 0};
    }
  }

  static Future<Map<String, dynamic>> _getBatteryInfo() async {
    try {
      // This is a simplified implementation
      // In a real app, you'd use platform-specific code to get actual battery info
      return {
        'level': 85, // Percentage
        'status': 'charging',
      };
    } catch (e) {
      debugPrint('Failed to get battery info: $e');
      return {'level': 100, 'status': 'unknown'};
    }
  }

  static Future<void> _recordHighMemoryUsage(double percentage) async {
    await startTrace('high_memory_usage');
    await addTraceAttribute('high_memory_usage', 'percentage', percentage.toString());
    await addTraceAttribute('high_memory_usage', 'device_model', _deviceModel ?? 'unknown');
    await stopTrace('high_memory_usage');
  }

  static Future<void> _recordLowBattery(int level) async {
    await startTrace('low_battery');
    await addTraceAttribute('low_battery', 'level', level.toString());
    await addTraceAttribute('low_battery', 'device_model', _deviceModel ?? 'unknown');
    await stopTrace('low_battery');
  }

  static List<String> _getPerformanceIssues() {
    final issues = <String>[];
    
    // Check for slow function executions
    final slowFunctions = _metrics.where((m) => 
      m.name == 'function_execution_time' && m.value > 1000
    ).length;
    
    if (slowFunctions > 5) {
      issues.add('Multiple slow function executions detected');
    }
    
    // Check for slow widget builds
    final slowWidgets = _metrics.where((m) => 
      m.name == 'widget_build_time' && m.value > 100
    ).length;
    
    if (slowWidgets > 10) {
      issues.add('Multiple slow widget builds detected');
    }
    
    // Check for slow network requests
    final slowRequests = _metrics.where((m) => 
      m.name == 'network_request_time' && m.value > 5000
    ).length;
    
    if (slowRequests > 3) {
      issues.add('Multiple slow network requests detected');
    }
    
    return issues;
  }

  static List<String> _getPerformanceRecommendations() {
    final recommendations = <String>[];
    
    // Analyze metrics and provide recommendations
    final avgFunctionTime = _getAverageMetricValue('function_execution_time');
    if (avgFunctionTime > 500) {
      recommendations.add('Consider optimizing function execution time');
    }
    
    final avgWidgetTime = _getAverageMetricValue('widget_build_time');
    if (avgWidgetTime > 50) {
      recommendations.add('Consider optimizing widget build performance');
    }
    
    final avgNetworkTime = _getAverageMetricValue('network_request_time');
    if (avgNetworkTime > 2000) {
      recommendations.add('Consider optimizing network requests');
    }
    
    if (_connectivityType == 'ConnectivityResult.mobile') {
      recommendations.add('Consider reducing data usage on mobile networks');
    }
    
    return recommendations;
  }

  static double _getAverageMetricValue(String metricName) {
    final metrics = _metrics.where((m) => m.name == metricName).toList();
    if (metrics.isEmpty) return 0;
    
    final sum = metrics.fold<double>(0, (sum, metric) => sum + metric.value);
    return sum / metrics.length;
  }
}

/// Performance metric model
class PerformanceMetric {
  final String name;
  final double value;
  final String unit;
  final Map<String, String> tags;
  final DateTime timestamp;

  const PerformanceMetric({
    required this.name,
    required this.value,
    required this.unit,
    required this.tags,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'value': value,
      'unit': unit,
      'tags': tags,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PerformanceMetric.fromJson(Map<String, dynamic> json) {
    return PerformanceMetric(
      name: json['name'],
      value: json['value'].toDouble(),
      unit: json['unit'],
      tags: Map<String, String>.from(json['tags']),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

/// Performance Service Provider
final performanceServiceProvider = Provider<PerformanceService>((ref) => PerformanceService());

/// Performance Metrics Provider
final performanceMetricsProvider = StateProvider<List<PerformanceMetric>>((ref) => []);

/// Performance Summary Provider
final performanceSummaryProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return Future.value(PerformanceService.getPerformanceSummary());
});
