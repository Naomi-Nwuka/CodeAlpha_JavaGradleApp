# CodeAlpha Java Gradle App

A small Java web app, built, tested and delivered automatically with **Gradle**, **GitHub Actions** and **Docker**. Made for the CodeAlpha DevOps Internship (Task 3).

## What this project does

- A Java web app with three endpoints: `/` (a page), `/hello?name=Naomi` (a greeting) and `/health` (returns `OK`)
- Gradle builds the app, runs the tests and manages the libraries
- A GitHub Actions pipeline builds and tests on every push, then publishes a Docker image
- The Docker image is small and runs as a non-root user, with a built-in health check

## Project structure

```
CodeAlpha_JavaGradleApp/
├── .github/workflows/ci.yml     # CI/CD pipeline
├── app/
│   ├── build.gradle             # Build recipe and dependencies
│   └── src/
│       ├── main/java/com/codealpha/App.java
│       └── test/java/com/codealpha/AppTest.java
├── gradle/libs.versions.toml    # Library versions in one place
├── settings.gradle
├── gradlew, gradlew.bat         # Gradle Wrapper
├── Dockerfile                   # Multi-stage build
└── .dockerignore
```

## Run it locally

Requirements: Java 21.

```
./gradlew build     # compile, test and package
./gradlew run       # start the app on http://localhost:8081
```

## Run it with Docker

```
docker build -t codealpha-gradle-app .
docker run -d -p 8082:8081 --name gradle-app codealpha-gradle-app
```

Then open http://localhost:8082 and http://localhost:8082/health.

Or pull the published image:

```
docker pull ghcr.io/naomi-nwuka/codealpha-gradle-app:latest
```

## Dependency management

Libraries are declared in `app/build.gradle`, with their versions kept in `gradle/libs.versions.toml`. Gradle downloads them from Maven Central, including their own dependencies, so every machine builds with the same versions.

- `guava` is used by the app (`implementation`)
- `junit-jupiter` is used for tests only (`testImplementation`) and is not shipped in the final app

## CI/CD pipeline

On every push to `main`, GitHub Actions:

1. Checks out the code and installs Java 21
2. Runs `./gradlew build` (compile + tests)
3. If that passes, builds the Docker image and publishes it to GitHub Container Registry

Pull requests only run the build and tests, and nothing is published.

## Docker best practices used

- Multi-stage build: the compiler and source code stay out of the final image
- Small runtime image (`eclipse-temurin:21-jre-alpine`)
- Runs as a non-root user
- `HEALTHCHECK` on `/health`
- `.dockerignore` keeps build output and Git files out of the image
- No secrets in the image; the pipeline uses a temporary token

## Author

Naomi Nwuka