-- References
-- https://blogs.oracle.com/sql/post/how-to-create-users-grant-them-privileges-and-remove-them-in-oracle-database
-- https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/FOR-LOOP-statement.html
-- https://docs.oracle.com/javadb/10.8.1.2/ref/rrefsqlj31580.html
-- https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/CREATE-SEQUENCE.html
-- https://gemini.google.com/
-- https://grok.com/
-- https://www.ktexperts.com/difference-bw-common-user-and-local-user-in-oracle-12c/
-- https://www.tricentis.com/learn/how-to-limit-queries-in-oracle-sql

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

-- Question 3
-- Q.3.1
-- Create users as local users
ALTER SESSION SET CONTAINER = xepdb1;

-- Create user John
CREATE USER John IDENTIFIED BY "Johnch2024";
-- Grant John privileges
-- Allow John to connect to the database
GRANT CONNECT TO John;
-- Allow John to read from any table;
GRANT SELECT ON customers TO John;
GRANT SELECT ON drivers TO John;
GRANT SELECT ON staff TO John;
GRANT SELECT ON billing TO John;
GRANT SELECT ON delivery_items TO John;
GRANT SELECT ON driver_deliveries TO John;
GRANT SELECT ON vehicles TO John;
-- Create user Hannah
CREATE USER Hannah IDENTIFIED BY "Hannahch2024";
-- Grant Hannah privileges
-- Allow Hannah to connect to the database;
GRANT CONNECT TO Hannah;
-- Allow Hannah to insert records into any table
GRANT INSERT ON customers TO Hannah;
GRANT INSERT ON drivers TO Hannah;
GRANT INSERT ON staff TO Hannah;
GRANT INSERT ON billing TO Hannah;
GRANT INSERT ON delivery_items TO Hannah;
GRANT INSERT ON driver_deliveries TO Hannah;
GRANT INSERT ON vehicles TO Hannah;

-- Question 4
-- Q.4.1
-- enable server output
SET SERVEROUTPUT ON;

DECLARE
    -- create cursor to read driver and vehicle details
    CURSOR c_driver_vehicle_report IS
        SELECT first_name, surname, driver_code, vehicles.vin_number, mileage
        FROM driver_deliveries
        JOIN vehicles
        ON driver_deliveries.vin_number = vehicles.vin_number
        JOIN drivers
        ON driver_deliveries.driver_id = drivers.driver_id
        WHERE vehicles.mileage < 80000;
    -- declare variables
    v_driver_fname drivers.first_name%TYPE;
    v_driver_sname drivers.surname%TYPE;
    v_driver_code drivers.driver_code%TYPE;
    v_vin vehicles.vin_number%TYPE;
    v_mileage vehicles.mileage%TYPE;

BEGIN
    -- open the cursor
    OPEN c_driver_vehicle_report;

    DBMS_OUTPUT.PUT_LINE('--------------------------');
    -- iterate over cursor and output details
    LOOP
        FETCH c_driver_vehicle_report INTO v_driver_fname, v_driver_sname, v_driver_code, v_vin, v_mileage;
        EXIT WHEN c_driver_vehicle_report%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE('DRIVER:     ' || v_driver_fname || ', ' || v_driver_sname);
        DBMS_OUTPUT.PUT_LINE('CODE:       ' || v_driver_code);
        DBMS_OUTPUT.PUT_LINE('VIN NUMBER: ' || v_vin);
        DBMS_OUTPUT.PUT_LINE('MILEAGE:    ' || v_mileage);
        DBMS_OUTPUT.PUT_LINE('-------------------------');
    END LOOP;
    -- close cursor
    CLOSE c_driver_vehicle_report;
EXCEPTION
    WHEN OTHERS THEN
        CLOSE c_driver_vehicle_report;
END;
/
        
-- Question 5
-- Q.5.1
DECLARE
    -- declare cursor to fetch the staff with the most deliveries processed. HAVING part of the query handles
    -- the possibility of a tie for most deliveries processed.
    CURSOR c_most_deliveries_processed IS
        SELECT staff.staff_id, first_name, surname, COUNT(delivery_items.delivery_item_id) AS delivery_count
        FROM staff
        JOIN delivery_items
        ON delivery_items.staff_id = staff.staff_id
        JOIN driver_deliveries
        ON driver_deliveries.delivery_item_id = delivery_items.delivery_item_id
        GROUP BY staff.staff_id, staff.first_name, staff.surname 
        HAVING COUNT(delivery_items.delivery_item_id) = (
            SELECT COUNT(delivery_items.delivery_item_id) AS dc
            FROM staff
            JOIN delivery_items
            ON delivery_items.staff_id = staff.staff_id
            JOIN driver_deliveries
            ON driver_deliveries.delivery_item_id = delivery_items.delivery_item_id
            GROUP BY staff.staff_id, staff.first_name, staff.surname 
            ORDER BY dc DESC
            FETCH FIRST 1 ROWS ONLY
        );
    -- declare variables
    v_id staff.STAFF_ID%TYPE;
    v_fName staff.FIRST_NAME%TYPE;
    v_sName staff.SURNAME%TYPE;
    v_deliveries_processed NUMBER;
BEGIN
    -- open the cursor
    OPEN c_most_deliveries_processed;

    DBMS_OUTPUT.PUT_LINE('--------------------------');
    -- fetch the data and output it
    LOOP
        FETCH c_most_deliveries_processed INTO v_id, v_fName, v_sName, v_deliveries_processed;
        EXIT WHEN c_most_deliveries_processed%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('STAFF ID:         ' || v_id);
        DBMS_OUTPUT.PUT_LINE('FIRST NAME:       ' || v_fName);
        DBMS_OUTPUT.PUT_LINE('SURNAME:          ' || v_sName);
        DBMS_OUTPUT.PUT_LINE('ORDERS PROCESSED: ' || v_deliveries_processed);
        DBMS_OUTPUT.PUT_LINE('-------------------------');
    END LOOP;
    -- close the cursor
    CLOSE c_most_deliveries_processed;
EXCEPTION
    WHEN OTHERS THEN
        CLOSE c_most_deliveries_processed;
END;
/

-- Q.5.3.2
CREATE OR REPLACE VIEW most_deliveries_processed AS
    -- use the same query as for the cursor in q.5.1 as we want the same data
    SELECT staff.staff_id, first_name, surname, COUNT(delivery_items.delivery_item_id) AS delivery_count
    FROM staff
    JOIN delivery_items
    ON delivery_items.staff_id = staff.staff_id
    JOIN driver_deliveries
    ON driver_deliveries.delivery_item_id = delivery_items.delivery_item_id
    GROUP BY staff.staff_id, staff.first_name, staff.surname 
    HAVING COUNT(delivery_items.delivery_item_id) = (
        SELECT COUNT(delivery_items.delivery_item_id) AS dc
        FROM staff
        JOIN delivery_items
        ON delivery_items.staff_id = staff.staff_id
        JOIN driver_deliveries
        ON driver_deliveries.delivery_item_id = delivery_items.delivery_item_id
        GROUP BY staff.staff_id, staff.first_name, staff.surname 
        ORDER BY dc DESC
        FETCH FIRST 1 ROWS ONLY
    );

-- test the view
-- no variables needed as we aren't using a cursor
BEGIN
    DBMS_OUTPUT.PUT_LINE('--------------------------');
    -- read data from the view and iterate over the results, outputting data
    -- a loop is used in case there are staff with the same number of processed deliveries
    FOR row IN (SELECT * FROM most_deliveries_processed) LOOP
        DBMS_OUTPUT.PUT_LINE('STAFF ID:         ' || row.staff_id);
        DBMS_OUTPUT.PUT_LINE('FIRST NAME:       ' || row.first_name);
        DBMS_OUTPUT.PUT_LINE('SURNAME:          ' || row.surname);
        DBMS_OUTPUT.PUT_LINE('ORDERS PROCESSED: ' || row.delivery_count);
        DBMS_OUTPUT.PUT_LINE('-------------------------');
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Something went wrong.');
END;
/

-- Q.6.1
-- Implicit cursor attributes
DECLARE
    v_customer_id customers.CUSTOMER_ID%TYPE := 11116;
    v_customer_fName customers.FIRST_NAME%TYPE;
    v_customer_sName customers.SURNAME%TYPE;
BEGIN
    SELECT first_name, surname INTO v_customer_fName, v_customer_sName FROM customers
    WHERE customers.customer_id = v_customer_id;

    DELETE FROM billing
    WHERE billing.customer_id = v_customer_id;
    -- use SQL%FOUND to check if any bills were deleted so we can output relevant feedback.
    IF SQL%FOUND THEN
        -- use SQL%ROWCOUNT to get the number of deleted bills so we can give feedback on how many bills were deleted.
        IF SQL%ROWCOUNT = 1 THEN
            DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT || ' bill deleted for ' || v_customer_fName || ' ' || v_customer_sName || '.');
        ELSE
            DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT || ' bills deleted for ' || v_customer_fName || ' ' || v_customer_sName || '.');
        END IF;
    ELSE
        DBMS_OUTPUT.PUT_LINE('No bills for ' || v_customer_fName || ' ' || v_customer_sName || ' were deleted.');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Customer with ID: ' || v_customer_id || ' doesn''t exist');
END;
/

-- Explicit cursor attributes
DECLARE
    CURSOR c_cutaway_vans IS
    SELECT vin_number FROM vehicles
    WHERE vehicles.vehicle_type = 'Cutaway van chassis';

    v_vin vehicles.VIN_NUMBER%TYPE;
BEGIN
    -- open the cusor
    OPEN c_cutaway_vans;

    LOOP
        FETCH c_cutaway_vans INTO v_vin;
        -- use %NOTFOUND to exit the loop
        EXIT WHEN c_cutaway_vans%NOTFOUND;
        -- use ROWCOUNT to keep track of how many vehicles have been found to be painted.
        -- if the number of cutaway vans is more than 5 we can't afford to paint more than 5.
        IF c_cutaway_vans%ROWCOUNT <= 5 THEN
            UPDATE vehicles
            SET colour = 'ORANGE'
            WHERE vin_number = v_vin;
            DBMS_OUTPUT.PUT_LINE('Vehicle ' || v_vin || ' repainted ORANGE.');
        END IF;
    END LOOP;

    IF c_cutaway_vans%ROWCOUNT > 5 THEN
        DBMS_OUTPUT.PUT_LINE('Too many vehicles to paint them all at once. We can''t afford to paint all ' || c_cutaway_vans%ROWCOUNT || ' vehicles.');
    END IF;

    CLOSE c_cutaway_vans;
EXCEPTION
    WHEN OTHERS THEN
        -- use ISOPEN to close the cursor if an exception is thrown and it is still open 
        IF c_cutaway_vans%ISOPEN THEN
            CLOSE c_cutaway_vans;
        END IF;
END;
/
SELECT * FROM CUSTOMERS;

-- Q.6.2
-- create a sequence for generating customer IDs. Start with last customer ID + 1
CREATE SEQUENCE customer_id_sequence
    START WITH 11118
    INCREMENT BY 1;

-- test sequence
INSERT INTO customers VALUES (customer_id_sequence.NEXTVAL, 'Joe', 'Bell', '101 Symphony way', '0839488989', 'joe101@isat.co');
INSERT INTO customers VALUES (customer_id_sequence.NEXTVAL, 'James', 'Smith', '102 Symphony way', '0839488914', 'jim@isat.co');
INSERT INTO customers VALUES (customer_id_sequence.NEXTVAL, 'Jill', 'Gomez', '103 Symphony way', '0839444989', 'jill@isat.co');
-- check recently added customers
select * from CUSTOMERS
ORDER BY customer_id DESC
FETCH FIRST 4 ROWS ONLY;
