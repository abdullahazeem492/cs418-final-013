# Stage 1: Build the JAR with Maven & JDK 17
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

# Stage 2: Run the JAR on a lightweight Java 17 runtime
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/target/shopcalc.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
