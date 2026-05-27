# Todo List REST API — Pure Java Guideline (No Maven)

## 1. Tools Used

| Tool | Purpose | Comes From |
|---|---|---|
| `javac` | Compile `.java` → `.class` | JDK |
| `jar` | Package `.class` → `.war` | JDK |
| `servlet-api.jar` | Servlet interface for compilation | Tomcat `/lib` folder |
| `gson-2.10.1.jar` | JSON serialization | Download manually |

---

## 2. Project Structure (Source)

```
web-app/
  ├── src/
  │     └── com/example/
  │           ├── model/
  │           │     └── Todo.java
  │           ├── repository/
  │           │     └── TodoRepository.java
  │           └── servlet/
  │                 └── TodoServlet.java
  ├── web/
  │     └── WEB-INF/
  │           └── web.xml
  ├── lib/                        ← JARs needed for compilation only
  │     ├── servlet-api.jar       ← copy from Tomcat/lib/
  │     └── gson-2.10.1.jar      ← download manually
  └── out/                        ← generated, do not touch
        └── classes/              ← compiled .class files go here
```

---

## 3. WAR File Structure (What Tomcat Expects)

A WAR is just a ZIP file with this specific layout:

```
web-app.war
  └── WEB-INF/
        ├── web.xml               ← required: servlet mapping config
        ├── classes/              ← your compiled .class files
        │     └── com/example/
        │           ├── model/Todo.class
        │           ├── repository/TodoRepository.class
        │           └── servlet/TodoServlet.class
        └── lib/
              └── gson-2.10.1.jar ← bundled dependency (NOT servlet-api)
```

> **Important:** `servlet-api.jar` must NOT go into `WEB-INF/lib`.
> Tomcat already provides it at runtime. Bundling it causes conflicts.

---

## 4. Coding Order

```
Step 1 → web/WEB-INF/web.xml         (servlet URL mapping)
Step 2 → src/com/example/model/Todo.java
Step 3 → src/com/example/repository/TodoRepository.java
Step 4 → src/com/example/servlet/TodoServlet.java
```

---

## 5. Build Steps (Windows)

### Step 1 — Prepare lib folder

Copy `servlet-api.jar` from your Tomcat installation:
```
copy C:\tomcat\lib\servlet-api.jar web-app\lib\
```

Download `gson-2.10.1.jar` and place it in `web-app\lib\`.

---

### Step 2 — Compile Java source files

```cmd
javac -cp "lib\servlet-api.jar;lib\gson-2.10.1.jar" ^
      -d out\classes ^
      src\com\example\model\Todo.java ^
      src\com\example\repository\TodoRepository.java ^
      src\com\example\servlet\TodoServlet.java
```

Output: `out\classes\com\example\**\*.class`

---

### Step 3 — Assemble WAR build folder

```cmd
mkdir war-build\WEB-INF\classes
mkdir war-build\WEB-INF\lib

xcopy /E out\classes war-build\WEB-INF\classes\
copy web\WEB-INF\web.xml war-build\WEB-INF\web.xml
copy lib\gson-2.10.1.jar war-build\WEB-INF\lib\
```

---

### Step 4 — Package into WAR

```cmd
cd war-build
jar cf ..\web-app.war .
cd ..
```

Output: `web-app.war`

---

### Step 5 — Deploy to Tomcat

```cmd
copy web-app.war C:\tomcat\webapps\
```

Start Tomcat — it will auto-unpack the WAR:
```cmd
C:\tomcat\bin\startup.bat
```

---

## 6. Test the API

| Method | URL | Body |
|---|---|---|
| GET | `http://localhost:8080/web-app/api/todos` | none |
| GET | `http://localhost:8080/web-app/api/todos/1` | none |
| POST | `http://localhost:8080/web-app/api/todos` | `{"title":"Buy milk","completed":false}` |
| PUT | `http://localhost:8080/web-app/api/todos/1` | `{"title":"Buy milk","completed":true}` |
| DELETE | `http://localhost:8080/web-app/api/todos/1` | none |

---

## 7. Full Build Flow Summary

```
Write Java code
      │
      ▼
javac → compiles .java to .class
      │
      ▼
Assemble WAR folder structure manually
      │
      ▼
jar cf → packages folder into .war file
      │
      ▼
Copy .war to Tomcat/webapps/
      │
      ▼
Tomcat unpacks and runs it on :8080
```

---

## 8. What Maven Automates vs What We Do Manually

| Task | Pure Java | Maven |
|---|---|---|
| Download dependencies | Manual | Automatic |
| Set classpath | Manual `-cp` flag | Automatic |
| Compile all files | List each file | `mvn compile` |
| Assemble WAR structure | Manual `xcopy` | `mvn package` |
| Package WAR | Manual `jar cf` | `mvn package` |