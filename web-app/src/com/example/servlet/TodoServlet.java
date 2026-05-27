package com.example.servlet;

import com.example.model.Todo;
import com.example.repository.TodoRepository;
import com.google.gson.Gson;

import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Optional;

public class TodoServlet extends HttpServlet {

    private final TodoRepository repository = new TodoRepository();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        setJsonResponse(resp);
        PrintWriter out = resp.getWriter();
        String pathInfo = req.getPathInfo();

        if (pathInfo == null || pathInfo.equals("/")) {
            List<Todo> todos = repository.findAll();
            out.print(gson.toJson(todos));
        } else {
            int id = parseId(pathInfo);
            Optional<Todo> todo = repository.findById(id);
            if (todo.isPresent()) {
                out.print(gson.toJson(todo.get()));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                out.print("{\"error\":\"Todo not found\"}");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        setJsonResponse(resp);
        Todo todo = gson.fromJson(readBody(req), Todo.class);
        Todo created = repository.save(todo);
        resp.setStatus(HttpServletResponse.SC_CREATED);
        resp.getWriter().print(gson.toJson(created));
    }

    @Override
    protected void doPut(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        setJsonResponse(resp);
        PrintWriter out = resp.getWriter();
        int id = parseId(req.getPathInfo());
        Todo updated = gson.fromJson(readBody(req), Todo.class);
        Optional<Todo> result = repository.update(id, updated);
        if (result.isPresent()) {
            out.print(gson.toJson(result.get()));
        } else {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            out.print("{\"error\":\"Todo not found\"}");
        }
    }

    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        setJsonResponse(resp);
        int id = parseId(req.getPathInfo());
        boolean deleted = repository.delete(id);
        if (deleted) {
            resp.getWriter().print("{\"message\":\"Todo deleted\"}");
        } else {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            resp.getWriter().print("{\"error\":\"Todo not found\"}");
        }
    }

    private void setJsonResponse(HttpServletResponse resp) {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
    }

    private String readBody(HttpServletRequest req) throws IOException {
        StringBuilder body = new StringBuilder();
        try (BufferedReader reader = req.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                body.append(line);
            }
        }
        return body.toString();
    }

    private int parseId(String pathInfo) {
        return Integer.parseInt(pathInfo.substring(1));
    }
}
