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