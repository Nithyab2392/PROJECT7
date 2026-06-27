

use hospital;
select *  from operations_clean;
select * from patient_clean;
select * from claims_clean;
select * from treatment_summary;
select * from claims_clean where claim_id=106338;


#  1)   Overall Readmission Rate 

SELECT ROUND( (SUM(CASE WHEN Readmitted_30_Days = 1 THEN 1 ELSE 0 END) * 100.0) / 
COUNT(Patient_ID), 2 ) AS Readmission_Rate_Percentage FROM Patient_Clean;


 #  2)   Overall Department wise Readmission Rate 
SELECT Department, COUNT(Patient_ID) AS Total_Patients, 
SUM(CASE WHEN Readmitted_30_Days = 1 THEN 1 ELSE 0 END) AS Readmissions, 
ROUND( (SUM(CASE WHEN Readmitted_30_Days = 1 THEN 1 ELSE 0 END) * 100.0) /
 COUNT(Patient_ID), 2 ) AS Readmission_Rate_Percentage FROM Patient_Clean GROUP BY Department ORDER BY Readmission_Rate_Percentage DESC;
 
 
 #  3) Average Length of Stay (LOS) by Department
 SELECT 
    Department,
    ROUND(AVG(LOS), 2) AS Avg_Length_of_Stay
FROM Patient_Clean
GROUP BY Department
ORDER BY Avg_Length_of_Stay DESC;

SELECT Department, 
ROUND(AVG(DATEDIFF(Discharge_Date, Admission_Date)), 2) AS 
Avg_LOS, ROUND(AVG(Readmitted_30_Days) * 100, 2) AS Readmission_Rate_Percent 
FROM Patient_Clean GROUP BY Department ORDER BY Avg_LOS DESC;


# 4)  Readmission by Age Band
SELECT AGE_BAND, COUNT(Patient_ID) AS Total_Patients, 
SUM(CASE WHEN Readmitted_30_Days = 1 THEN 1 ELSE 0 END) AS Readmissions, 
ROUND( (SUM(CASE WHEN Readmitted_30_Days = 1 THEN 1 ELSE 0 END) * 100.0) /
 COUNT(Patient_ID), 2 ) AS Readmission_Rate_Percentage FROM Patient_Clean GROUP BY age_band ORDER BY age_band Asc;
 
# 5) Revenue by Department

SELECT 
    Department,
    ROUND(SUM(Bill), 2) AS Total_Revenue
FROM Patient_Clean
GROUP BY Department
ORDER BY Total_Revenue DESC;

 SELECT 
    Department,
    CONCAT('$', FORMAT(SUM(Bill), 2)) AS Total_Revenue
FROM Patient_Clean
GROUP BY Department
ORDER BY SUM(Bill) DESC;

SELECT 
    Department,
    round (SUM(Bill),2) AS Total_Revenue ,
    
    CASE 
        WHEN SUM(Bill) >= 1000000 
            THEN CONCAT(ROUND(SUM(Bill)/1000000,2), ' Million')
        WHEN SUM(Bill) >= 1000 
            THEN CONCAT(ROUND(SUM(Bill)/1000,2), ' Thousand')
        ELSE CONCAT(ROUND(SUM(Bill),2))
    END AS Revenue_In_Words                          # revenue in words query
    

FROM Patient_Clean
GROUP BY Department
ORDER BY Total_Revenue DESC;
 
 # 6) Revene lost through claims rejection
 
    SELECT 
    ROUND(SUM(Claim_Amount), 2) AS Revenue_Lost
FROM Claims_Clean
WHERE Status = 'Rejected';
#  6 each department wise 
SELECT 
    Payer_Name,
    ROUND(SUM(Claim_Amount), 2) AS Revenue_Lost
FROM Claims_Clean
WHERE Status = 'Rejected'
GROUP BY Payer_Name
ORDER BY Revenue_Lost DESC;

# Not needed 
 SELECT 
    ROUND(SUM(Claim_Amount), 2) AS Overall_Total_Revenue,
    ROUND(SUM(CASE 
                WHEN Status = 'Rejected' 
                THEN Claim_Amount 
                ELSE 0 
              END), 2) AS Overall_Revenue_Lost
FROM Claims_Clean;


# 7. Claim Approval Rate 
SELECT 
    COUNT(*) AS Total_Claims,
    SUM(CASE 
            WHEN Status = 'Approved' 
            THEN 1 
            ELSE 0 
        END) AS Approved_Claims,
    ROUND(
        (SUM(CASE 
                WHEN Status = 'Approved' 
                THEN 1 
                ELSE 0 
             END) 
        / COUNT(*)) * 100, 
    2) AS Approval_Rate_Percentage
FROM Claims_Clean;


 