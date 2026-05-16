package com.ktmodule3.repository;

import com.ktmodule3.model.Category;
import com.ktmodule3.model.Product;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicInteger;

public class ProductRepository {
    private final List<Category> categories = new ArrayList<>();
    private final List<Product> products = new ArrayList<>();
    private final AtomicInteger idGenerator = new AtomicInteger(4);

    public ProductRepository() {
        categories.add(new Category(1, "Điện thoại"));
        categories.add(new Category(2, "Laptop"));
        categories.add(new Category(3, "Phụ kiện"));

        products.add(new Product(1, "iPhone 15", new BigDecimal("21990000"), 12, "Đen",
                "Máy mới 100%, bảo hành 12 tháng", 1, categories.get(0)));
        products.add(new Product(2, "Samsung Galaxy S24", new BigDecimal("18990000"), 8, "Trắng",
                "Màn hình đẹp, pin tốt", 1, categories.get(0)));
        products.add(new Product(3, "MacBook Air M2", new BigDecimal("24990000"), 5, "Vàng",
                "Laptop mỏng nhẹ cho học tập và làm việc", 2, categories.get(1)));
    }

    public synchronized List<Category> findAllCategories() {
        return new ArrayList<>(categories);
    }

    public synchronized List<Product> findAll() {
        return products.stream()
                .sorted(Comparator.comparingInt(Product::getId))
                .map(this::copy)
                .toList();
    }

    public synchronized List<Product> search(String name, String price, String all) {
        String nameKeyword = normalize(name);
        String priceKeyword = digitsOnly(price);
        String allKeyword = normalize(all);

        return products.stream()
                .filter(product -> nameKeyword.isEmpty() || normalize(product.getName()).contains(nameKeyword))
                .filter(product -> priceKeyword.isEmpty() || digitsOnly(product.getPrice().toPlainString()).contains(priceKeyword))
                .filter(product -> allKeyword.isEmpty() || matchesAllKeyword(product, allKeyword))
                .sorted(Comparator.comparingInt(Product::getId))
                .map(this::copy)
                .toList();
    }

    public synchronized Optional<Product> findById(int id) {
        return products.stream()
                .filter(product -> product.getId() == id)
                .findFirst()
                .map(this::copy);
    }

    public synchronized void create(Product product) {
        Category category = findCategory(product.getCategoryId()).orElseThrow();
        product.setId(idGenerator.getAndIncrement());
        product.setCategory(category);
        products.add(copy(product));
    }

    public synchronized boolean update(Product product) {
        Category category = findCategory(product.getCategoryId()).orElseThrow();
        for (int i = 0; i < products.size(); i++) {
            if (products.get(i).getId() == product.getId()) {
                product.setCategory(category);
                products.set(i, copy(product));
                return true;
            }
        }
        return false;
    }

    public synchronized boolean delete(int id) {
        return products.removeIf(product -> product.getId() == id);
    }

    public synchronized Optional<Category> findCategory(int id) {
        return categories.stream()
                .filter(category -> category.getId() == id)
                .findFirst();
    }

    private boolean matchesAllKeyword(Product product, String keyword) {
        String joined = String.join(" ",
                product.getName(),
                product.getPrice().toPlainString(),
                String.valueOf(product.getQuantity()),
                product.getColor(),
                product.getDescription() == null ? "" : product.getDescription(),
                product.getCategory() == null ? "" : product.getCategory().getName());
        String digitKeyword = digitsOnly(keyword);
        return normalize(joined).contains(keyword)
                || (!digitKeyword.isEmpty() && digitsOnly(joined).contains(digitKeyword));
    }

    private String normalize(String value) {
        return value == null ? "" : value.trim().toLowerCase(Locale.ROOT);
    }

    private String digitsOnly(String value) {
        return value == null ? "" : value.replaceAll("\\D", "");
    }

    private Product copy(Product product) {
        return new Product(product.getId(), product.getName(), product.getPrice(), product.getQuantity(),
                product.getColor(), product.getDescription(), product.getCategoryId(), product.getCategory());
    }
}
