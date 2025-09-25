-- Question 2
-- Create Tables (and schema as per the rubric)
CREATE SCHEMA AUTHORIZATION sys
    -- customer table
    CREATE TABLE customers(
        customer_id NUMBER PRIMARY KEY,
        first_name  VARCHAR2(50) NOT NULL,
        surname     VARCHAR2(50) NOT NULL,
        address     VARCHAR2(50) NOT NULL,
        phone_num   VARCHAR2(10) NOT NULL,
        email       VARCHAR2(50) NOT NULL
    )
    -- staff table
    CREATE TABLE staff(
        staff_id    NUMBER PRIMARY KEY,
        first_name  VARCHAR2(50) NOT NULL,
        surname     VARCHAR2(50) NOT NULL,
        position    VARCHAR2(20) NOT NULL,
        phone_num   VARCHAR2(10) NOT NULL,
        address     VARCHAR2(50) NOT NULL,
        email       VARCHAR2(50) NOT NULL
    )
    -- bill table
    CREATE TABLE billing(
        bill_id     NUMBER PRIMARY KEY,
        customer_id NUMBER NOT NULL,
        staff_id    NUMBER NOT NULL,
        bill_date   DATE NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
        FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
    )
    -- delivery item table
    CREATE TABLE delivery_items(
        delivery_item_id NUMBER PRIMARY KEY,
        description      VARCHAR2(255) NOT NULL,
        staff_id         NUMBER NOT NULL,
        FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
    )
    -- driver table
    CREATE TABLE drivers(
        driver_id   NUMBER PRIMARY KEY,
        first_name  VARCHAR2(50) NOT NULL,
        surname     VARCHAR2(50) NOT NULL,
        driver_code VARCHAR2(3)  NOT NULL,
        phone_num   VARCHAR2(10) NOT NULL,
        address     varchar2(50) NOT NULL
    )
    -- vehicle table
    CREATE TABLE vehicles(
        vin_number   VARCHAR2(17) PRIMARY KEY,
        vehicle_type VARCHAR2(50) NOT NULL,
        mileage      NUMBER NOT NULL,
        colour       VARCHAR2(20) NOT NULL,
        manufacturer VARCHAR2(20) NOT NULL
    )
    -- driver delivery table
    CREATE TABLE driver_deliveries(
        driver_delivery_id NUMBER PRIMARY KEY,
        vin_number         VARCHAR2(17) NOT NULL,
        driver_id          NUMBER NOT NULL,
        delivery_item_id   NUMBER NOT NULL,
        FOREIGN KEY (vin_number) REFERENCES vehicles(vin_number),
        FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
        FOREIGN KEY (delivery_item_id) REFERENCES delivery_items(delivery_item_id)
    );