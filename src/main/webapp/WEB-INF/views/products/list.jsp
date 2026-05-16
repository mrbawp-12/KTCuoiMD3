<%@ page import="com.ktmodule3.model.Category" %>
<%@ page import="com.ktmodule3.model.Product" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%!
    private String esc(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String escJs(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("\\", "\\\\")
                .replace("'", "\\'")
                .replace("\"", "\\\"")
                .replace("\r", "")
                .replace("\n", "\\n");
    }

    private String priceValue(Product product) {
        return product == null || product.getPrice() == null ? "" : product.getPrice().toPlainString();
    }
%>
<%
    List<Product> products = (List<Product>) request.getAttribute("products");
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    List<String> colors = (List<String>) request.getAttribute("colors");
    Map<String, String> errors = (Map<String, String>) request.getAttribute("errors");
    Product formProduct = (Product) request.getAttribute("formProduct");
    String formMode = (String) request.getAttribute("formMode");
    boolean openModal = Boolean.TRUE.equals(request.getAttribute("openModal"));
    String message = (String) request.getAttribute("message");
    NumberFormat currency = NumberFormat.getCurrencyInstance(new Locale("vi", "VN"));

    if (formProduct == null) {
        formProduct = new Product();
    }
    if (formMode == null || formMode.isBlank()) {
        formMode = "create";
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý sản phẩm</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/product.css">
</head>
<body>
<main class="page">
    <div class="topbar">
        <h1>Quản lý thông tin sản phẩm</h1>
        <button type="button" class="btn btn-primary" onclick="openCreateModal()">Thêm mới</button>
    </div>

    <% if ("created".equals(message)) { %>
        <div class="message">Thêm mới sản phẩm thành công.</div>
    <% } else if ("updated".equals(message)) { %>
        <div class="message">Cập nhật sản phẩm thành công.</div>
    <% } else if ("deleted".equals(message)) { %>
        <div class="message">Xóa sản phẩm thành công.</div>
    <% } %>

    <section class="panel">
        <form class="search-form" method="get" action="<%= request.getContextPath() %>/products">
            <div>
                <label for="searchName">Tên sản phẩm</label>
                <input id="searchName" name="name" value="<%= esc((String) request.getAttribute("searchName")) %>"
                       placeholder="Nhập tên cần tìm">
            </div>
            <div>
                <label for="searchPrice">Giá</label>
                <input id="searchPrice" name="price" value="<%= esc((String) request.getAttribute("searchPrice")) %>"
                       placeholder="Ví dụ: 2199">
            </div>
            <div>
                <label for="searchAll">Tất cả thông tin</label>
                <input id="searchAll" name="all" value="<%= esc((String) request.getAttribute("searchAll")) %>"
                       placeholder="Tên, màu, mô tả, danh mục...">
            </div>
            <button class="btn btn-primary" type="submit">Tìm kiếm</button>
        </form>
    </section>

    <section class="panel">
        <table>
            <thead>
            <tr>
                <th>ID</th>
                <th>Tên sản phẩm</th>
                <th>Giá</th>
                <th>Số lượng</th>
                <th>Màu sắc</th>
                <th>Mô tả</th>
                <th>Danh mục</th>
                <th>Chức năng</th>
            </tr>
            </thead>
            <tbody>
            <% if (products == null || products.isEmpty()) { %>
                <tr>
                    <td class="empty" colspan="8">Không có sản phẩm phù hợp.</td>
                </tr>
            <% } else { %>
                <% for (Product product : products) { %>
                    <tr>
                        <td><%= product.getId() %></td>
                        <td><%= esc(product.getName()) %></td>
                        <td><%= currency.format(product.getPrice()) %></td>
                        <td><%= product.getQuantity() %></td>
                        <td><%= esc(product.getColor()) %></td>
                        <td><%= esc(product.getDescription()) %></td>
                        <td><%= product.getCategory() == null ? "" : esc(product.getCategory().getName()) %></td>
                        <td>
                            <div class="actions">
                                <button type="button"
                                        class="btn btn-warning"
                                        onclick="openEditModal(this)"
                                        data-id="<%= product.getId() %>"
                                        data-name="<%= esc(product.getName()) %>"
                                        data-price="<%= priceValue(product) %>"
                                        data-quantity="<%= product.getQuantity() %>"
                                        data-color="<%= esc(product.getColor()) %>"
                                        data-description="<%= esc(product.getDescription()) %>"
                                        data-category-id="<%= product.getCategoryId() %>">Sửa</button>
                                <form class="inline-form" method="post" action="<%= request.getContextPath() %>/products"
                                      onsubmit="return confirm('Bạn có muốn xóa sản phẩm <%= escJs(product.getName()) %> hay không?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="<%= product.getId() %>">
                                    <button class="btn btn-danger" type="submit">Xóa</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                <% } %>
            <% } %>
            </tbody>
        </table>
    </section>
</main>

<div id="productModal" class="modal-backdrop <%= openModal ? "show" : "" %>">
    <div class="modal">
        <form method="post" action="<%= request.getContextPath() %>/products">
            <div class="modal-header">
                <h2 id="modalTitle"><%= "update".equals(formMode) ? "Sửa sản phẩm" : "Thêm mới sản phẩm" %></h2>
                <button type="button" class="close-button" onclick="closeModal()">&times;</button>
            </div>
            <div class="modal-body">
                <% if (errors != null && !errors.isEmpty()) { %>
                    <div class="error-box">Vui lòng kiểm tra lại thông tin sản phẩm.</div>
                <% } %>

                <input id="formAction" type="hidden" name="action" value="<%= esc(formMode) %>">
                <input id="productId" type="hidden" name="id" value="<%= formProduct.getId() %>">

                <div class="form-grid">
                    <div class="full">
                        <label for="productName">Tên sản phẩm</label>
                        <input id="productName" name="name" value="<%= esc(formProduct.getName()) %>">
                        <% if (errors != null && errors.get("name") != null) { %>
                            <span class="field-error"><%= errors.get("name") %></span>
                        <% } %>
                    </div>

                    <div>
                        <label for="productPrice">Giá</label>
                        <input id="productPrice" name="price" type="number" min="0" step="1000"
                               value="<%= esc(priceValue(formProduct)) %>">
                        <% if (errors != null && errors.get("price") != null) { %>
                            <span class="field-error"><%= errors.get("price") %></span>
                        <% } %>
                    </div>

                    <div>
                        <label for="productQuantity">Số lượng</label>
                        <input id="productQuantity" name="quantity" type="number" min="1" step="1"
                               value="<%= formProduct.getQuantity() == 0 ? "" : formProduct.getQuantity() %>">
                        <% if (errors != null && errors.get("quantity") != null) { %>
                            <span class="field-error"><%= errors.get("quantity") %></span>
                        <% } %>
                    </div>

                    <div>
                        <label for="productColor">Màu sắc</label>
                        <select id="productColor" name="color">
                            <option value="">-- Chọn màu --</option>
                            <% for (String color : colors) { %>
                                <option value="<%= esc(color) %>" <%= color.equals(formProduct.getColor()) ? "selected" : "" %>>
                                    <%= esc(color) %>
                                </option>
                            <% } %>
                        </select>
                        <% if (errors != null && errors.get("color") != null) { %>
                            <span class="field-error"><%= errors.get("color") %></span>
                        <% } %>
                    </div>

                    <div>
                        <label for="productCategory">Danh mục</label>
                        <select id="productCategory" name="categoryId">
                            <option value="0">-- Chọn danh mục --</option>
                            <% for (Category category : categories) { %>
                                <option value="<%= category.getId() %>" <%= category.getId() == formProduct.getCategoryId() ? "selected" : "" %>>
                                    <%= esc(category.getName()) %>
                                </option>
                            <% } %>
                        </select>
                        <% if (errors != null && errors.get("categoryId") != null) { %>
                            <span class="field-error"><%= errors.get("categoryId") %></span>
                        <% } %>
                    </div>

                    <div class="full">
                        <label for="productDescription">Mô tả</label>
                        <textarea id="productDescription" name="description"><%= esc(formProduct.getDescription()) %></textarea>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" onclick="closeModal()">Đóng</button>
                <button id="submitButton" type="submit" class="btn btn-primary">
                    <%= "update".equals(formMode) ? "Update" : "Create" %>
                </button>
            </div>
        </form>
    </div>
</div>

<script>
    const modal = document.getElementById('productModal');
    const modalTitle = document.getElementById('modalTitle');
    const formAction = document.getElementById('formAction');
    const submitButton = document.getElementById('submitButton');
    const productId = document.getElementById('productId');
    const productName = document.getElementById('productName');
    const productPrice = document.getElementById('productPrice');
    const productQuantity = document.getElementById('productQuantity');
    const productColor = document.getElementById('productColor');
    const productCategory = document.getElementById('productCategory');
    const productDescription = document.getElementById('productDescription');

    function openCreateModal() {
        modalTitle.textContent = 'Thêm mới sản phẩm';
        formAction.value = 'create';
        submitButton.textContent = 'Thêm';
        productId.value = '0';
        productName.value = '';
        productPrice.value = '';
        productQuantity.value = '';
        productColor.value = '';
        productCategory.value = '0';
        productDescription.value = '';
        modal.classList.add('show');
        productName.focus();
    }

    function openEditModal(button) {
        modalTitle.textContent = 'Sửa sản phẩm';
        formAction.value = 'update';
        submitButton.textContent = 'Update';
        productId.value = button.dataset.id;
        productName.value = button.dataset.name;
        productPrice.value = button.dataset.price;
        productQuantity.value = button.dataset.quantity;
        productColor.value = button.dataset.color;
        productCategory.value = button.dataset.categoryId;
        productDescription.value = button.dataset.description;
        modal.classList.add('show');
        productName.focus();
    }

    function closeModal() {
        modal.classList.remove('show');
    }

    modal.addEventListener('click', function (event) {
        if (event.target === modal) {
            closeModal();
        }
    });
</script>
</body>
</html>
