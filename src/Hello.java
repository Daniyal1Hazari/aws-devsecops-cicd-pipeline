
import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpExchange;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;

public class Hello {

    private static final String HOMEPAGE = """
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <meta name="theme-color" content="#0b1220">
            <title>AWS DevSecOps | Application Dashboard</title>
            <style>
                * { box-sizing: border-box; }
                body {
                    margin: 0;
                    font-family: Inter, Arial, sans-serif;
                    color: #e5e7eb;
                    background: #0b1220;
                }
                .container {
                    width: min(1100px, 92%);
                    margin: auto;
                }
                header {
                    border-bottom: 1px solid #253047;
                    padding: 22px 0;
                }
                .brand {
                    display: flex;
                    align-items: center;
                    gap: 12px;
                    font-size: 19px;
                    font-weight: 700;
                }
                .logo {
                    background: #2563eb;
                    padding: 10px;
                    border-radius: 10px;
                }
                .hero { padding: 65px 0 40px; }
                .eyebrow {
                    color: #60a5fa;
                    font-size: 13px;
                    font-weight: 700;
                    letter-spacing: 2px;
                    text-transform: uppercase;
                }
                h1 {
                    font-size: clamp(32px, 6vw, 54px);
                    line-height: 1.1;
                    margin: 16px 0;
                }
                .description {
                    color: #9ca3af;
                    font-size: 17px;
                    line-height: 1.7;
                    max-width: 650px;
                }
                .status {
                    display: inline-flex;
                    align-items: center;
                    gap: 9px;
                    margin-top: 18px;
                    padding: 10px 15px;
                    background: #123328;
                    color: #86efac;
                    border: 1px solid #166534;
                    border-radius: 30px;
                    font-size: 14px;
                }
                .dot {
                    width: 9px;
                    height: 9px;
                    background: #22c55e;
                    border-radius: 50%;
                }
                .section-title {
                    font-size: 21px;
                    margin: 35px 0 18px;
                }
                .grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
                    gap: 18px;
                }
                .card {
                    background: #131e31;
                    border: 1px solid #27364d;
                    border-radius: 14px;
                    padding: 23px;
                }
                .card h3 {
                    margin: 0 0 10px;
                    font-size: 16px;
                }
                .card p {
                    color: #9ca3af;
                    line-height: 1.6;
                    font-size: 14px;
                    margin: 0;
                    overflow-wrap: anywhere;
                }
                .icon {
                    font-size: 25px;
                    margin-bottom: 17px;
                }
                .health-card {
                    margin-top: 24px;
                    display: flex;
                    align-items: center;
                    justify-content: space-between;
                    gap: 15px;
                    flex-wrap: wrap;
                }
                button {
                    border: 0;
                    border-radius: 9px;
                    padding: 12px 18px;
                    color: white;
                    background: #2563eb;
                    font-size: 14px;
                    font-weight: 600;
                    cursor: pointer;
                }
                button:hover { background: #1d4ed8; }
                #health-result {
                    color: #86efac;
                    font-size: 14px;
                }
                footer {
                    border-top: 1px solid #253047;
                    color: #64748b;
                    margin-top: 60px;
                    padding: 25px 0;
                    font-size: 13px;
                }
                @media (max-width: 600px) {
                    .hero { padding-top: 42px; }
                    .health-card { align-items: flex-start; }
                }
            </style>
        </head>
        <body>
            <header>
                <div class="container brand">
                    <span class="logo">⚙</span>
                    AWS DevSecOps Pipeline
                </div>
            </header>

            <main class="container">
                <section class="hero">
                    <div class="eyebrow">Application Dashboard</div>
                    <h1>Hello DevSecOps!</h1>
                    <p class="description">
                        Welcome to the AWS DevSecOps CI/CD application.
                        This application is built, tested, analyzed,
                        containerized and deployed through an automated
                        Jenkins pipeline.
                    </p>
                    <div class="status">
                        <span class="dot"></span>
                        Application is running
                    </div>
                </section>

                <h2 class="section-title">Delivery Pipeline</h2>

                <section class="grid">
                    <article class="card">
                        <div class="icon">📦</div>
                        <h3>Maven Build</h3>
                        <p>Java application compilation and package validation.</p>
                    </article>
                    <article class="card">
                        <div class="icon">🧪</div>
                        <h3>JUnit Tests</h3>
                        <p>Automated unit testing to validate application behavior.</p>
                    </article>
                    <article class="card">
                        <div class="icon">📊</div>
                        <h3>SonarQube</h3>
                        <p>Static code analysis and Quality Gate validation.</p>
                    </article>
                    <article class="card">
                        <div class="icon">🐳</div>
                        <h3>Docker</h3>
                        <p>Container image creation for consistent deployment.</p>
                    </article>
                    <article class="card">
                        <div class="icon">☁</div>
                        <h3>Amazon ECR</h3>
                        <p>Private container image storage in AWS.</p>
                    </article>
                    <article class="card">
                        <div class="icon">🚀</div>
                        <h3>Deployment</h3>
                        <p>Automated application deployment with health verification.</p>
                    </article>
                </section>

                <h2 class="section-title">Deployment Information</h2>

                <section class="grid">
                    <article class="card">
                        <div class="icon">🔢</div>
                        <h3>Build Number</h3>
                        <p>{{BUILD_NUMBER}}</p>
                    </article>
                    <article class="card">
                        <div class="icon">🔖</div>
                        <h3>Git Commit</h3>
                        <p>{{GIT_COMMIT}}</p>
                    </article>
                    <article class="card">
                        <div class="icon">📌</div>
                        <h3>Application Version</h3>
                        <p>{{APP_VERSION}}</p>
                    </article>
                    <article class="card">
                        <div class="icon">☁</div>
                        <h3>Environment</h3>
                        <p>{{DEPLOY_ENVIRONMENT}}</p>
                    </article>
                    <article class="card">
                        <div class="icon">🕒</div>
                        <h3>Deployment Time (UTC)</h3>
                        <p>{{DEPLOYMENT_TIME}}</p>
                    </article>
                </section>

                <section class="card health-card">
                    <div>
                        <h3>Application Health</h3>
                        <p>Check the live health endpoint of this application.</p>
                        <p id="health-result" aria-live="polite">Not checked yet</p>
                    </div>
                    <button onclick="checkHealth()">Check Health</button>
                </section>
            </main>

            <footer>
                <div class="container">
                    AWS DevSecOps CI/CD Pipeline · Java 21 · Docker
                </div>
            </footer>

            <script>
                async function checkHealth() {
                    const result = document.getElementById("health-result");
                    result.textContent = "Checking...";
                    try {
                        const response = await fetch("/health");
                        if (!response.ok) throw new Error("Health check failed");
                        const data = await response.json();
                        result.textContent = "Status: " + data.status;
                    } catch (error) {
                        result.textContent = "Health check unavailable";
                    }
                }
            </script>
        </body>
        </html>
        """;

    private static String getMetadata(String key, String fallback) {
        return System.getenv().getOrDefault(key, fallback);
    }

    private static String escapeHtml(String value) {
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }

    private static String renderHomepage() {
        return HOMEPAGE
            .replace("{{BUILD_NUMBER}}",
                escapeHtml(getMetadata("APP_BUILD_NUMBER", "Local")))
            .replace("{{GIT_COMMIT}}",
                escapeHtml(getMetadata("GIT_COMMIT", "Not available")))
            .replace("{{APP_VERSION}}",
                escapeHtml(getMetadata("APP_VERSION", "1.0.0")))
            .replace("{{DEPLOY_ENVIRONMENT}}",
                escapeHtml(getMetadata("DEPLOY_ENVIRONMENT", "Development")))
            .replace("{{DEPLOYMENT_TIME}}",
                escapeHtml(getMetadata("DEPLOYMENT_TIME", "Not available")));
    }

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
            exchange.getResponseHeaders().set(
                "Content-Type", "text/html; charset=UTF-8"
            );
            sendResponse(exchange, 200, renderHomepage());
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
