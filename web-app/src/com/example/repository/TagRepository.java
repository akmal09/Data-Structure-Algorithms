package com.example.repository;

import com.example.model.Tag;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicInteger;

public class TagRepository {

    private static final List<Tag> tags = new ArrayList<>();
    private static final AtomicInteger counter = new AtomicInteger(1);

    static {
        tags.add(new Tag(counter.getAndIncrement(), "Work", "#FF5733"));
        tags.add(new Tag(counter.getAndIncrement(), "Personal", "#33FF57"));
        tags.add(new Tag(counter.getAndIncrement(), "Urgent", "#3357FF"));
    }

    public List<Tag> findAll() {
        return new ArrayList<>(tags);
    }

    public Optional<Tag> findById(int id) {
        return tags.stream().filter(t -> t.getId() == id).findFirst();
    }

    public Tag save(Tag tag) {
        tag.setId(counter.getAndIncrement());
        tags.add(tag);
        return tag;
    }

    public Optional<Tag> update(int id, Tag updated) {
        for (int i = 0; i < tags.size(); i++) {
            if (tags.get(i).getId() == id) {
                updated.setId(id);
                tags.set(i, updated);
                return Optional.of(updated);
            }
        }
        return Optional.empty();
    }

    public boolean delete(int id) {
        return tags.removeIf(t -> t.getId() == id);
    }
}
