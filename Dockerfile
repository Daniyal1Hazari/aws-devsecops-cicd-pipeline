
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY target/classes/ /app/

EXPOSE 8080

USER 10001

CMD ["java", "-cp", "/app", "Hello"]
