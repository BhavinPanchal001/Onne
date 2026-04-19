import 'dart:async';
import 'dart:io';
import 'package:http/http.dart';
import 'package:logging/logging.dart';
import 'package:signalr_netcore/ihub_protocol.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:onneai_app/utils/global.dart' as global;

class SignalRService {
  final String serverUrl = "https://onnichatserverstage.azurewebsites.net/chatHub";
  HubConnection? hubConnection;

  late StreamSubscription<LogRecord> _logMessagesSub;
  Future<String> getAccessToken() async {
    // Implement your logic to get the access token here
    // For example, you might fetch it from secure storage or a user session
    return "${global.user!.accessToken}";
    // return "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyTmFtZSI6ImJoYXZpbjA3QGdtYWlsLmNvbSIsImFjY291bnRJZCI6IjQwNjEiLCJuYmYiOjE3MjA2Nzg4NjAsImV4cCI6MTc1MjIxNDg2MCwiaWF0IjoxNzIwNjc4ODYwfQ.tyy1-UjjmVuerSVfq8Rb4QZjd7U_uHpAEeq2c1i5VpM";
  }

  late Logger _logger;
  void _httpClientCreateCallback(Client httpClient) {
    HttpOverrides.global = HttpOverrideCertificateVerificationInDev();
  }

  void _handleLogMessage(LogRecord msg) {
    print(msg.message);
  }

  Future<void> startConnection() async {
    final defaultHeaders = MessageHeaders();
    Logger.root.level = Level.ALL;
    _logMessagesSub = Logger.root.onRecord.listen(_handleLogMessage);
    _logger = Logger("ChatPageViewModel");

    hubConnection = HubConnectionBuilder()
        .withUrl(serverUrl,
            options: HttpConnectionOptions(
              httpClient: WebSupportingHttpClient(_logger, httpClientCreateCallback: _httpClientCreateCallback),
              logger: _logger,
              // accessTokenFactory: () => Future.value(global.user!.accessToken),
              accessTokenFactory: () async => await getAccessToken(),

              headers: defaultHeaders,
              logMessageContent: true,
            ))
        .withAutomaticReconnect()
        .configureLogging(_logger)
        .build();

    hubConnection!.onclose(({Exception? error}) {
      print('Connection closed with error: $error');
    });
    hubConnection!.onreconnecting(({error}) {
      print('Reconnecting due to error: $error');
    });
    hubConnection!.onreconnected(({connectionId}) {
      print('Reconnected with connectionId: $connectionId');
    });

    hubConnection!.on("ReceiveMessage", _handleReceiveMessage);

    try {
      await hubConnection!.start();
      print('Connection started successfully');
    } catch (e) {
      print('Error starting connection: $e');
    }
  }

  void _handleReceiveMessage(List<Object?>? args) {
    if (args != null) {
      final String user = args[0] as String;
      final String message = args[1] as String;
      print("Message from $user: $message");
    }
  }

  Future<void> sendMessage(String user, String message) async {
    if (hubConnection != null) {
      try {
        await hubConnection!.invoke("SendMessageAsync", args: [user, message]);
        print('Message sent successfully');
      } catch (e) {
        print('Error sending message: $e');
      }
    }
  }

  Future<void> stopConnection() async {
    if (hubConnection != null) {
      await hubConnection!.stop();
      print('Connection stopped successfully');
    }
  }
}

class HttpOverrideCertificateVerificationInDev extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}
