# services/ai-assistant/Dockerfile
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
COPY services/ai-assistant/ services/ai-assistant/

# Build only this module and its deps (common), skip tests
# Maven downloads are cached across builds and shared by every service image; "locked" makes
# parallel builds take turns, so a first build does not flood the network
RUN --mount=type=cache,target=/root/.m2,sharing=locked mvn -B -s .mvn/settings.xml -Dmaven.artifact.threads=10 -pl services/ai-assistant -am package -DskipTests -q

# Stage 2: Runtime
# Not Alpine: the local embedding model (ONNX Runtime, DJL tokenizer) ships glibc native libraries
FROM eclipse-temurin:21-jre AS runtime
WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends wget && rm -rf /var/lib/apt/lists/*

# Non-root user (conventions.md §7); the embedding model (~90 MB) is downloaded into the cache on first start
RUN groupadd --system swiftdrop && useradd --system --gid swiftdrop swiftdrop \
    && mkdir -p /app/onnx-cache && chown swiftdrop:swiftdrop /app/onnx-cache
# The model and DJL's native libraries (tokenizer, and PyTorch, which Spring AI's embedding code uses for its
# arrays) are cached here. Compose mounts a volume on it, so they download on the first start only.
ENV AI_EMBEDDING_CACHE_DIR=/app/onnx-cache \
    DJL_CACHE_DIR=/app/onnx-cache/djl \
    ENGINE_CACHE_DIR=/app/onnx-cache/djl
USER swiftdrop

# Copy the fat JAR from build stage
COPY --from=builder /build/services/ai-assistant/target/*.jar app.jar

EXPOSE 8087

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
  CMD wget -qO- http://localhost:8087/actuator/health || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
