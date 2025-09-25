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