IDENTIFICATION DIVISION.
       PROGRAM-ID. SORT-TRADES-MINUTE.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Sort trades by (SYMBOL, TRADE-DATE, TRADE-MINUTE) for merge-join with bars.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "VALIDATED.DAT".
           SELECT OUT-FILE ASSIGN TO "TRADES-BY-MINUTE.DAT".
           SELECT SORTFILE ASSIGN TO "SORTWORK2.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC.
       COPY "VALIDATED-TRADE.CPY".

       SD  SORTFILE.
       01  SORT-REC.
           05  S-SYMBOL              PIC X(12).
           05  S-TRADE-DATE          PIC X(8).
           05  S-TRADE-MINUTE        PIC X(4).
           05  S-BODY                PIC X(256).

       FD  OUT-FILE.
       01  OUT-REC.
       COPY "VALIDATED-TRADE.CPY".

       WORKING-STORAGE SECTION.
       01  WS-MINUTE                 PIC X(4).  *> HHMM

       PROCEDURE DIVISION.
       MAIN.
           SORT SORTFILE
                ON ASCENDING KEY S-SYMBOL S-TRADE-DATE S-TRADE-MINUTE
                INPUT PROCEDURE IS LOAD-IN
                OUTPUT PROCEDURE IS RETURN-OUT
           GOBACK.

       LOAD-IN.
           OPEN INPUT IN-FILE
           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END EXIT PERFORM END-READ
              MOVE SYMBOL      TO S-SYMBOL
              MOVE TRADE-DATE  TO S-TRADE-DATE
              MOVE TRADE-TIME (1:4) TO WS-MINUTE
              MOVE WS-MINUTE   TO S-TRADE-MINUTE
              MOVE IN-REC      TO S-BODY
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
