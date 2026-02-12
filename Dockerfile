# ---------- Build stage ----------
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY pom.xml .
# Pre-download dependencies to leverage caching
RUN mvn -q -DskipTests dependency:go-offline

COPY src ./src
RUN mvn -q -DskipTests package

# ---------- Runtime stage ----------
# Use Debian-based Temurin JRE 21 (stable with Azure SDKs)
FROM eclipse-temurin:21-jre

# Create app user & dir
RUN useradd -m -u 10001 appuser
WORKDIR /app

# Copy the fat jar from the build stage
# Adjust the jar name if needed; this finds the only jar in target/
COPY --chown=appuser:appuser --from=build /src/target/*.jar /app/app.jar

# Expose Spring Boot default port
EXPOSE 8080

# Optional: Java defaults/tuning
ENV JAVA_OPTS="-Xms256m -Xmx512m" \
    TZ=UTC \
    LANG=C.UTF-8 \
    LANGUAGE=C:en \
    LC_ALL=C.UTF-8

USER appuser

# Use the JSON form; no extra quotes
ENTRYPOINT ["sh","-c","java $JAVA_OPTS -jar /app/app.jar"]