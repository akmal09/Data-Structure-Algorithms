# Todo List REST API — Project Guideline

## 1. Tech Stack

| Component | Technology |
|---|---|
| Language | Java 17 |
| Build Tool | Maven |
| Web Layer | Java Servlet (javax.servlet 4.0) |
| JSON | Gson |
| Server | Apache Tomcat 9 |
| Storage | In-memory (Java List) |

No Spring, no framework — pure servlet only.

---

## 2. Project Structure

```
web-app/
  ├── pom.xml
  └── src/
        └── main/
              ├── java/
              │     └── com/example/
              │           ├── model/
              │           │     └── Todo.java
              │           ├── repository/
              │           │     └── TodoRepository.java
              │           └── servlet/
              │                 └── TodoServlet.java
              └── webapp/
                    └── WEB-INF/
                          └── web.xml
```

---

## 3. API Design

| Method | URL | Description |
|---|---|---|
| GET | `/api/todos` | Return all todos |
| GET | `/api/todos/{id}` | Return one todo by id |
| POST | `/api/todos` | Create new todo |
| PUT | `/api/todos/{id}` | Update existing todo |
| DELETE | `/api/todos/{id}` | Delete todo by id |

### JSON Format

```json
{
  "id": 1,
  "title": "Learn Tomcat",
  "completed": false
}
```

---

## 4. Layer Responsibilities

```
HTTP Request
    │
    ▼
TodoServlet.java        ← receives request, reads/writes JSON, sends response
    │
    ▼
TodoRepository.java     ← manages the in-memory List<Todo>
    │
    ▼
Todo.java               ← plain Java object (id, title, completed)
```

---

## 5. Coding Order

```
Step 1 → pom.xml              (Maven + WAR config)
Step 2 → web.xml              (tell Tomcat which URL maps to which Servlet)
Step 3 → Todo.java            (model)
Step 4 → TodoRepository.java  (storage logic)
Step 5 → TodoServlet.java     (HTTP handling)
```

---

## 6. Build & Deploy Flow

```
Step 1 → mvn clean package
         → generates: web-app/target/web-app.war

Step 2 → copy web-app.war into Tomcat/webapps/

Step 3 → start Tomcat
         → Tomcat auto-unpacks the WAR

Step 4 → test via browser or Postman
         → http://localhost:8080/web-app/api/todos
```

---

## 7. Testing Plan

| Method | URL | Request Body |
|---|---|---|
| GET | `/api/todos` | none |
| GET | `/api/todos/1` | none |
| POST | `/api/todos` | `{"title":"Buy milk","completed":false}` |
| PUT | `/api/todos/1` | `{"title":"Buy milk","completed":true}` |
| DELETE | `/api/todos/1` | none |