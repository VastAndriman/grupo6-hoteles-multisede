FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B dependency:copy-dependencies -DoutputDirectory=/app/lib
COPY *.java .
RUN javac -encoding UTF-8 -cp 'lib/*' *.java

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/lib ./lib
COPY --from=build /app/*.class ./
ENTRYPOINT ["java","-cp","/app:/app/lib/*"]
