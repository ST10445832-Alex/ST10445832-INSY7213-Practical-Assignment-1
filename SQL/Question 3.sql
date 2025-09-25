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