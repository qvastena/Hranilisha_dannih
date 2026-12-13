CREATE SCHEMA IF NOT EXISTS ski_dv;
SET search_path TO ski_dv;

CREATE TABLE hub_client (            -- клиенты
    hk_client     CHAR(32)    PRIMARY KEY,
    client_phone  VARCHAR(20) NOT NULL UNIQUE,    -- бизнес-ключ
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL
);

CREATE TABLE hub_employee (          -- сотрудники
    hk_employee   CHAR(32)    PRIMARY KEY,
    employee_no   VARCHAR(20) NOT NULL UNIQUE,    -- табельный номер
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL
);

CREATE TABLE hub_item (              -- единицы инвентаря
    hk_item       CHAR(32)    PRIMARY KEY,
    inventory_no  VARCHAR(30) NOT NULL UNIQUE,    -- инвентарный номер
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL
);

CREATE TABLE hub_tariff (            -- тарифы
    hk_tariff     CHAR(32)    PRIMARY KEY,
    tariff_code   VARCHAR(80) NOT NULL UNIQUE,    -- категория + длительность
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL
);

CREATE TABLE hub_rental (            -- заказы проката
    hk_rental     CHAR(32)    PRIMARY KEY,
    rental_no     VARCHAR(30) NOT NULL UNIQUE,    -- номер заказа
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL
);

CREATE TABLE hub_payment (           -- платежи
    hk_payment    CHAR(32)    PRIMARY KEY,
    payment_no    VARCHAR(30) NOT NULL UNIQUE,    -- номер платежа
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL
);

CREATE TABLE lnk_rental_client (     -- заказ оформлен на клиента
    hk_link       CHAR(32)    PRIMARY KEY,
    hk_rental     CHAR(32)    NOT NULL REFERENCES hub_rental(hk_rental),
    hk_client     CHAR(32)    NOT NULL REFERENCES hub_client(hk_client),
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL,
    UNIQUE (hk_rental, hk_client)
);

CREATE TABLE lnk_rental_employee (   -- заказ оформил сотрудник
    hk_link       CHAR(32)    PRIMARY KEY,
    hk_rental     CHAR(32)    NOT NULL REFERENCES hub_rental(hk_rental),
    hk_employee   CHAR(32)    NOT NULL REFERENCES hub_employee(hk_employee),
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL,
    UNIQUE (hk_rental, hk_employee)
);

CREATE TABLE lnk_rental_item (       -- позиция заказа: заказ + инвентарь + тариф
    hk_link       CHAR(32)    PRIMARY KEY,
    hk_rental     CHAR(32)    NOT NULL REFERENCES hub_rental(hk_rental),
    hk_item       CHAR(32)    NOT NULL REFERENCES hub_item(hk_item),
    hk_tariff     CHAR(32)    NOT NULL REFERENCES hub_tariff(hk_tariff),
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL,
    UNIQUE (hk_rental, hk_item, hk_tariff)
);

CREATE TABLE lnk_payment_rental (    -- платеж относится к заказу
    hk_link       CHAR(32)    PRIMARY KEY,
    hk_payment    CHAR(32)    NOT NULL REFERENCES hub_payment(hk_payment),
    hk_rental     CHAR(32)    NOT NULL REFERENCES hub_rental(hk_rental),
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    record_source VARCHAR(50) NOT NULL,
    UNIQUE (hk_payment, hk_rental)
);

CREATE TABLE sat_client (
    hk_client     CHAR(32)    NOT NULL REFERENCES hub_client(hk_client),
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    first_name    VARCHAR(50),
    last_name     VARCHAR(50),
    email         VARCHAR(100),
    document_no   VARCHAR(30),
    hash_diff     CHAR(32)    NOT NULL,
    record_source VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_client, load_dts)
);

CREATE TABLE sat_employee (
    hk_employee   CHAR(32)    NOT NULL REFERENCES hub_employee(hk_employee),
    load_dts      TIMESTAMP   NOT NULL DEFAULT now(),
    first_name    VARCHAR(50),
    last_name     VARCHAR(50),
    position_name VARCHAR(50),
    phone         VARCHAR(20),
    hired_at      DATE,
    hash_diff     CHAR(32)    NOT NULL,
    record_source VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_employee, load_dts)
);

CREATE TABLE sat_item (
    hk_item        CHAR(32)    NOT NULL REFERENCES hub_item(hk_item),
    load_dts       TIMESTAMP   NOT NULL DEFAULT now(),
    brand          VARCHAR(50),
    model_name     VARCHAR(100),
    category_name  VARCHAR(50),
    size           VARCHAR(20),
    condition_name VARCHAR(30),     -- состояние меняется, история сохраняется
    purchase_date  DATE,
    hash_diff      CHAR(32)    NOT NULL,
    record_source  VARCHAR(50) NOT NULL,
    PRIMARY KEY (hk_item, load_dts)
);

CREATE TABLE sat_tariff (
    hk_tariff      CHAR(32)      NOT NULL REFERENCES hub_tariff(hk_tariff),
    load_dts       TIMESTAMP     NOT NULL DEFAULT now(),
    category_name  VARCHAR(50),
    duration_hours SMALLINT,
    price          NUMERIC(10,2),   -- история изменения цен
    hash_diff      CHAR(32)      NOT NULL,
    record_source  VARCHAR(50)   NOT NULL,
    PRIMARY KEY (hk_tariff, load_dts)
);

CREATE TABLE sat_rental (
    hk_rental     CHAR(32)      NOT NULL REFERENCES hub_rental(hk_rental),
    load_dts      TIMESTAMP     NOT NULL DEFAULT now(),
    rented_at     TIMESTAMP,
    due_at        TIMESTAMP,
    deposit       NUMERIC(10,2),
    status_name   VARCHAR(30),      -- история смены статусов заказа
    hash_diff     CHAR(32)      NOT NULL,
    record_source VARCHAR(50)   NOT NULL,
    PRIMARY KEY (hk_rental, load_dts)
);

CREATE TABLE sat_rental_item (
    hk_link       CHAR(32)      NOT NULL REFERENCES lnk_rental_item(hk_link),
    load_dts      TIMESTAMP     NOT NULL DEFAULT now(),
    price_applied NUMERIC(10,2),
    returned_at   TIMESTAMP,
    hash_diff     CHAR(32)      NOT NULL,
    record_source VARCHAR(50)   NOT NULL,
    PRIMARY KEY (hk_link, load_dts)
);

CREATE TABLE sat_payment (
    hk_payment    CHAR(32)      NOT NULL REFERENCES hub_payment(hk_payment),
    load_dts      TIMESTAMP     NOT NULL DEFAULT now(),
    amount        NUMERIC(10,2),
    method_name   VARCHAR(30),
    paid_at       TIMESTAMP,
    hash_diff     CHAR(32)      NOT NULL,
    record_source VARCHAR(50)   NOT NULL,
    PRIMARY KEY (hk_payment, load_dts)
);
