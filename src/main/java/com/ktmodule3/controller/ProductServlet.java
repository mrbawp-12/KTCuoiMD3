package com.ktmodule3.controller;

import com.ktmodule3.model.Product;
import com.ktmodule3.repository.ProductRepository;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

@WebServlet(name = "productServlet", urlPatterns = "/products")
public class ProductServlet extends HttpServlet {
    private static final List<String> COLORS = List.of("Đỏ", "Xanh", "Đen", "Trắng", "Vàng");
    private static final BigDecimal MIN_PRICE = new BigDecimal("10000000");

    private ProductRepository repository;

    @Override
    public void init() {
        repository = new ProductRepository();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        showList(request, response, null, null);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            deleteProduct(request, response);
            return;
        }

        Product product = readProduct(request);
        Map<String, String> errors = validate(product);
        if (!errors.isEmpty()) {
            request.setAttribute("errors", errors);
            request.setAttribute("formProduct", product);
            request.setAttribute("formMode", action);
            request.setAttribute("openModal", true);
            showList(request, response, product, errors);
            return;
        }

        if ("update".equals(action)) {
            repository.update(product);
            redirectWithMessage(request, response, "updated");
        } else {
            repository.create(product);
            redirectWithMessage(request, response, "created");
        }
    }

    private void showList(HttpServletRequest request, HttpServletResponse response, Product formProduct,
                          Map<String, String> errors) throws ServletException, IOException {
        String name = request.getParameter("name");
        String price = request.getParameter("price");
        String all = request.getParameter("all");

        request.setAttribute("products", repository.search(name, price, all));
        request.setAttribute("categories", repository.findAllCategories());
        request.setAttribute("colors", COLORS);
        request.setAttribute("searchName", name == null ? "" : name);
        request.setAttribute("searchPrice", price == null ? "" : price);
        request.setAttribute("searchAll", all == null ? "" : all);
        request.setAttribute("message", request.getParameter("message"));

        if (formProduct == null && errors == null) {
            request.setAttribute("formProduct", new Product());
            request.setAttribute("formMode", "create");
        }

        request.getRequestDispatcher("/WEB-INF/views/products/list.jsp").forward(request, response);
    }

    private Product readProduct(HttpServletRequest request) {
        Product product = new Product();
        product.setId(parseInt(request.getParameter("id"), 0));
        product.setName(clean(request.getParameter("name")));
        product.setPrice(parsePrice(request.getParameter("price")));
        product.setQuantity(parseInt(request.getParameter("quantity"), 0));
        product.setColor(clean(request.getParameter("color")));
        product.setDescription(clean(request.getParameter("description")));
        product.setCategoryId(parseInt(request.getParameter("categoryId"), 0));
        return product;
    }

    private Map<String, String> validate(Product product) {
        Map<String, String> errors = new LinkedHashMap<>();

        if (product.getName().isBlank()) {
            errors.put("name", "Tên sản phẩm không được trống.");
        }
        if (product.getPrice() == null) {
            errors.put("price", "Giá không được trống.");
        } else if (product.getPrice().compareTo(MIN_PRICE) <= 0) {
            errors.put("price", "Giá phải lớn hơn 10.000.000 VNĐ.");
        }
        if (product.getQuantity() <= 0) {
            errors.put("quantity", "Số lượng phải là số nguyên dương.");
        }
        if (!Set.copyOf(COLORS).contains(product.getColor())) {
            errors.put("color", "Vui lòng chọn màu sắc hợp lệ.");
        }
        if (repository.findCategory(product.getCategoryId()).isEmpty()) {
            errors.put("categoryId", "Vui lòng chọn danh mục.");
        }

        return errors;
    }

    private void deleteProduct(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int id = parseInt(request.getParameter("id"), 0);
        repository.delete(id);
        redirectWithMessage(request, response, "deleted");
    }

    private void redirectWithMessage(HttpServletRequest request, HttpServletResponse response, String message)
            throws IOException {
        response.sendRedirect(request.getContextPath() + "/products?message=" + message);
    }

    private String clean(String value) {
        return value == null ? "" : value.trim();
    }

    private BigDecimal parsePrice(String value) {
        try {
            String cleaned = value == null ? "" : value.replace(",", "").trim();
            return cleaned.isEmpty() ? null : new BigDecimal(cleaned);
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    private int parseInt(String value, int defaultValue) {
        try {
            return value == null ? defaultValue : Integer.parseInt(value.trim());
        } catch (NumberFormatException exception) {
            return defaultValue;
        }
    }
}
