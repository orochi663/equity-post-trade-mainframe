01  NET-RECORD.
    05  NET-KEY.
        10  ACCOUNT-ID            PIC X(12).
        10  SYMBOL                PIC X(12).
        10  TRADE-DATE            PIC X(8).
    05  BUY-QTY                   PIC 9(12).
    05  SELL-QTY                  PIC 9(12).
    05  BUY-CASH                  PIC S9(15)V99 COMP-3.  *> negative (cash out)
    05  SELL-CASH                 PIC S9(15)V99 COMP-3.  *> positive (cash in)
    05  GROSS-CASH                PIC S9(15)V99 COMP-3.  *> SELL-CASH + BUY-CASH
    05  FEES                      PIC S9(13)V99 COMP-3.
    05  TAXES                     PIC S9(13)V99 COMP-3.
    05  CLEARING-FEE              PIC S9(13)V99 COMP-3.
    05  NET-CASH                  PIC S9(15)V99 COMP-3.  *> GROSS-CASH - FEES - TAXES - CLEARING-FEE
    05  NET-QTY                   PIC S9(12).           *> BUY-QTY - SELL-QTY
