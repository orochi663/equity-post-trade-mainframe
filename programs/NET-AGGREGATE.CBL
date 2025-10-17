IDENTIFICATION DIVISION.
       PROGRAM-ID. NET-AGGREGATE.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Per (ACCOUNT, SYMBOL, TRADE-DATE) accumulate buy/sell quantities and cash,
       *>   apply simple proportional fees, taxes and clearing fees; compute net cash and net quantity.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "SORTED-VALID.DAT".
           SELECT OUT-FILE ASSIGN TO "NET-OUT.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC.
       COPY "VALIDATED-TRADE.CPY".

       FD  OUT-FILE.
       01  OUT-REC.
       COPY "NET-RECORD.CPY".

       WORKING-STORAGE SECTION.
       01  WS-CUR-KEY.
           05  WS-ACCOUNT-ID          PIC X(12).
           05  WS-SYMBOL              PIC X(12).
           05  WS-TRADE-DATE          PIC X(8).

       01  WS-BUY-QTY                 PIC 9(12) VALUE ZERO.
       01  WS-SELL-QTY                PIC 9(12) VALUE ZERO.
       01  WS-BUY-CASH                PIC S9(15)V99 COMP-3 VALUE 0.
       01  WS-SELL-CASH               PIC S9(15)V99 COMP-3 VALUE 0.
       01  WS-FEES                    PIC S9(13)V99 COMP-3 VALUE 0.
       01  WS-TAXES                   PIC S9(13)V99 COMP-3 VALUE 0.
       01  WS-CLR                     PIC S9(13)V99 COMP-3 VALUE 0.
       01  WS-GROSS                   PIC S9(15)V99 COMP-3 VALUE 0.
       01  WS-NETCASH                 PIC S9(15)V99 COMP-3 VALUE 0.
       01  WS-NETQTY                  PIC S9(12) VALUE 0.

       01  FEE-RATE                   PIC S9V9(6) COMP-3 VALUE +0.0005.  *> 5 bps
       01  TAX-RATE                   PIC S9V9(6) COMP-3 VALUE +0.0001.  *> 1 bps
       01  CLR-RATE                   PIC S9V9(6) COMP-3 VALUE +0.00002. *> 0.2 bps

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IN-FILE
           OPEN OUTPUT OUT-FILE
           PERFORM INIT-GROUP
           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END
                 PERFORM FLUSH-GROUP
                 EXIT PERFORM
              END-READ
              IF ACCOUNT-ID NOT = WS-ACCOUNT-ID
                 OR SYMBOL NOT = WS-SYMBOL
                 OR TRADE-DATE NOT = WS-TRADE-DATE
                 PERFORM FLUSH-GROUP
                 PERFORM INIT-GROUP
              END-IF
              PERFORM ACCUMULATE
           END-PERFORM
           CLOSE IN-FILE
           CLOSE OUT-FILE
           GOBACK.

       INIT-GROUP.
           MOVE SPACES TO WS-ACCOUNT-ID WS-SYMBOL WS-TRADE-DATE
           MOVE ZERO TO WS-BUY-QTY WS-SELL-QTY WS-BUY-CASH WS-SELL-CASH WS-FEES WS-TAXES WS-CLR WS-GROSS WS-NETCASH WS-NETQTY.

       ACCUMULATE.
           IF WS-ACCOUNT-ID = SPACES
              MOVE ACCOUNT-ID  TO WS-ACCOUNT-ID
              MOVE SYMBOL      TO WS-SYMBOL
              MOVE TRADE-DATE  TO WS-TRADE-DATE
           END-IF

           IF SIDE = 'B'
              ADD QUANTITY TO WS-BUY-QTY
              COMPUTE WS-GROSS = QUANTITY * PRICE * -1
              ADD WS-GROSS TO WS-BUY-CASH
           ELSE
              ADD QUANTITY TO WS-SELL-QTY
              COMPUTE WS-GROSS = QUANTITY * PRICE
              ADD WS-GROSS TO WS-SELL-CASH
           END-IF

           COMPUTE WS-FEES = WS-FEES + (FUNCTION ABS(WS-GROSS) * FEE-RATE)
           COMPUTE WS-TAXES = WS-TAXES + (FUNCTION ABS(WS-GROSS) * TAX-RATE)
           COMPUTE WS-CLR   = WS-CLR   + (FUNCTION ABS(WS-GROSS) * CLR-RATE).

       FLUSH-GROUP.
           IF WS-ACCOUNT-ID NOT = SPACES
              MOVE WS-ACCOUNT-ID TO ACCOUNT-ID OF NET-KEY
              MOVE WS-SYMBOL     TO SYMBOL OF NET-KEY
              MOVE WS-TRADE-DATE TO TRADE-DATE OF NET-KEY
              MOVE WS-BUY-QTY    TO BUY-QTY
              MOVE WS-SELL-QTY   TO SELL-QTY
              MOVE WS-BUY-CASH   TO BUY-CASH
              MOVE WS-SELL-CASH  TO SELL-CASH
              COMPUTE GROSS-CASH = WS-SELL-CASH + WS-BUY-CASH
              MOVE WS-FEES       TO FEES
              MOVE WS-TAXES      TO TAXES
              MOVE WS-CLR        TO CLEARING-FEE
              COMPUTE NET-CASH   = GROSS-CASH - WS-FEES - WS-TAXES - WS-CLR
              COMPUTE NET-QTY    = WS-BUY-QTY - WS-SELL-QTY
              WRITE OUT-REC
           END-IF.
