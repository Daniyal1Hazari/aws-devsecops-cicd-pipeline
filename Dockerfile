
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY target/classes/ /app/

EXPOSE 8080

CMD ["java", "-cp", "/app", "Hello"]
