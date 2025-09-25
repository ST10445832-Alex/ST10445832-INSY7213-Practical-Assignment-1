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