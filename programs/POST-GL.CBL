IDENTIFICATION DIVISION.
       PROGRAM-ID. POST-GL.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Produce double-entry general ledger postings for net security and expense lines.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "NET-OUT.DAT".
           SELECT OUT-FILE ASSIGN TO "GL-POST.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC.
       COPY "NET-RECORD.CPY".

       FD  OUT-FILE.
       01  OUT-REC.
       COPY "GL-ENTRY.CPY".

       WORKING-STORAGE SECTION.
       01  WS-DATE                   PIC X(8).

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IN-FILE
           OPEN OUTPUT OUT-FILE
           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END EXIT PERFORM END-READ

              MOVE TRADE-DATE OF NET-KEY TO GL-DATE
              MOVE 'USD' TO CURRENCY
              MOVE ACCOUNT-ID OF NET-KEY TO REF-ACCOUNT
              MOVE SYMBOL OF NET-KEY      TO REF-SYMBOL

              *> Net security vs cash
              IF NET-CASH < 0
                 *> Buy: DR Securities / CR Cash
                 MOVE 'SECURITIES'     TO ACCOUNT-CODE
                 MOVE FUNCTION ABS(NET-CASH) TO DEBIT-AMT
                 MOVE 0 TO CREDIT-AMT
                 MOVE 'Buy net' TO REF-DESC
                 WRITE OUT-REC

                 MOVE 'CASH'           TO ACCOUNT-CODE
                 MOVE 0 TO DEBIT-AMT
                 MOVE FUNCTION ABS(NET-CASH) TO CREDIT-AMT
                 MOVE 'Buy net cash' TO REF-DESC
                 WRITE OUT-REC
              ELSE
                 *> Sell: DR Cash / CR Securities
                 MOVE 'CASH'           TO ACCOUNT-CODE
                 MOVE NET-CASH TO DEBIT-AMT
                 MOVE 0 TO CREDIT-AMT
                 MOVE 'Sell net cash' TO REF-DESC
                 WRITE OUT-REC

                 MOVE 'SECURITIES'     TO ACCOUNT-CODE
                 MOVE 0 TO DEBIT-AMT
                 MOVE NET-CASH TO CREDIT-AMT
                 MOVE 'Sell net' TO REF-DESC
                 WRITE OUT-REC
              END-IF

              *> Expenses: fees, taxes, clearing
              IF FEES NOT = 0
                 MOVE 'FEES-EXP' TO ACCOUNT-CODE
                 MOVE FEES TO DEBIT-AMT
                 MOVE 0 TO CREDIT-AMT
                 MOVE 'Fees' TO REF-DESC
                 WRITE OUT-REC

                 MOVE 'CASH' TO ACCOUNT-CODE
                 MOVE 0 TO DEBIT-AMT
                 MOVE FEES TO CREDIT-AMT
                 MOVE 'Fees cash' TO REF-DESC
                 WRITE OUT-REC
              END-IF

              IF TAXES NOT = 0
                 MOVE 'TAX-EXP' TO ACCOUNT-CODE
                 MOVE TAXES TO DEBIT-AMT
                 MOVE 0 TO CREDIT-AMT
                 MOVE 'Taxes' TO REF-DESC
                 WRITE OUT-REC

                 MOVE 'CASH' TO ACCOUNT-CODE
                 MOVE 0 TO DEBIT-AMT
                 MOVE TAXES TO CREDIT-AMT
                 MOVE 'Taxes cash' TO REF-DESC
                 WRITE OUT-REC
              END-IF

              IF CLEARING-FEE NOT = 0
                 MOVE 'CLEAR-EXP' TO ACCOUNT-CODE
                 MOVE CLEARING-FEE TO DEBIT-AMT
                 MOVE 0 TO CREDIT-AMT
                 MOVE 'Clearing fee' TO REF-DESC
                 WRITE OUT-REC

                 MOVE 'CASH' TO ACCOUNT-CODE
                 MOVE 0 TO DEBIT-AMT
                 MOVE CLEARING-FEE TO CREDIT-AMT
                 MOVE 'Clearing cash' TO REF-DESC
                 WRITE OUT-REC
              END-IF

           END-PERFORM
           CLOSE IN-FILE
           CLOSE OUT-FILE
           GOBACK.
