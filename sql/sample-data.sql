-- Era of i | Synthetic data. Repeated builds insert missing seed IDs only.
MERGE INTO CUSTOMER AS T
USING (VALUES
    (1, 'Northwind Demo', 'Calgary', 'A'),
    (2, 'Prairie Demo', 'Edmonton', 'A'),
    (3, 'Pacific Demo', 'Vancouver', 'I')
) AS S (CUST_ID, CUST_NAME, CITY, STATUS)
ON T.CUST_ID = S.CUST_ID
WHEN NOT MATCHED THEN
    INSERT (CUST_ID, CUST_NAME, CITY, STATUS)
    VALUES (S.CUST_ID, S.CUST_NAME, S.CITY, S.STATUS);
