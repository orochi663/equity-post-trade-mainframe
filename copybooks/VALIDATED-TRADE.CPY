01  VALIDATED-TRADE-RECORD.
    05  TRADE-ID                  PIC X(12).
    05  TRADE-DATE                PIC X(8).
    05  TRADE-TIME                PIC X(6).
    05  SETTLE-DATE               PIC X(8).
    05  ACCOUNT-ID                PIC X(12).
    05  SYMBOL                    PIC X(12).
    05  SIDE                      PIC X.
    05  QUANTITY                  PIC 9(9).
    05  PRICE                     PIC S9(7)V9999 COMP-3.
    05  GROSS-AMOUNT              PIC S9(13)V99 COMP-3.
    05  CURRENCY                  PIC X(3).
    05  VENUE                     PIC X(4).
    05  EXEC-ID                   PIC X(12).
    05  VALID-STATUS              PIC X.
        88 VALID-OK               VALUE 'Y'.
        88 VALID-FAIL             VALUE 'N'.
