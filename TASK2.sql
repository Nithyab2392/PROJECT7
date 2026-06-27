select * from claims_clean;
# 8) Claim Status Distribution 
SELECT 
    Status,
    COUNT(*) AS Claim_Count
FROM Claims_Clean
GROUP BY Status
ORDER BY Claim_Count DESC;

# 8) Claim Status Distribution with %
SELECT 
    Status,
    COUNT(*) AS Claim_Count,
    ROUND((COUNT(*) / (SELECT COUNT(*) FROM Claims_Clean)) * 100, 2) 
        AS Percentage
FROM Claims_Clean
GROUP BY Status
ORDER BY Claim_Count DESC;

# 9) Average Settlement Days by Payer 

  SELECT payer_name, ROUND(AVG(CAST(Settlement_Days AS FLOAT)), 2) 
  AS Avg_Settlement_Days 
  FROM Claims_Clean WHERE Settlement_Days IS NOT NULL
  GROUP BY payer_name ORDER BY Avg_Settlement_Days DESC;
  
  SELECT Payer_name, 
  ROUND(AVG(DATEDIFF(Claim_Settled_Date, Claim_Submitted_Date)), 2) 
  AS Avg_Settlement_Days FROM Claims_Clean WHERE Claim_Settled_Date IS NOT NULL AND 
  Claim_Submitted_Date IS NOT NULL GROUP BY Payer_name ORDER BY Avg_Settlement_Days DESC;
  
   # changing Claims_clean table date type 
  ALTER TABLE Claims_Clean 
  ADD COLUMN Submitted_Date_Converted DATE, 
  ADD COLUMN Settled_Date_Converted DATE;
  
   UPDATE Claims_Clean 
   SET Submitted_Date_Converted = STR_TO_DATE(Claim_Submitted_Date, '%d-%m-%y'), 
   Settled_Date_Converted = STR_TO_DATE(Claim_Settled_Date, '%d-%m-%y');
   
  Select * from claims_clean where Settlement_days='pending';
  # 10 Top 5 Revenue Departments
  SELECT 
    Department,
    ROUND(SUM(Bill), 2) AS Total_Revenue
FROM Patient_Clean
GROUP BY Department
ORDER BY Total_Revenue DESC limit  5;

select * from treatment_summary;

# 11) Average Treatment Cost per Patient
SELECT ROUND(AVG(Total_Treatment_Cost), 2) AS 
Avg_Treatment_Cost FROM Treatment_summary;

# Average bill per department wise 
SELECT ROUND(AVG(Bill), 2) AS 
Avg_bill FROM patient_clean;
# 12) Monthly Readmission Trend

SELECT DATE_FORMAT(Admission_Date, '%Y-%m') AS Month,
 COUNT(*) AS Total_Admissions, SUM(Readmitted_30_Days) AS 
 Readmissions, ROUND(SUM(Readmitted_30_Days) * 100.0 / COUNT(*), 2) AS 
Readmission_Rate_Percent FROM Patient_Clean GROUP BY DATE_FORMAT(Admission_Date, '%Y-%m') ORDER BY Month ;

 # changing columns to date type of patient table 
ALTER TABLE Patient_Clean 
ADD COLUMN Admission_Date_Converted DATE;

ALTER TABLE Patient_Clean 
ADD COLUMN Discharge_Date_Converted DATE;


UPDATE Patient_Clean SET Admission_Date_Converted = STR_TO_DATE(Admission_Date, '%d-%m-%Y');
UPDATE Patient_Clean SET Discharge_Date_Converted = STR_TO_DATE(Discharge_Date, '%d-%m-%Y');

ALTER TABLE Patient_Clean DROP COLUMN Admission_Date;
ALTER TABLE Patient_Clean DROP COLUMN Discharge_Date;
 ALTER TABLE Patient_Clean CHANGE Admission_Date_Converted Admission_Date DATE;
 ALTER TABLE Patient_Clean CHANGE Discharge_Date_Converted Discharge_Date DATE;
 
  # changing columns to date type of claims_clean table 
  ALTER TABLE claims_clean 
ADD COLUMN Claim_Submitted_Date_Converted DATE,
ADD COLUMN Claim_Settled_Date_converted Date ;
UPDATE claims_clean SET Claim_Submitted_Date_Converted= STR_TO_DATE(Claim_Submitted_Date, '%d-%m-%Y'); 
 UPDATE claims_clean SEt  Claim_Settled_Date_converted=STR_TO_DATE(Claim_Settled_Date, '%d-%m-%Y');
 ALTER TABLE claims_clean DROP COLUMN Claim_Submitted_Date,
 DROP COLUMN Claim_Settled_Date;
 
 ALTER TABLE Claims_Clean CHANGE Claim_Submitted_Date_Converted Claim_Submitted_Date DATE,
 CHANGE Claim_settled_Date_Converted Claim_Settled_Date DATE;