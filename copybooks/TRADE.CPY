01  TRADE-RECORD.
    05  TRADE-ID                  PIC X(12).
    05  TRADE-DATE                PIC X(8).        *> YYYYMMDD
    05  TRADE-TIME                PIC X(6).        *> HHMMSS
    05  SETTLE-DATE               PIC X(8).        *> YYYYMMDD
    05  ACCOUNT-ID                PIC X(12).
    05  SYMBOL                    PIC X(12).
    05  SIDE                      PIC X.           *> 'B' (Buy) or 'S' (Sell)
    05  QUANTITY                  PIC 9(9).        *> whole shares
    05  PRICE                     PIC S9(7)V9999 COMP-3.   *> trade price
    05  GROSS-AMOUNT              PIC S9(13)V99 COMP-3.    *> price * qty; negative for buys
    05  CURRENCY                  PIC X(3).
    05  VENUE                     PIC X(4).
    05  EXEC-ID                   PIC X(12).
