
import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpExchange;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;

public class Hello {

    public static void main(String[] args) throws IOException {
        startServer(8080);
    }

    static HttpServer startServer(int port) throws IOException {
        HttpServer server = createServer(port);
        server.start();
        System.out.println(
            "DevSecOps HTTP application started on port " + port
        );
        return server;
    }

    static HttpServer createServer(int port) throws IOException {
        HttpServer server = HttpServer.create(
            new InetSocketAddress("0.0.0.0", port), 0
        );

        server.createContext("/health", exchange -> {
            String response = "{\"status\":\"UP\"}";
            exchange.getResponseHeaders().set(
                "Content-Type", "application/json"
            );
            sendResponse(exchange, 200, response);
        });

        server.createContext("/", exchange -> {
            String response = "Hello DevSecOps!";
            exchange.getResponseHeaders().set(
                "Content-Type", "text/plain"
            );
            sendResponse(exchange, 200, response);
        });

        return server;
    }

    private static void sendResponse(
        HttpExchange exchange,
        int status,
        String response
    ) throws IOException {
        byte[] bytes = response.getBytes(StandardCharsets.UTF_8);
        exchange.sendResponseHeaders(status, bytes.length);
        exchange.getResponseBody().write(bytes);
        exchange.close();
    }
}
