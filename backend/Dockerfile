# =============================================================
# 🚀 AI Demo Hub - Backend Runtime (Spring Boot)
# Description: Runs pre-built JAR file (manual build)
# =============================================================
FROM eclipse-temurin:21-jre
WORKDIR /app

# Copiamos el JAR desde la carpeta local montada (no desde el host)
COPY app.jar /app/app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]