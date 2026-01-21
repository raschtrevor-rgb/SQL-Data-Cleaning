SELECT * FROM clean_data.messy_data;
-- Correct column names
ALTER TABLE messy_data
RENAME COLUMN Contact_Email TO Last_Name;

ALTER TABLE messy_data
RENAME COLUMN Product_Category TO Contact_Email;

ALTER TABLE messy_data
RENAME COLUMN Order_Date TO Product_Category;

ALTER TABLE messy_data
RENAME COLUMN Price TO Order_Date;
-- Standardizing Names
SELECT TRIM(CONCAT(UPPER(SUBSTRING(Customer_Name,1,1)),LOWER(SUBSTRING(Customer_Name,2))))
FROM messy_data;
-- Altering table to show the names Standardized
UPDATE messy_data
SET Customer_Name = TRIM(CONCAT(UPPER(SUBSTRING(Customer_Name,1,1)),LOWER(SUBSTRING(Customer_Name,2))));
-- Standardizing Last Names
UPDATE messy_data
SET Last_Name = TRIM(CONCAT(UPPER(SUBSTRING(Last_Name,1,1)),LOWER(SUBSTRING(Last_Name,2))));
-- validating the emails
SELECT COUNT(*) AS Total_Rows,
SUM(CASE WHEN Contact_Email NOT LIKE '%@%' THEN 1 ELSE 0 END) AS Missing_At_Symbol,
SUM(CASE WHEN Contact_Email IS NULL THEN 1 ELSE 0 END) AS Null_Emails
FROM messy_data;
-- updating table
UPDATE messy_data
SET Contact_Email = 'Unkown'
WHERE Contact_Email NOT LIKE '%@%';
-- fixing order date column
SELECT Order_Date
FROM messy_data
WHERE Order_Date NOT LIKE '%/%';
-- Notice a pattern where all order dates with and symbol have dates in Region
SELECT Order_Date, Region
FROM messy_data
WHERE Order_Date LIKE '&';
-- updating table to reflect this pattern
UPDATE messy_data
SET Order_Date = Region
WHERE Order_Date LIKE '&';
-- back to seeing what is left to fix in order date column
SELECT *
FROM messy_data
WHERE Order_Date NOT LIKE '%/%';
-- find dates in product category to move
UPDATE messy_data
SET Order_Date = Product_Category
WHERE Order_Date LIKE '150';
-- Standardize Dates into the same format
UPDATE messy_data
SET Order_Date = STR_TO_DATE(Order_Date, '%m/%d/%Y')
WHERE Order_Date LIKE '%/%'; 
-- fix the date that has the day and year flipped
UPDATE messy_data
SET Order_Date = '2023-01-19'
WHERE Order_Date = '2023-19-01';
-- Finally changing the data type to date
ALTER TABLE messy_data
MODIFY COLUMN Order_Date DATE;
--
SELECT * FROM clean_data.messy_data;
-- standardizing product category column
SELECT TRIM(CONCAT(UPPER(SUBSTRING(Product_Category,1,1)),LOWER(SUBSTRING(Product_Category,2))))
FROM messy_data;

UPDATE messy_data
SET Product_Category = TRIM(CONCAT(UPPER(SUBSTRING(Product_Category,1,1)),LOWER(SUBSTRING(Product_Category,2))));
-- Finding the rows that do not have a valid product category
SELECT *
FROM messy_data
WHERE Product_Category NOT LIKE 'Electronics' OR 'Garden' OR 'Kitchen' OR 'Furniture';
-- Move values from other columns based upon identified pattern
UPDATE messy_data
SET Product_Category = Quantity
WHERE Quantity = 'Kitchen';
-- look at raw data before setting a value to unknown
SELECT *
FROM messy_data_staging;
-- Found missing data in raw data 
UPDATE messy_data
SET Product_Category = 'Furniture'
WHERE Order_ID = 1008;
-- Further formatting column names to optimize workflow
ALTER TABLE messy_data
RENAME COLUMN Region TO Price;

ALTER TABLE messy_data
RENAME COLUMN MyUnknownColumn TO Region;
-- standardizing quantity and price column so that the data types can be changed as well
SELECT * 
FROM messy_data_staging
WHERE Quantity REGEXP'[^0-9.]';
SELECT * 
FROM messy_data
WHERE Quantity REGEXP'[^0-9.]';
-- moving data from other columns based on identified pattern
UPDATE messy_data
SET Quantity = `MyUnknownColumn_[0]`
WHERE Quantity = 'Kitchen';

UPDATE messy_data
SET Quantity = Price
WHERE Quantity = 'E';

UPDATE messy_data
SET Quantity = Price
WHERE Quantity LIKE '%$%';

SELECT * FROM messy_data;

UPDATE messy_data
SET Quantity = Price
WHERE Quantity > 50;

UPDATE messy_data
SET Quantity = Region
WHERE Quantity LIKE '%/%';

UPDATE messy_data
SET Quantity = Region
WHERE Quantity > 100;

UPDATE messy_data 
SET Quantity = Price
WHERE Quantity LIKE '%.%';
-- Remove special characters

UPDATE messy_data
SET Quantity = REPLACE(Quantity, '-', '');
-- Change data type

ALTER TABLE messy_data
MODIFY COLUMN Quantity INT;
-- Next the price column with similar issues

SELECT * FROM messy_data_staging;
SELECT * FROM messy_data;

UPDATE messy_data 
SET Price = Region
WHERE Order_ID = 1002 OR 1011;

SELECT Quantity
FROM messy_data_staging 
WHERE Quantity > 10;
-- found a lot of the price data in the quantity column of the raw data
UPDATE messy_data AS md
JOIN messy_data_staging AS msds
ON md.Order_id = msds.Order_ID
SET md.Price = msds.Quantity;
-- find orders that have things other than numbers and decimals
SELECT *
FROM messy_data
WHERE Price REGEXP '[^0-9.]';
-- update the rows that have letters in their price column
UPDATE messy_data
SET Price = Region
WHERE Price REGEXP '[A-Z]';
-- already determined when cleaning quantity data that this row was most likely 25 quantity and 1000 for price rather than reverse order.
UPDATE messy_data
SET Price = `MyUnknownColumn_[0]`
WHERE Price = '25';

SELECT * FROM clean_data.messy_data;
SELECT *
FROM messy_data_staging 
WHERE Quantity REGEXP'[^0-9]';

UPDATE messy_data
SET Price = REPLACE(Price, '?', '');

UPDATE messy_data
SET Price = REPLACE(Price, '$', '');

UPDATE messy_data AS md
JOIN messy_data_staging AS msds
ON md.Order_id = msds.Order_ID
SET md.Price = msds.Region
WHERE md.Order_ID = 1006;

UPDATE messy_data AS md
JOIN messy_data_staging AS msds
ON md.Order_id = msds.Order_ID
SET md.Price = msds.Price
WHERE md.Order_ID = 1008;

SELECT * 
FROM messy_data;
-- Unable to reasonably assume data for the price of the order for one of the blank values in the table
-- In some cases we may want to do other things but for this case we will just make it null
UPDATE messy_data
SET Price = NULL
WHERE Price = '';
-- Change data type
ALTER TABLE messy_data
MODIFY COLUMN Price DECIMAL(10,2);
UPDATE messy_data
SET Price = 10.99
WHERE Order_ID = 1009;
-- filling in missing Region values
SELECT * 
FROM messy_data_staging;
SELECT * FROM messy_data;

UPDATE messy_data
SET Region = `MyUnknownColumn_[1]`
WHERE `MyUnknownColumn_[1]` = 'West';

UPDATE messy_data AS md
JOIN messy_data_staging AS msds
ON md.Order_id = msds.Order_ID
SET md.Region = msds.Region
WHERE md.Order_ID = 1008;

UPDATE messy_data
SET Region = NULL
WHERE Order_ID = 1010;

UPDATE messy_data
SET Region = `MyUnknownColumn_[0]`
WHERE `MyUnknownColumn_[0]` = 'North';
-- Continuing standardization
SELECT CASE WHEN Region = 'E' THEN 'East'
WHEN Region = 'northeast' THEN 'Northeast'
ELSE Region END AS Region
FROM messy_data;

UPDATE messy_data
SET Region = CASE WHEN Region = 'E' THEN 'East'
WHEN Region = 'northeast' THEN 'Northeast'
ELSE Region END;
-- Dropping Unneeded Columns
ALTER TABLE messy_data
DROP COLUMN `MyUnknownColumn_[0]`;

ALTER TABLE messy_data
DROP COLUMN `MyUnknownColumn_[1]`;

-- Checking for duplicates
SELECT *
	FROM (SELECT Customer_Name, Last_Name, ROW_NUMBER()OVER(PARTITION BY Customer_Name) AS count
		  FROM messy_data) s
	HAVING count > 1
;
DELETE FROM messy_data
WHERE Order_ID IN (
	SELECT Order_ID FROM (
		SELECT Order_ID, 
		ROW_NUMBER() OVER(
		PARTITION BY Customer_Name, Order_Date, Price, Quantity, Region 
		ORDER BY Order_ID ASC
		) AS row_num
		FROM messy_data
	) AS duplicates
	WHERE row_num > 1
);

SELECT * 
FROM messy_data_staging;
SELECT * FROM messy_data;