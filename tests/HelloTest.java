
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.net.ServerSocket;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class HelloTest {

    private HttpServer server;
    private HttpClient client;
    private int port;

    @BeforeEach
    void startTestServer() throws Exception {
        try (ServerSocket socket = new ServerSocket(0)) {
            port = socket.getLocalPort();
        }

        server = Hello.createServer(port);
        server.start();
        client = HttpClient.newHttpClient();
    }

    @AfterEach
    void stopTestServer() {
        if (server != null) {
            server.stop(0);
        }
    }

    @Test
    void homeEndpointReturnsProfessionalDashboard() throws Exception {
        HttpRequest request = HttpRequest.newBuilder()
            .uri(URI.create("http://localhost:" + port + "/"))
            .GET()
            .build();

        HttpResponse<String> response = client.send(
            request,
            HttpResponse.BodyHandlers.ofString()
        );

        assertEquals(200, response.statusCode());
        assertTrue(response.headers()
            .firstValue("Content-Type")
            .orElse("")
            .contains("text/html"));
        assertTrue(response.body().contains("Hello DevSecOps!"));
        assertTrue(response.body().contains("Application Dashboard"));
        assertTrue(response.body().contains("Maven Build"));
        assertTrue(response.body().contains("JUnit Tests"));
        assertTrue(response.body().contains("SonarQube"));
        assertTrue(response.body().contains("Amazon ECR"));
        assertTrue(response.body().contains("Check Health"));
    }

    @Test
    void healthEndpointReturnsUpStatus() throws Exception {
        HttpRequest request = HttpRequest.newBuilder()
            .uri(URI.create("http://localhost:" + port + "/health"))
            .GET()
            .build();

        HttpResponse<String> response = client.send(
            request,
            HttpResponse.BodyHandlers.ofString()
        );

        assertEquals(200, response.statusCode());
        assertEquals("{\"status\":\"UP\"}", response.body());
    }

    @Test
    void startServerStartsSuccessfully() throws Exception {
        HttpServer started = Hello.startServer(0);

        try {
            assertTrue(started.getAddress().getPort() > 0);
        } finally {
            started.stop(0);
        }
    }
}
