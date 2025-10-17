IDENTIFICATION DIVISION.
       PROGRAM-ID. SORT-VALIDATED.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Prepare for linear netting scans by grouping records by
       *>   (ACCOUNT-ID, SYMBOL, TRADE-DATE).

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "VALIDATED.DAT".
           SELECT OUT-FILE ASSIGN TO "SORTED-VALID.DAT".
           SELECT SORTFILE ASSIGN TO "SORTWORK1.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC.
       COPY "VALIDATED-TRADE.CPY".

       SD  SORTFILE.
       01  SORT-REC.
           05  S-ACCOUNT-ID          PIC X(12).
           05  S-SYMBOL              PIC X(12).
           05  S-TRADE-DATE          PIC X(8).
           05  S-BODY                PIC X(256).

       FD  OUT-FILE.
       01  OUT-REC.
       COPY "VALIDATED-TRADE.CPY".

       PROCEDURE DIVISION.
       MAIN.
           SORT SORTFILE
                ON ASCENDING KEY S-ACCOUNT-ID S-SYMBOL S-TRADE-DATE
                INPUT PROCEDURE IS LOAD-IN
                OUTPUT PROCEDURE IS RETURN-OUT
           GOBACK.

       LOAD-IN.
           OPEN INPUT IN-FILE
           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END EXIT PERFORM END-READ
              MOVE ACCOUNT-ID   TO S-ACCOUNT-ID
              MOVE SYMBOL       TO S-SYMBOL
              MOVE TRADE-DATE   TO S-TRADE-DATE
              MOVE IN-REC       TO S-BODY
              RELEASE SORT-REC
           END-PERFORM
           CLOSE IN-FILE.

       RETURN-OUT.
           OPEN OUTPUT OUT-FILE
           PERFORM UNTIL 1 = 0
              RETURN SORTFILE AT END EXIT PERFORM END-RETURN
              MOVE S-BODY TO OUT-REC
              WRITE OUT-REC
           END-PERFORM
           CLOSE OUT-FILE.
