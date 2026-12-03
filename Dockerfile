# Étape 1 : construction (on la nomme "build")
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY pom.xml .
RUN mvn -q -B dependency:go-offline
COPY src ./src
RUN mvn -q -B package -DskipTests

# Étape 2 : exécution, avec un JRE seulement
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN addgroup -S app && adduser -S app -G app
COPY --from=build /src/target/hello-server.jar app.jar
ARG APP_VERSION=1.0
LABEL org.opencontainers.image.version=$APP_VERSION
ENV GREETING="Bonjour"
EXPOSE 8080
USER app
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -qO- http://localhost:8080/ || exit 1
ENTRYPOINT ["java"]
CMD ["-jar", "app.jar"]
