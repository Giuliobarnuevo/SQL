/*Question 1:Least Funded Loan Purpose Category:  We would like to study the loan purposecategory that received the leastfunds. Create a SQL View, named vQuestion1_Team#that showsthe column headings Loan Purposeand 
The Least Total Amount funded. Using fetchcommand will receive 75% credit even if it produces the correct results*/

CREATE OR REPLACE VIEW vQuestion1_Team5B AS
SELECT LOAN.LOAN_PURPOSE AS "Loan Purpose", SUM(LOAN_FINANCIAL.LOAN_AMOUNT) AS "Loan Total Amount" FROM LOAN
INNER JOIN LOAN_FINANCIAL ON 
    LOAN.LOAN_ID = LOAN_FINANCIAL.LOAN_ID
GROUP BY 
    LOAN.LOAN_PURPOSE
HAVING
 SUM(LOAN_FINANCIAL.LOAN_AMOUNT) = (SELECT MIN(SUM(LOAN_FINANCIAL.LOAN_AMOUNT)) FROM (SELECT LOAN.LOAN_PURPOSE, SUM(LOAN_FINANCIAL.LOAN_AMOUNT)FROM LOAN
            INNER JOIN 
                LOAN_FINANCIAL ON LOAN.LOAN_ID = LOAN_FINANCIAL.LOAN_ID
            GROUP BY 
                LOAN.LOAN_PURPOSE) Subquery );
        
/* Question 2:Calculation Accuracy: We would like to examine how correct the Loan Installmentcalculations are in this database. Loan Installment is calculated and given in the database as a monthly dollarvalue per each loan. 
Loan Interest rate is given as an annual percentage value, so 11.02 interest loan is really 11.02%per year; this is crucial for the calculations. The loan Term is represented by the number of months. 
Create a SQL View, named vQuestion2_Team#that shows two columns one is the Loan Installment column available in the database and the second to show the verified calculation using SQL.
Use the headings:  Loan Installment  Currently in DB and Loan Installment Calculation Verified. 
Hint:  there is a function in almost every computer language that is commonly used to calculate monthly installments on loans, mortgages, car leases, etc. 
Excel, for example, has PMT. In your calculation verification, you need to research the equivalent Oracle SQLfunction to use in this question.
tt is out there but if you are not able to find it, you may request it from the instructor,but you will receive only 50% credit if question produces correct results*/

CREATE OR REPLACE VIEW vQuestion2_Team5B AS
SELECT LOAN_INSTALLMENT, 

/*Question 3:Examine Loan Performance.Explore the loan statuscolumn in the database, there are five distinct statuses, also called loan status categories. 
You need to first find out thosedistinct categoriesusing any SQL method. Generally, late or in grace period loancategories are problematic to creditors. 
Create a SQL View, named vQuestion3_Team#that shows those problematic loan categories and % ofeachtototal number of loans. Round to 3decimals and 
use the headings:  Loan Status Categoryand Percentageof Total Number of Loans. You must use SQL to figure out the total number of loans, 
do not hard-code that numberin the query. Use VIEWS as intermediate objects if necessary.*/

CREATE OR REPLACE VIEW vQuestion3_Team5B AS

SELECT LOAN_STATUS AS "Loan Status Category", ROUND((COUNT(LOAN_ID)*100/(SELECT COUNT(LOAN_ID) FROM LOAN_FUNDING)),3)*100 AS "Percentageof Total Number of Loans" FROM LOAN_FUNDING
GROUP BY LOAN_STATUS
HAVING
    LOAN_STATUS IN (SELECT LOAN_STATUS FROM LOAN_FUNDING WHERE LOAN_STATUS = 'In Grace Period' or LOAN_STATUS LIKE  '%Late%');
    
/*Question 4:Impact of Credit Historyon consumer eligibility for a loan. 
Length of credit history has a medium impact on whether a consumer is granted a loan or not. 
The length is based on the last credit pull date and earliest credit line date. 
Wewould like to find out which US State has the consumer with the highest Credit History length in Years. 
Create a SQL View, named vQuestion4_Team#that shows two columns with the headings:  Stateand Highest Credit History Length in Years.*/

CREATE OR REPLACE VIEW vQuestion4_Team5B AS

SELECT BORROWER.STATE AS "State", (SYSDATE - LEAST(TO_DATE((BORROWER_CREDIT.EARLIEST_CREDIT_LINE_DATE), 'DD-MON-RRRR'), NVL(TO_DATE(BORROWER_CREDIT.LAST_CREDIT_PULL_DATE, 'DD-MON-RRRR'), SYSDATE)))/360 AS "Highest Credit History Length in Years" FROM BORROWER
INNER JOIN BORROWER_CREDIT ON BORROWER.BORROWER_ID = BORROWER_CREDIT.BORROWER_ID
WHERE
    ((SYSDATE - LEAST(TO_DATE((BORROWER_CREDIT.EARLIEST_CREDIT_LINE_DATE), 'DD-MON-RRRR'), NVL(TO_DATE(BORROWER_CREDIT.LAST_CREDIT_PULL_DATE, 'DD-MON-RRRR'), SYSDATE)))/360) = 
    (SELECT MAX((SYSDATE - LEAST(TO_DATE(BORROWER_CREDIT.EARLIEST_CREDIT_LINE_DATE, 'DD-MON-RRRR'),NVL(TO_DATE(BORROWER_CREDIT.LAST_CREDIT_PULL_DATE, 'DD-MON-RRRR'), SYSDATE)))/360) FROM BORROWER INNER JOIN BORROWER_CREDIT ON BORROWER.BORROWER_ID = BORROWER_CREDIT.BORROWER_ID);

/*Question 5:Top Borrowers and their incomes. We need to list the top 5 borrowers, their incomes, the amount of loans they borrowed each and the state where they live. 
Create a SQL View, named vQuestion5_Team#that shows the columns with the headings: Borrower ID,Income,Loan Amount, and State 
sorting on highest income. 
No restrictions on SQL commands that you use. */

CREATE OR REPLACE VIEW vQuestion5_Team5B AS

SELECT BORROWER.BORROWER_ID AS "Borrower ID", BORROWER_INCOME.ANNUAL_INCOME AS "Income", COUNT(LOAN.LOAN_ID) AS "Loan Amount", BORROWER.STATE AS "State" FROM BORROWER 
INNER JOIN BORROWER_INCOME ON BORROWER.BORROWER_ID = BORROWER_INCOME.BORROWER_ID
INNER JOIN LOAN ON BORROWER.BORROWER_ID = LOAN.BORROWER_ID 
GROUP BY BORROWER.BORROWER_ID, BORROWER_INCOME.ANNUAL_INCOME, BORROWER.STATE
ORDER BY BORROWER_INCOME.ANNUAL_INCOME DESC
FETCH FIRST 5 ROWS ONLY;

/* Question 6 */

CREATE OR REPLACE VIEW vQuestion6_Team5B AS

SELECT BORROWER_ID AS "Borrower ID", ROUND((100-((TOTAL_OUTSTANDING_BALANCES_EXCLUDING_MORTGAGE/TOTAL_HIGH_CREDIT_LIMITS)*100))*0.3
        + (100- NUMBER_OF_ACCOUNTS_90_DAYS_PAST_DUE_IN_THE_LAST_24_MONTHS)*0.35
        + PERCENTAGE_OF_ACCOUNTS_NEVER_DELINQUENT*0.15
        + (100 - PERCENTAGE_OF_ACCOUNTS_WITH_UTILIZATION_OVER_75_PERCENT)*0.1
        + (1-NUMBER_OF_BANKRUPTCIES)*0.1 ,0) AS "Raw FICO"
FROM FICO
