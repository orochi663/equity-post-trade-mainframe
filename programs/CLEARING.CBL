IDENTIFICATION DIVISION.
       PROGRAM-ID. CLEARING.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Convert net positions into settlement obligations:
       *>   - ACTION: RECEIVE (net long) or DELIVER (net short)
       *>   - CASH-DIRECTION: PAY or RECEIVE based on net cash sign

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "NET-OUT.DAT".
           SELECT OUT-FILE ASSIGN TO "OBLIGATIONS.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC.
       COPY "NET-RECORD.CPY".

       FD  OUT-FILE.
       01  OUT-REC.
       COPY "CLEARING-OBL.CPY".

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IN-FILE
           OPEN OUTPUT OUT-FILE
           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END EXIT PERFORM END-READ
              MOVE ACCOUNT-ID OF NET-KEY TO ACCOUNT-ID
              MOVE SYMBOL OF NET-KEY     TO SYMBOL
              MOVE TRADE-DATE OF NET-KEY TO SETTLE-DATE
              MOVE 'USD'                 TO CURRENCY

              IF NET-QTY > 0
                 MOVE 'RECEIVE' TO ACTION
                 MOVE NET-QTY   TO QTY
                 IF NET-CASH < 0
                    MOVE 'PAY' TO CASH-DIRECTION
                    MOVE FUNCTION ABS(NET-CASH) TO CASH-AMOUNT
                 ELSE
                    MOVE 'RECEIVE' TO CASH-DIRECTION
                    MOVE NET-CASH TO CASH-AMOUNT
                 END-IF
              ELSE IF NET-QTY < 0
                 MOVE 'DELIVER' TO ACTION
                 MOVE FUNCTION ABS(NET-QTY) TO QTY
                 IF NET-CASH > 0
                    MOVE 'RECEIVE' TO CASH-DIRECTION
                    MOVE NET-CASH TO CASH-AMOUNT
                 ELSE
                    MOVE 'PAY' TO CASH-DIRECTION
                    MOVE FUNCTION ABS(NET-CASH) TO CASH-AMOUNT
                 END-IF
              ELSE
                 MOVE 'RECEIVE' TO ACTION
                 MOVE 0 TO QTY
                 IF NET-CASH >= 0
                    MOVE 'RECEIVE' TO CASH-DIRECTION
                    MOVE NET-CASH TO CASH-AMOUNT
                 ELSE
                    MOVE 'PAY' TO CASH-DIRECTION
                    MOVE FUNCTION ABS(NET-CASH) TO CASH-AMOUNT
                 END-IF
              END-IF
              WRITE OUT-REC
           END-PERFORM
           CLOSE IN-FILE
           CLOSE OUT-FILE
           GOBACK.
