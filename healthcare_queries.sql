
SELECT COUNT (*)
FROM Admissions;



PRAGMA table_info(admissions);


ALTER TABLE Admissions RENAME COLUMN "Date _of_Admission" TO Date_of_Admission;

ALTER TABLE Admissions RENAME COLUMN "Insurance _Provider" TO Insurance_Provider;

ALTER TABLE Admissions RENAME COLUMN "Billing _Amount" TO Billing_Amount;

ALTER TABLE Admissions RENAME COLUMN "Room _Number" TO Billing_Number;

ALTER TABLE Admissions RENAME COLUMN "Admission _Type" TO Admission_Type;

ALTER TABLE Admissions RENAME COLUMN "Lengthofstay" TO Length_Of_Stay;

ALTER TABLE Admissions RENAME COLUMN "Discharge _Date" TO Discharge_Date;

ALTER TABLE Admissions RENAME COLUMN "Test _Results" TO Test_Results;

SELECT * FROM admissions LIMIT 1;


--Average Billing Amount as per condion

 SELECT Medical_Condition,
       ROUND(AVG(Billing_Amount), 2) AS avg_bill,
       COUNT(*) AS admissions
FROM admissions
WHERE Billing_Flag = 'OK'
GROUP BY Medical_Condition
ORDER BY avg_bill DESC;

--Average length of stay by admission type

SELECT Admission_Type,ROUND (AVG(Length_Of_Stay),1) AS Avg_staY, COUNT (*) AS Admission_ID
FROM Admissions
GROUP BY Admission_Type
ORDER BY Avg_stay DESC;

SELECT Admission_Type,
       ROUND(AVG(Length_of_Stay), 1) AS avg_stay,
       COUNT(*) AS admissions
FROM admissions
GROUP BY Admission_Type
ORDER BY avg_stay DESC;

--Average Bill by insurance provider

SELECT Insurance_Provider, 
	ROUND ( AVG(Billing_Amount), 2) AS Avg_bill, 
	COUNT (*) AS Admission_ID
FROM Admissions
WHERE Billing_Flag = 'OK'
GROUP BY Insurance_Provider
ORDER BY Avg_bill DESC;

--Test results by medical Condition

SELECT Medical_Condition,
       Test_Results,
       COUNT(*) AS admissions
FROM admissions
GROUP BY Medical_Condition, Test_Results
ORDER BY Medical_Condition, Test_Results;

-- Which Medical condition brings in the most total Billing_Amount
SELECT Medical_Condition, 
	ROUND (SUM(Billing_Amount), 2) AS Total_amount,
	COUNT (*) Admission_ID 
FROM Admissions
WHERE Billing_Flag = 'OK'
GROUP BY Medical_Condition DESC;

SELECT Insurance_Provider,
       ROUND(SUM(Billing_Amount), 2) AS total_billing,
       COUNT(*) AS admissions
FROM admissions
WHERE Billing_Flag = 'OK'
GROUP BY Insurance_Provider
ORDER BY total_billing DESC;


SELECT ROUND(SUM(Billing_Amount), 2) 
FROM admissions 


SELECT Insurance_Provider, 
	ROUND(SUM(Billing_Amount), 2) AS Total_billing,
	COUNT (*) AS admissions
FROM Admissions
WHERE Billing_Flag = 'OK'
GROUP BY Insurance_Provider
ORDER BY Total_billing DESC;


SELECT Date_of_Admission 
FROM admissions
LIMIT 5;

--Which medical condition use most bed days overall?

SELECT Medical_Condition, SUM(Length_Of_Stay) AS Total_bed_stay,
	ROUND( AVG(Length_Of_Stay),1) AS Avg_lengthofstay,
	COUNT(*) AS Admissions
FROM Admissions
GROUP BY Medical_Condition
ORDER BY Total_bed_stay DESC;

SELECT Medical_Condition,
       SUM(Length_of_Stay) AS total_bed_days
FROM admissions
GROUP BY Medical_Condition
ORDER BY total_bed_days DESC;

--whic medication is prescribed most by medical condition

SELECT Medical_Condition,
       Medication,
       COUNT(*) AS admissions
FROM Admissions
GROUP BY Medical_Condition, Medication
ORDER BY Medical_Condition, Admissions DESC;

SELECT Medical_Condition,
       COUNT(*) AS negative_bills,
       ROUND(SUM(Billing_Amount), 2) AS total_negative
FROM admissions
WHERE Billing_Flag = 'Negative'
GROUP BY Medical_Condition
ORDER BY negative_bills DESC;

SELECT Test_Results,
       ROUND(AVG(Length_of_Stay), 1) AS avg_stay,
       ROUND(AVG(Billing_Amount), 2) AS avg_bill
FROM admissions
WHERE Billing_Flag = 'OK'
GROUP BY Test_Results;