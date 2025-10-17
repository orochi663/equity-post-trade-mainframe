IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPUTE-SLIPPAGE.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Merge-join trades and bars by (SYMBOL, DATE, MINUTE) and compute slippage:
       *>     slippage_bps = 10_000 * (fill_price - mid) / mid
       *>   Here mid is approximated as (OPEN + CLOSE) / 2 for the minute.
       *> Inputs must be sorted:
       *>   - TRADES-BY-MINUTE.DAT (SYMBOL, TRADE-DATE, TRADE-MINUTE)
       *>   - BARS-SORTED.DAT (SYMBOL, BAR-DATE, BAR-MINUTE)

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TRD-FILE ASSIGN TO "TRADES-BY-MINUTE.DAT".
           SELECT BAR-FILE ASSIGN TO "BARS-SORTED.DAT".
           SELECT OUT-FILE ASSIGN TO "SLIPPAGE.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  TRD-FILE.
       01  TRD-REC.
       COPY "VALIDATED-TRADE.CPY".

       FD  BAR-FILE.
       01  BAR-REC.
       COPY "BAR.CPY".

       FD  OUT-FILE.
       01  OUT-REC.
       COPY "SLIPPAGE.CPY".

       WORKING-STORAGE SECTION.
       01  TRD-MINUTE   PIC X(4).
       01  MID          PIC S9(7)V9999 COMP-3.
       01  DELTA        COMP-2.
       01  BPS          PIC S9(5)V9(2) COMP-3.

       01  END-TRD      PIC X VALUE 'N'.
       01  END-BAR      PIC X VALUE 'N'.

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT TRD-FILE BAR-FILE
           OPEN OUTPUT OUT-FILE

           PERFORM READ-TRD
           PERFORM READ-BAR

           PERFORM UNTIL END-TRD = 'Y' OR END-BAR = 'Y'
              MOVE TRADE-TIME (1:4) TO TRD-MINUTE

              EVALUATE TRUE
                 WHEN SYMBOL < BAR-REC::SYMBOL
                    PERFORM READ-TRD
                 WHEN SYMBOL > BAR-REC::SYMBOL
                    PERFORM READ-BAR
                 WHEN TRADE-DATE < BAR-DATE
                    PERFORM READ-TRD
                 WHEN TRADE-DATE > BAR-DATE
                    PERFORM READ-BAR
                 WHEN TRD-MINUTE < BAR-MINUTE
                    PERFORM READ-TRD
                 WHEN TRD-MINUTE > BAR-MINUTE
                    PERFORM READ-BAR
                 WHEN OTHER
                    *> Match: compute slippage and write
                    COMPUTE MID = (OPEN + CLOSE) / 2
                    IF MID NOT = 0
                       COMPUTE DELTA = (PRICE - MID) / MID
                       COMPUTE BPS = DELTA * 10000
                    ELSE
                       MOVE 0 TO BPS
                    END-IF
                    MOVE ACCOUNT-ID TO ACCOUNT-ID OF OUT-REC
                    MOVE SYMBOL     TO SYMBOL OF OUT-REC
                    MOVE TRADE-DATE TO TRADE-DATE OF OUT-REC
                    MOVE TRD-MINUTE TO TRADE-MINUTE OF OUT-REC
                    MOVE PRICE      TO FILL-PRICE
                    MOVE MID        TO MID-PRICE
                    MOVE BPS        TO SLIPPAGE-BPS
                    WRITE OUT-REC
                    PERFORM READ-TRD
              END-EVALUATE
           END-PERFORM

           CLOSE TRD-FILE BAR-FILE OUT-FILE
           GOBACK.

       READ-TRD.
           READ TRD-FILE AT END MOVE 'Y' TO END-TRD END-READ.

       READ-BAR.
           READ BAR-FILE AT END MOVE 'Y' TO END-BAR END-READ.
