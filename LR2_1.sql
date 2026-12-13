CREATE SCHEMA IF NOT EXISTS ski_3nf;
SET search_path TO ski_3nf;

CREATE TABLE employee_position (
    position_id SMALLSERIAL PRIMARY KEY,
    name        VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE equipment_category (
    category_id SMALLSERIAL PRIMARY KEY,
    name        VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE equipment_condition (
    condition_id SMALLSERIAL PRIMARY KEY,
    name         VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE rental_status (
    status_id SMALLSERIAL PRIMARY KEY,
    name      VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE payment_method (
    method_id SMALLSERIAL PRIMARY KEY,
    name      VARCHAR(30) NOT NULL UNIQUE
);


CREATE TABLE employee (
    employee_id SERIAL PRIMARY KEY,
    position_id SMALLINT    NOT NULL REFERENCES employee_position(position_id),
    last_name   VARCHAR(50) NOT NULL,
    first_name  VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    phone       VARCHAR(20),
    hired_at    DATE        NOT NULL
);

CREATE TABLE client (
    client_id   SERIAL PRIMARY KEY,
    last_name   VARCHAR(50)  NOT NULL,
    first_name  VARCHAR(50)  NOT NULL,
    middle_name VARCHAR(50),
    phone       VARCHAR(20)  NOT NULL UNIQUE,   -- бизнес-ключ клиента
    email       VARCHAR(100),
    birth_date  DATE,
    document_no VARCHAR(30)  NOT NULL           -- документ, удостоверяющий личность
);

CREATE TABLE equipment_model (
    model_id    SERIAL PRIMARY KEY,
    category_id SMALLINT     NOT NULL REFERENCES equipment_category(category_id),
    brand       VARCHAR(50)  NOT NULL,
    model_name  VARCHAR(100) NOT NULL,
    UNIQUE (brand, model_name)
);

CREATE TABLE equipment_item (
    item_id       SERIAL PRIMARY KEY,
    model_id      INTEGER     NOT NULL REFERENCES equipment_model(model_id),
    condition_id  SMALLINT    NOT NULL REFERENCES equipment_condition(condition_id),
    inventory_no  VARCHAR(30) NOT NULL UNIQUE,  -- инвентарный номер
    size          VARCHAR(20),
    purchase_date DATE
);

CREATE TABLE tariff (
    tariff_id      SERIAL PRIMARY KEY,
    category_id    SMALLINT      NOT NULL REFERENCES equipment_category(category_id),
    duration_hours SMALLINT      NOT NULL CHECK (duration_hours > 0),
    price          NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    UNIQUE (category_id, duration_hours)
);


CREATE TABLE rental (
    rental_id   SERIAL PRIMARY KEY,
    client_id   INTEGER       NOT NULL REFERENCES client(client_id),
    employee_id INTEGER       NOT NULL REFERENCES employee(employee_id),
    status_id   SMALLINT      NOT NULL REFERENCES rental_status(status_id),
    rented_at   TIMESTAMP     NOT NULL DEFAULT now(),
    due_at      TIMESTAMP     NOT NULL,
    deposit     NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (deposit >= 0),
    CHECK (due_at > rented_at)
);

CREATE TABLE rental_item (
    rental_item_id SERIAL PRIMARY KEY,
    rental_id      INTEGER       NOT NULL REFERENCES rental(rental_id) ON DELETE CASCADE,
    item_id        INTEGER       NOT NULL REFERENCES equipment_item(item_id),
    tariff_id      INTEGER       NOT NULL REFERENCES tariff(tariff_id),
    price_applied  NUMERIC(10,2) NOT NULL CHECK (price_applied >= 0), -- цена на момент выдачи
    returned_at    TIMESTAMP,                                         -- NULL, пока не возвращено
    UNIQUE (rental_id, item_id)
);

CREATE TABLE payment (
    payment_id SERIAL PRIMARY KEY,
    rental_id  INTEGER       NOT NULL REFERENCES rental(rental_id),
    method_id  SMALLINT      NOT NULL REFERENCES payment_method(method_id),
    amount     NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    paid_at    TIMESTAMP     NOT NULL DEFAULT now()
);

CREATE INDEX idx_employee_position ON employee(position_id);
CREATE INDEX idx_model_category    ON equipment_model(category_id);
CREATE INDEX idx_item_model        ON equipment_item(model_id);
CREATE INDEX idx_rental_client     ON rental(client_id);
CREATE INDEX idx_rental_employee   ON rental(employee_id);
CREATE INDEX idx_rental_item_item  ON rental_item(item_id);
CREATE INDEX idx_payment_rental    ON payment(rental_id);

INSERT INTO employee_position(name) VALUES ('Администратор'), ('Инструктор'), ('Техник');
INSERT INTO equipment_category(name) VALUES ('Горные лыжи'), ('Сноуборд'), ('Ботинки'), ('Шлем'), ('Палки');
INSERT INTO equipment_condition(name) VALUES ('Новое'), ('Хорошее'), ('Требует ремонта'), ('Списано');
INSERT INTO rental_status(name) VALUES ('Открыт'), ('Закрыт'), ('Просрочен');
INSERT INTO payment_method(name) VALUES ('Наличные'), ('Банковская карта'), ('Перевод');
