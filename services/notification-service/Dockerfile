# services/notification-service/Dockerfile
# Stage 1: Build
FROM maven:3.9-eclipse-temurin-21-alpine AS builder
WORKDIR /build

# Copy Maven wrapper and root POM first (layer caching)
COPY mvnw mvnw.cmd ./
COPY .mvn/ .mvn/
COPY pom.xml ./

# Copy all module POMs to satisfy Maven reactor module definitions
COPY common/pom.xml common/
COPY services/api-gateway/pom.xml services/api-gateway/
COPY services/auth-service/pom.xml services/auth-service/
COPY services/pricing-service/pom.xml services/pricing-service/
COPY services/parcel-service/pom.xml services/parcel-service/
COPY services/dispatch-service/pom.xml services/dispatch-service/
COPY services/merchant-service/pom.xml services/merchant-service/
COPY services/notification-service/pom.xml services/notification-service/
COPY services/ai-assistant/pom.xml services/ai-assistant/

# Copy common module and the specific service module
COPY common/ common/
COPY services/notification-service/ services/notification-service/

# Build only this module and its deps (common), skip tests
# Maven downloads are cached across builds and shared by every service image; "locked" makes
# parallel builds take turns, so a first build does not flood the network
RUN --mount=type=cache,target=/root/.m2,sharing=locked mvn -B -s .mvn/settings.xml -Dmaven.artifact.threads=10 -pl services/notification-service -am package -DskipTests -q

# Stage 2: Runtime
FROM eclipse-temurin:21-jre-alpine AS runtime
WORKDIR /app

# Non-root user (conventions.md §7)
RUN addgroup -S swiftdrop && adduser -S swiftdrop -G swiftdrop
USER swiftdrop

# Copy the fat JAR from build stage
COPY --from=builder /build/services/notification-service/target/*.jar app.jar

EXPOSE 8086

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
  CMD wget -qO- http://localhost:8086/actuator/health || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
