IDENTIFICATION DIVISION.
       PROGRAM-ID. VALIDATE-TRADES.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Middle-office style sanity checks and normalization.
       *>   - Ensures side ∈ {B,S}, qty>0, price>0, currency whitelisted.
       *>   - Ensures trade-date ≤ settle-date (lexicographic YYYYMMDD).
       *>   - Computes GROSS-AMOUNT if missing; for buys, cash is negative.
       *> Output:
       *>   VALIDATED.DAT with VALID-STATUS='Y' rows only.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "TRADES.DAT".
           SELECT OUT-FILE ASSIGN TO "VALIDATED.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC.
       COPY "TRADE.CPY".

       FD  OUT-FILE.
       01  OUT-REC.
       COPY "VALIDATED-TRADE.CPY".

       WORKING-STORAGE SECTION.
       01  WS-OK               PIC X.
       01  WS-GROSS            PIC S9(15)V99 COMP-3.

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IN-FILE
           OPEN OUTPUT OUT-FILE
           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END EXIT PERFORM END-READ
              PERFORM VALIDATE-ROW
              IF WS-OK = 'Y'
                 PERFORM NORMALIZE
                 MOVE 'Y' TO VALID-STATUS
                 MOVE CORRESPONDING IN-REC TO OUT-REC
                 WRITE OUT-REC
              END-IF
           END-PERFORM
           CLOSE IN-FILE
           CLOSE OUT-FILE
           GOBACK.

       VALIDATE-ROW.
           MOVE 'Y' TO WS-OK
           IF SIDE NOT = 'B' AND SIDE NOT = 'S'
              MOVE 'N' TO WS-OK
           END-IF
           IF QUANTITY = 0
              MOVE 'N' TO WS-OK
           END-IF
           IF PRICE <= 0
              MOVE 'N' TO WS-OK
           END-IF
           IF CURRENCY NOT = 'USD' AND CURRENCY NOT = 'EUR' AND CURRENCY NOT = 'GBP'
              MOVE 'N' TO WS-OK
           END-IF
           IF TRADE-DATE > SETTLE-DATE
              MOVE 'N' TO WS-OK
           END-IF.

       NORMALIZE.
           IF GROSS-AMOUNT = 0
              COMPUTE WS-GROSS = QUANTITY * PRICE
              IF SIDE = 'B'
                 COMPUTE WS-GROSS = 0 - WS-GROSS
              END-IF
              MOVE WS-GROSS TO GROSS-AMOUNT
           END-IF.
