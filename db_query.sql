-- Sklep internetowy: schemat bazy lab_01 (MySQL 8.0)
-- Wklej i uruchom w całości. Najpierw wybierz bazę, np.: USE lab_01;
--
-- Konwencja nazw kluczy obcych: fk_<tabela>_<kolumna>


-- =====================================================================
-- Usunięcie starych tabel (od zależnych do nadrzędnych)
-- UWAGA: kasuje także dane w tych tabelach.
-- =====================================================================

DROP TABLE IF EXISTS wishlists;
DROP TABLE IF EXISTS shipments;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS cart_items;
DROP TABLE IF EXISTS carts;
DROP TABLE IF EXISTS product_variants;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS users;


-- =====================================================================
-- Tabele nadrzędne
-- =====================================================================

CREATE TABLE users (
    id            INT          NOT NULL AUTO_INCREMENT,
    email         VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);

CREATE TABLE products (
    id          INT        NOT NULL AUTO_INCREMENT,
    is_active   TINYINT(1) DEFAULT 1,
    description TEXT       NOT NULL,
    created_at  TIMESTAMP  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP  NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);


-- =====================================================================
-- Produkty i koszyk
-- =====================================================================

CREATE TABLE product_variants (
    id                INT       NOT NULL AUTO_INCREMENT,
    product_id        INT       NOT NULL,
    quantity_in_stock INT       NOT NULL,
    price             INT       NOT NULL,
    created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_product_variants_product_id
        FOREIGN KEY (product_id) REFERENCES products (id)
);

CREATE TABLE carts (
    id         INT       NOT NULL AUTO_INCREMENT,
    user_id    INT       NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_carts_user_id
        FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE cart_items (
    id                 INT NOT NULL AUTO_INCREMENT,
    cart_id            INT NOT NULL,
    product_variant_id INT NOT NULL,
    quantity           INT NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_cart_items_cart_id
        FOREIGN KEY (cart_id) REFERENCES carts (id),
    CONSTRAINT fk_cart_items_product_variant_id
        FOREIGN KEY (product_variant_id) REFERENCES product_variants (id)
);


-- =====================================================================
-- Zamówienia, płatności, wysyłka
-- =====================================================================

CREATE TABLE orders (
    id         INT       NOT NULL AUTO_INCREMENT,
    user_id    INT       DEFAULT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_orders_user_id
        FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE order_items (
    id                 INT NOT NULL AUTO_INCREMENT,
    order_id           INT NOT NULL,
    product_variant_id INT NOT NULL,
    quantity           INT NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_order_items_order_id
        FOREIGN KEY (order_id) REFERENCES orders (id),
    CONSTRAINT fk_order_items_product_variant_id
        FOREIGN KEY (product_variant_id) REFERENCES product_variants (id)
);

CREATE TABLE payments (
    id         INT       NOT NULL AUTO_INCREMENT,
    method     ENUM('BLIK', 'CREDIT_CARD', 'BANK_TRANSFER') NOT NULL,
    status     ENUM('COMPLETED', 'ERROR', 'CANCELED', 'PENDING', 'EXPIRED') NOT NULL DEFAULT 'PENDING',
    amount     INT       NOT NULL,
    user_id    INT       NOT NULL,
    order_id   INT       NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    paid_at    TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_payments_order_id
        FOREIGN KEY (order_id) REFERENCES orders (id),
    CONSTRAINT fk_payments_user_id
        FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE shipments (
    id              INT          NOT NULL AUTO_INCREMENT,
    order_id        INT          NOT NULL,
    carrier         ENUM('INPOST', 'DPD', 'DHL', 'UPS', 'PICKUP') NOT NULL,
    tracking_number VARCHAR(100) DEFAULT NULL,
    status          ENUM('PREPARING', 'IN_TRANSIT', 'DELIVERED', 'RETURNED') NOT NULL DEFAULT 'PREPARING',
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    shipped_at      TIMESTAMP    NULL DEFAULT NULL,
    delivered_at    TIMESTAMP    NULL DEFAULT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_shipments_order_id
        FOREIGN KEY (order_id) REFERENCES orders (id)
);


-- =====================================================================
-- Opinie i lista życzeń
-- =====================================================================

-- jedna opinia na parę (użytkownik, produkt), ocena 1-5
CREATE TABLE reviews (
    id         INT              NOT NULL AUTO_INCREMENT,
    user_id    INT              NOT NULL,
    product_id INT              NOT NULL,
    rating     TINYINT UNSIGNED NOT NULL,
    title      VARCHAR(255)     DEFAULT NULL,
    body       TEXT,
    created_at TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_reviews_user_id_product_id (user_id, product_id),
    CONSTRAINT fk_reviews_product_id
        FOREIGN KEY (product_id) REFERENCES products (id),
    CONSTRAINT fk_reviews_user_id
        FOREIGN KEY (user_id) REFERENCES users (id),
    CONSTRAINT chk_reviews_rating
        CHECK (rating BETWEEN 1 AND 5)
);

-- ten sam wariant produktu nie może trafić dwa razy na listę jednego użytkownika
CREATE TABLE wishlists (
    id                 INT       NOT NULL AUTO_INCREMENT,
    user_id            INT       NOT NULL,
    product_variant_id INT       NOT NULL,
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_wishlists_user_id_product_variant_id (user_id, product_variant_id),
    CONSTRAINT fk_wishlists_product_variant_id
        FOREIGN KEY (product_variant_id) REFERENCES product_variants (id),
    CONSTRAINT fk_wishlists_user_id
        FOREIGN KEY (user_id) REFERENCES users (id)
);
