# renovate: datasource=github-releases depName=interaapps/pastefy
ARG VERSION=7.2.7

FROM alpine:3.25 AS source
ARG VERSION

RUN apk add --no-cache ca-certificates curl tar
WORKDIR /src
RUN curl -fsSL "https://github.com/interaapps/pastefy/archive/refs/tags/${VERSION}.tar.gz" \
    | tar -xz --strip-components=1

FROM node:26-alpine AS frontend
WORKDIR /
COPY --from=source /src/frontend/package*.json ./app/
RUN npm --prefix app install
COPY --from=source /src/frontend ./app
RUN npm run --prefix app build

FROM maven:3.10-eclipse-temurin-17 AS build
WORKDIR /home/app
COPY --from=source /src/backend/src ./src
COPY --from=source /src/backend/vendor-maven-repository ./vendor-maven-repository
COPY --from=source /src/backend/pom.xml ./pom.xml
COPY --from=frontend /backend/src/main/resources/static ./src/main/resources/static
RUN mvn -U -f pom.xml clean package -DskipTests

FROM eclipse-temurin:25-jre

RUN mkdir -p /app \
    && chown -R 1000:1000 /app

COPY --from=build --chown=1000:1000 /home/app/target/backend.jar /usr/local/lib/backend.jar

USER 1000:1000
WORKDIR /app
EXPOSE 1337

ENTRYPOINT ["java", "-jar", "/usr/local/lib/backend.jar", "start"]
