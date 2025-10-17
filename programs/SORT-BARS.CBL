IDENTIFICATION DIVISION.
       PROGRAM-ID. SORT-BARS.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Ensure BARS.DAT is sorted by (SYMBOL, BAR-DATE, BAR-MINUTE) for downstream merges.

      * Optional utility if BUILD-BARS output isn't already sorted.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "BARS.DAT".
           SELECT OUT-FILE ASSIGN TO "BARS-SORTED.DAT".
           SELECT SORTFILE ASSIGN TO "SORTWORK3.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-BAR.
       COPY "BAR.CPY".

       SD  SORTFILE.
       01  SREC.
           05  S-SYMBOL      PIC X(12).
           05  S-DATE        PIC X(8).
           05  S-MIN         PIC X(4).
           05  S-BODY        PIC X(128).

       FD  OUT-FILE.
       01  OUT-BAR.
       COPY "BAR.CPY".

       PROCEDURE DIVISION.
       MAIN.
           SORT SORTFILE
               ON ASCENDING KEY S-SYMBOL S-DATE S-MIN
               INPUT PROCEDURE IS LOAD-IN
               OUTPUT PROCEDURE IS RETURN-OUT
           GOBACK.

       LOAD-IN.
           OPEN INPUT IN-FILE
           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END EXIT PERFORM END-READ
              MOVE SYMBOL    TO S-SYMBOL
              MOVE BAR-DATE  TO S-DATE
              MOVE BAR-MINUTE TO S-MIN
              MOVE IN-BAR    TO S-BODY
              RELEASE SREC
           END-PERFORM
           CLOSE IN-FILE.

       RETURN-OUT.
           OPEN OUTPUT OUT-FILE
           PERFORM UNTIL 1 = 0
              RETURN SORTFILE AT END EXIT PERFORM END-RETURN
              MOVE S-BODY TO OUT-BAR
              WRITE OUT-BAR
           END-PERFORM
           CLOSE OUT-FILE.
