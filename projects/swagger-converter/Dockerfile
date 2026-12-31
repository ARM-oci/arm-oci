# renovate: datasource=github-releases depName=swagger-api/swagger-converter extractVersion=^v(?<version>.*)$
ARG VERSION=1.0.5

FROM maven:3.10-eclipse-temurin-11 AS build
ARG VERSION

WORKDIR /src
RUN curl -fsSL "https://github.com/swagger-api/swagger-converter/archive/refs/tags/v${VERSION}.tar.gz" \
    | tar -xz --strip-components=1 \
    && mvn clean package -DskipTests

FROM eclipse-temurin:25-jre-jammy
WORKDIR /swagger-converter

COPY --from=build /src/target/lib/jetty-runner.jar /swagger-converter/jetty-runner.jar
COPY --from=build /src/target/*.war /swagger-converter/server.war
COPY --from=build /src/src/main/swagger/swagger.yaml /swagger-converter/
COPY --from=build /src/inflector.yaml /swagger-converter/

EXPOSE 8080
USER 65532:65532

CMD ["java", "-jar", "-DswaggerUrl=swagger.yaml", "/swagger-converter/jetty-runner.jar", "/swagger-converter/server.war"]
