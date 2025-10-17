01  CLEARING-OBLIGATION.
    05  ACCOUNT-ID                PIC X(12).
    05  SYMBOL                    PIC X(12).
    05  SETTLE-DATE               PIC X(8).
    05  ACTION                    PIC X(7).   *> RECEIVE or DELIVER
    05  QTY                       PIC 9(12).
    05  CASH-DIRECTION            PIC X(7).   *> PAY or RECEIVE
    05  CASH-AMOUNT               PIC S9(15)V99 COMP-3.
    05  CURRENCY                  PIC X(3).
