
# Stage 1: Build the Spring Boot application
FROM eclipse-temurin:21-jdk AS build

WORKDIR /app

# Copy Maven wrapper and configuration
COPY mvnw pom.xml ./
COPY .mvn .mvn

# Download dependencies first for better caching
RUN sed -i 's/\r$//' mvnw && chmod +x mvnw && \
    ./mvnw -B dependency:go-offline

# Copy source code
COPY src ./src

# Build the executable JAR
RUN ./mvnw -B package -DskipTests && \
    cp target/*.jar app.jar


# Stage 2: Run the application
FROM eclipse-temurin:21-jre

WORKDIR /app

# Create a non-root user
RUN useradd --system --no-create-home switchly

USER switchly

# Copy JAR from the build stage
COPY --from=build /app/app.jar app.jar

# Application port
EXPOSE 8080

# Start Spring Boot application
ENTRYPOINT ["java", "-jar", "app.jar"]
