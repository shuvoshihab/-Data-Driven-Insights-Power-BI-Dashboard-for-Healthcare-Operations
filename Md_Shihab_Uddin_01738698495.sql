Create Database Augmedix_Assessment
Go
use Augmedix_Assessment




--Configuration
-- Enable advanced options
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;

-- Enable Ad Hoc Distributed Queries
EXEC sp_configure 'Ad Hoc Distributed Queries', 1;
RECONFIGURE;

--Tables
CREATE TABLE SampleEHR (
    [Patient Name] NVARCHAR(255),
    [Provider Name] NVARCHAR(255),
    [Date of Service] NVARCHAR(255),
    [CPT Code] NVARCHAR(255)
);


CREATE TABLE SampleDB (
    [Patient Name] NVARCHAR(255),
    [Provider Name] NVARCHAR(255),
    [from_date_range] NVARCHAR(255),
    [cpt_codes] NVARCHAR(255)
);




--Bulk Import

BULK INSERT SampleEHR
FROM 'C:\Augmedix\SampleEHR.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',  
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    TABLOCK
);


BULK INSERT SampleDB
FROM 'C:\Augmedix\SampleDB.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',  
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    TABLOCK
);


SELECT TOP 10 * FROM SampleEHR;
SELECT TOP 10 * FROM SampleDB;




--Find Missing Encounters

SELECT 
    E.[Patient Name],
    E.[Provider Name],
    E.[Date of Service],
    E.[CPT Code]
FROM SampleEHR E
LEFT JOIN SampleDB D
    ON E.[Patient Name] = D.[Patient Name]
    AND E.[Provider Name] = D.[Provider Name]
    AND E.[Date of Service] = D.[from_date_range]
    AND E.[CPT Code] = D.[cpt_codes]
WHERE D.[Patient Name] IS NULL;





--Count of Missing vs Imported

SELECT
    (SELECT COUNT(*) FROM SampleEHR) AS Total_EHR,
    (SELECT COUNT(*) FROM SampleDB) AS Total_DB,
    (SELECT COUNT(*) FROM (
        SELECT E.[Patient Name]
        FROM SampleEHR E
        LEFT JOIN SampleDB D
            ON E.[Patient Name] = D.[Patient Name]
            AND E.[Provider Name] = D.[Provider Name]
            AND E.[Date of Service] = D.[from_date_range]
            AND E.[CPT Code] = D.[cpt_codes]
        WHERE D.[Patient Name] IS NULL
    ) AS Missing) AS Missing_Count;

--Alternative
SELECT 
COUNT(*) AS Total_EHR, 
  (SELECT COUNT(*) FROM SampleDB) AS Total_DB, 
  COUNT(*) - (SELECT COUNT(*) FROM SampleDB) AS Missing_Count
FROM SampleEHR;


--Rowcount

SELECT COUNT(*) AS Total_Rows_DB FROM SampleDB;
SELECT COUNT(*) AS Total_Rows_EHR FROM SampleEHR;


--Missing by Provider
SELECT 
    E.[Provider Name],
    COUNT(*) AS Missing_Count
FROM SampleEHR E
LEFT JOIN SampleDB D
    ON E.[Patient Name] = D.[Patient Name]
    AND E.[Provider Name] = D.[Provider Name]
    AND E.[Date of Service] = D.[from_date_range]
    AND E.[CPT Code] = D.[cpt_codes]
WHERE D.[Patient Name] IS NULL
GROUP BY E.[Provider Name]
ORDER BY Missing_Count DESC;


--Missing by Date
SELECT 
    E.[Date of Service],
    COUNT(*) AS Missing_Count
FROM SampleEHR E
LEFT JOIN SampleDB D
    ON E.[Patient Name] = D.[Patient Name]
    AND E.[Provider Name] = D.[Provider Name]
    AND E.[Date of Service] = D.[from_date_range]
    AND E.[CPT Code] = D.[cpt_codes]
WHERE D.[Patient Name] IS NULL
GROUP BY E.[Date of Service]
ORDER BY E.[Date of Service];

--Missing By CPT

SELECT 
    E.[CPT Code],
    COUNT(*) AS Missing_Count
FROM SampleEHR E
LEFT JOIN SampleDB D
    ON E.[Patient Name] = D.[Patient Name]
    AND E.[Provider Name] = D.[Provider Name]
    AND E.[Date of Service] = D.[from_date_range]
    AND E.[CPT Code] = D.[cpt_codes]
WHERE D.[Patient Name] IS NULL
GROUP BY E.[CPT Code]
ORDER BY Missing_Count DESC;



--Final Dashboard Summary Query

SELECT
    COUNT(*) AS Total_EHR_Encounters,
    (SELECT COUNT(*) FROM SampleDB) AS Imported_Encounters,
    COUNT(*) - (SELECT COUNT(*) FROM SampleDB) AS Missing_Encounters
FROM SampleEHR;
