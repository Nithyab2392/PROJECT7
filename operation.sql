SELECT * FROM hospital.operations_clean;

select * from previous_admission_count;
# altering date type in operations table 

ALTER TABLE  operations_clean
ADD COLUMN Date_Converted DATE,
ADD COLUMN Month_start_converted Date ;
 
 UPDATE operations_clean SET Date_Converted= STR_TO_DATE(Date, '%d-%m-%Y'); 
 UPDATE operations_clean SET Month_start_converted= STR_TO_DATE(Month_start, '%d-%m-%Y'); 
 
 
 ALTER TABLE operations_clean DROP COLUMN Date,
 DROP COLUMN Month_start;
 ALTER TABLE operations_clean CHANGE Date_Converted Date DATE,
 CHANGE Month_start_converted Month_start DATE;
 
  # 13) Monthly Revenue Trend
 SELECT 
    DATE_FORMAT(Admission_Date, '%Y-%m') AS Month,
   Round( SUM(Bill),2) AS Monthly_Revenue
FROM 
    Patient_Clean
GROUP BY 
    DATE_FORMAT(Admission_Date, '%Y-%m')
ORDER BY 
    DATE_FORMAT(Admission_Date, '%Y-%m');
 
 
 # 14. Monthly Occupancy Trend 
 SELECT DATE_FORMAT(Date, '%Y-%m') AS Month, 
 ROUND(AVG(Occupied_Beds), 2) AS Avg_Occupied_Beds, 
 ROUND(AVG(Available_Beds), 2) AS Avg_Available_Beds, 
 ROUND(AVG(Occupied_Beds) * 100.0 / AVG(Available_Beds), 2) AS 
 Avg_Occupancy_Rate_Percent FROM Operations_Clean 
 GROUP BY DATE_FORMAT(Date,'%Y-%m') ORDER BY Month;
 
 SELECT DATE_FORMAT(Date, '%Y-%m') AS Month, 
 ROUND(AVG(Occupied_Beds), 2) AS Avg_Occupied_Beds, 
 ROUND(AVG(Available_Beds), 2) AS Avg_Available_Beds, ROUND(AVG(Occupied_Beds) * 100.0 / AVG(Available_Beds), 2) AS 
 Avg_Occupancy_Rate_Percent, CASE WHEN AVG(Occupied_Beds) > AVG(Available_Beds) THEN 
 'Yes' ELSE 'No' END AS Overcapacity_Flag FROM Operations_Clean 
 GROUP BY DATE_FORMAT(Date, '%Y-%m') ORDER BY Month;
 
 # 15. High-Risk Patient Identification
 
 SELECT p.Patient_ID, p.Age, p.LOS,P.department,
 COUNT(pa.Patient_ID) AS Previous_Admissions, p.Readmitted_30_Days, 
 CASE WHEN p.Age > 65 OR p.LOS > 10 OR COUNT(pa.Patient_ID) > 2 OR p.Readmitted_30_Days = 1 
 THEN 'High Risk' ELSE 'Low Risk' END AS Risk_Level FROM Patient_Clean p 
 LEFT JOIN Previous_Admission_count pa ON p.Patient_ID = pa.Patient_ID 
 GROUP BY p.Patient_ID, p.Age, p.LOS, p.Readmitted_30_Days,P.department
 ORDER BY Risk_Level DESC, Previous_Admissions DESC, p.LOS DESC;
 
 
 
 # To check Are overcapacity days linked with readmission spikes 
 SELECT 
    o.Date AS Overcapacity_Date,
    COUNT(CASE WHEN p.Readmitted_30_days = 1 THEN 1 END) * 1.0 / COUNT(p.Patient_ID) AS Readmission_Rate
FROM 
    operations_clean o
JOIN 
    patient_clean p
    ON DATE(p.Admission_Date) = DATE(o.Date)
WHERE 
    o.Overcapcity = 'Overcapacity'  # filter only overcapacity days
GROUP BY 
    o.Date
ORDER BY 
    o.Date;
    
    Select * from `previous_admission_count`;
    
# TO KNOW THE  READMISSION RATE %   
SELECT 
    CASE 
        WHEN pa.Prev_Admission_Count > 0 THEN 'Repeat Patient'
        ELSE 'First-time Patient'
    END AS Patient_Type,
    COUNT(CASE WHEN p.Readmitted_30_days= 1 THEN 1 END) * 100.0 / COUNT(*) AS Readmission_Rate_Percentage
FROM
    patient_clean p
JOIN 
    Previous_Admission_count pa
    ON p.Patient_ID = pa.Patient_ID
GROUP BY 
    CASE 
        WHEN pa.Prev_Admission_Count > 0 THEN 'Repeat Patient'
        ELSE 'First-time Patient'
    END;
    
    # TO KNOW THE COUNT OF READMITTED VS FIRST TIME ADMITEED PATIENTS 
    SELECT 
    CASE 
        WHEN pa.Prev_Admission_Count > 0 THEN 'Repeat Patient'
        ELSE 'First-time Patient'
    END AS Patient_Type,
    SUM(CASE WHEN p.Readmitted_30_days = 1 THEN 1 ELSE 0 END) AS Readmitted,
    SUM(CASE WHEN p.Readmitted_30_days = 0 THEN 1 ELSE 0 END) AS Not_Readmitted
FROM 
    patient_clean p
JOIN 
    Previous_Admission_count pa
    ON p.Patient_ID = pa.Patient_ID
GROUP BY 
    Patient_Type;
    
   #  to know the number of patients in each department
   SELECT department, COUNT(*) AS patient_count
FROM patient_clean 
GROUP BY department
ORDER BY patient_count DESC;

   # patient count of age > 50 
    SELECT department, COUNT(*) AS patient_count
FROM patient_clean where age >50 
GROUP BY department
ORDER BY patient_count DESC;

# To know Age wise patients in each department 

SELECT 
    COALESCE(department, 'ALL DEPARTMENTS') AS department,
    COALESCE(
        CASE 
            WHEN age BETWEEN 0 AND 20 THEN '0-20'
            WHEN age BETWEEN 21 AND 40 THEN '21-40'
            WHEN age BETWEEN 41 AND 60 THEN '41-60'
            ELSE '61+' 
        END, 
        'TOTAL'
    ) AS age_group,
    COUNT(*) AS patient_count
FROM patient_clean
GROUP BY department, age_group WITH ROLLUP
ORDER BY department, age_group;



