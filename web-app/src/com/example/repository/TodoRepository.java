package com.example.repository;

import com.example.model.Todo;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicInteger;

public class TodoRepository {

    private static final List<Todo> todos = new ArrayList<>();
    private static final AtomicInteger counter = new AtomicInteger(1);

    static {
        todos.add(new Todo(counter.getAndIncrement(), "Learn Java Servlet", false));
        todos.add(new Todo(counter.getAndIncrement(), "Deploy to Tomcat", false));
    }

    public List<Todo> findAll() {
        return new ArrayList<>(todos);
    }

    public Optional<Todo> findById(int id) {
        return todos.stream().filter(t -> t.getId() == id).findFirst();
    }

    public Todo save(Todo todo) {
        todo.setId(counter.getAndIncrement());
        todos.add(todo);
        return todo;
    }

    public Optional<Todo> update(int id, Todo updated) {
        for (int i = 0; i < todos.size(); i++) {
            if (todos.get(i).getId() == id) {
                updated.setId(id);
                todos.set(i, updated);
                return Optional.of(updated);
            }
        }
        return Optional.empty();
    }

    public boolean delete(int id) {
        return todos.removeIf(t -> t.getId() == id);
    }
}
