01  SLIPPAGE-RECORD.
    05  ACCOUNT-ID                PIC X(12).
    05  SYMBOL                    PIC X(12).
    05  TRADE-DATE                PIC X(8).
    05  TRADE-MINUTE              PIC X(4).            *> HHMM
    05  FILL-PRICE                PIC S9(7)V9999 COMP-3.
    05  MID-PRICE                 PIC S9(7)V9999 COMP-3.
    05  SLIPPAGE-BPS              PIC S9(5)V9(2) COMP-3.  *> basis points, e.g., +12.34
