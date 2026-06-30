# Sistema de Gerenciamento de Eventos

Este projeto possui duas partes:
- Backend em Java/Spring Boot
- Frontend em Flutter

## Requisitos
- Java 17
- Maven
- Flutter SDK
- Um emulador ou dispositivo para rodar o app

## 1. Rodar o backend
Abra um terminal e execute:

```powershell
cd "c:\Users\farne\Downloads\Trabalho-evento-vitu-main\Trabalho-evento-vitu-main\Trabalho-evento-vitu-main\events-java"
& "C:\Users\farne\maven\apache-maven-3.9.9\bin\mvn.cmd" spring-boot:run
```

Aguarde até aparecer a mensagem:

```text
Tomcat started on port 8080
```

A API ficará disponível em:

```text
http://localhost:8080/api/eventos
```

## 2. Rodar o app Flutter
Abra outro terminal e execute:

```powershell
cd "c:\Users\farne\Downloads\Trabalho-evento-vitu-main\Trabalho-evento-vitu-main\Trabalho-evento-vitu-main\events_flutter"
flutter run
```

## 3. Usar o sistema
Depois que o app abrir, você poderá:
- criar eventos
- criar palestrantes
- criar participantes

## 4. Testar o projeto
Para rodar os testes do Flutter:

```powershell
cd "c:\Users\farne\Downloads\Trabalho-evento-vitu-main\Trabalho-evento-vitu-main\Trabalho-evento-vitu-main\events_flutter"
flutter test
```

Para verificar análise de código:

```powershell
flutter analyze
```

## Observação
Se o backend não subir porque a porta 8080 estiver ocupada, encerre o processo que estiver usando essa porta e rode novamente o comando do Maven.