# Stage 1: build the app
FROM eclipse-temurin:21-jdk AS build
WORKDIR /src
COPY . .
RUN ./gradlew installDist --no-daemon

# Stage 2: run the app
FROM eclipse-temurin:21-jre-alpine
RUN adduser -D appuser
WORKDIR /opt/app
COPY --from=build /src/app/build/install/app /opt/app
USER appuser
ENV PORT=8081
EXPOSE 8081
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8081/health || exit 1
CMD ["/opt/app/bin/app"]
