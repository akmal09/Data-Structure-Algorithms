package com.example.servlet;

import com.example.model.Tag;
import com.example.repository.TagRepository;
import com.google.gson.Gson;

import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Optional;

public class TagServlet extends HttpServlet {

    private final TagRepository repository = new TagRepository();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        setJsonResponse(resp);
        String pathInfo = req.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            getAllTags(resp);
        } else {
            getTagById(parseId(pathInfo), resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        setJsonResponse(resp);
        createTag(req, resp);
    }

    @Override
    protected void doPut(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        setJsonResponse(resp);
        updateTag(parseId(req.getPathInfo()), req, resp);
    }

    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        setJsonResponse(resp);
        deleteTag(parseId(req.getPathInfo()), resp);
    }

    private void getAllTags(HttpServletResponse resp) throws IOException {
        List<Tag> tags = repository.findAll();
        resp.getWriter().print(gson.toJson(tags));
    }

    private void getTagById(int id, HttpServletResponse resp) throws IOException {
        Optional<Tag> tag = repository.findById(id);
        if (tag.isPresent()) {
            resp.getWriter().print(gson.toJson(tag.get()));
        } else {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            resp.getWriter().print("{\"error\":\"Tag not found\"}");
        }
    }

    private void createTag(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Tag tag = gson.fromJson(readBody(req), Tag.class);
        Tag created = repository.save(tag);
        resp.setStatus(HttpServletResponse.SC_CREATED);
        resp.getWriter().print(gson.toJson(created));
    }

    private void updateTag(int id, HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Tag updated = gson.fromJson(readBody(req), Tag.class);
        Optional<Tag> result = repository.update(id, updated);
        if (result.isPresent()) {
            resp.getWriter().print(gson.toJson(result.get()));
        } else {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            resp.getWriter().print("{\"error\":\"Tag not found\"}");
        }
    }

    private void deleteTag(int id, HttpServletResponse resp) throws IOException {
        boolean deleted = repository.delete(id);
        if (deleted) {
            resp.getWriter().print("{\"message\":\"Tag deleted\"}");
        } else {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            resp.getWriter().print("{\"error\":\"Tag not found\"}");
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
