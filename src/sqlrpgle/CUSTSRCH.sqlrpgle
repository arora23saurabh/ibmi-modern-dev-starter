**free
// ========================================================================
// Program     : CUSTSRCH
// Description : Search for a single customer by ID and report to joblog
// Project     : Era of i - IBM i Modern Development Starter Kit
// Parameters  : pCustId CHAR(10) - customer ID to look up (input)
// ========================================================================
ctl-opt dftactgrp(*no) actgrp(*new);

dcl-pi *n;
   pCustId char(10);
end-pi;

dcl-s trimmedId varchar(10);
dcl-s numericId int(10);
dcl-s custName  varchar(24);
dcl-s custCity  varchar(20);
dcl-s custStatus char(1);
dcl-s idx        int(5);
dcl-s ch         char(1);
dcl-s isValid    ind inz(*on);

// -----------------------------------------------------------------
// 1. Trim whitespace from the input parameter.
// -----------------------------------------------------------------
trimmedId = %trim(pCustId);

// -----------------------------------------------------------------
// 2. Validate: must be 1-9 decimal digits (positive integer only).
//    Zero is excluded because CUST_ID is a positive primary key.
// -----------------------------------------------------------------
if %len(trimmedId) = 0 or %len(trimmedId) > 9;
   isValid = *off;
else;
   for idx = 1 to %len(trimmedId);
      ch = %subst(trimmedId : idx : 1);
      if ch < '0' or ch > '9';
         isValid = *off;
         leave;
      endif;
   endfor;
endif;

if not isValid;
   snd-msg *escape ('CUSTSRCH: Invalid customer ID "' +
                    %trim(pCustId) + '". Must be 1-9 digits.');
endif;

numericId = %int(trimmedId);
if numericId <= 0;
   snd-msg *escape ('CUSTSRCH: Customer ID must be greater than zero.');
endif;

// -----------------------------------------------------------------
// 3. Query the CUSTOMER table. The build supplies DFTRDBCOL.
// -----------------------------------------------------------------
exec sql
   select CUST_NAME, CITY, STATUS
     into :custName, :custCity, :custStatus
     from CUSTOMER
    where CUST_ID = :numericId;

if SQLCOD = 100;
   snd-msg *escape ('CUSTSRCH: Customer ID ' +
                    %trim(trimmedId) + ' not found.');
elseif SQLCOD <> 0;
   snd-msg *escape ('CUSTSRCH: SQL error. SQLCODE=' + %char(SQLCOD));
endif;

// -----------------------------------------------------------------
// 4. Report the results to the joblog.
// -----------------------------------------------------------------
snd-msg ('CUSTSRCH: ID=' + %trim(trimmedId) +
         ' Name='   + %trim(custName) +
         ' City='   + %trim(custCity) +
         ' Status=' + custStatus);

*inlr = *on;
return;
