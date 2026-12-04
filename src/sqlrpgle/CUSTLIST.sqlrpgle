**free
// Era of i | Read customers from Db2 for i using embedded SQL.
ctl-opt dftactgrp(*no) actgrp(*new);

dcl-s custId int(10);
dcl-s custName varchar(24);
dcl-s custCity varchar(20);
dcl-s custStatus char(1);
dcl-s rowCount int(10) inz(0);

// The build supplies DFTRDBCOL. Do not hardcode a library here.
exec sql declare C1 cursor for
    select CUST_ID, CUST_NAME, CITY, STATUS
      from CUSTOMER
      order by CUST_ID;

exec sql open C1;
if SQLCOD <> 0;
    snd-msg *escape ('OPEN failed. SQLCODE=' + %char(SQLCOD));
endif;

dow *on;
    exec sql fetch next from C1
        into :custId, :custName, :custCity, :custStatus;
    if SQLCOD = 100;
        leave;
    elseif SQLCOD <> 0;
        snd-msg *escape ('FETCH failed. SQLCODE=' + %char(SQLCOD));
    endif;
    rowCount += 1;
    snd-msg ('ID ' + %char(custId) + ': ' + %trim(custName)
             + ' | ' + %trim(custCity) + ' | ' + custStatus);
enddo;

exec sql close C1;
if SQLCOD <> 0;
    snd-msg *escape ('CLOSE failed. SQLCODE=' + %char(SQLCOD));
endif;

snd-msg ('Customers found: ' + %char(rowCount));
*inlr = *on;
return;
