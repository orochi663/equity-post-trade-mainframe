IDENTIFICATION DIVISION.
       PROGRAM-ID. WINDOW-STATS.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Compute rolling 5-minute mean and standard deviation of CLOSE per symbol.
       *> Assumptions:
       *>   - BARS.DAT is sorted/grouped by (SYMBOL, BAR-DATE, BAR-MINUTE).
       *> Output:
       *>   WINDOW-STATS.DAT with the same keys and fields MEAN5, STD5.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "BARS.DAT".
           SELECT OUT-FILE ASSIGN TO "WINDOW-STATS.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-BAR.
       COPY "BAR.CPY".

       FD  OUT-FILE.
       01  OUT-REC.
           05  SYMBOL          PIC X(12).
           05  BAR-DATE        PIC X(8).
           05  BAR-MINUTE      PIC X(4).
           05  CLOSE           PIC S9(7)V9999 COMP-3.
           05  MEAN5           PIC S9(7)V9999 COMP-3.
           05  STD5            PIC S9(7)V9999 COMP-3.

       WORKING-STORAGE SECTION.
       01  WS-SYM           PIC X(12).
       01  WS-SUM           COMP-2 VALUE 0.
       01  WS-SUMSQ         COMP-2 VALUE 0.
       01  WS-CNT           PIC 9 VALUE 0.
       01  BUF              OCCURS 5 TIMES.
           05  BUF-VAL      COMP-2.
       01  IDX              PIC 9 VALUE 1.

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IN-FILE
           OPEN OUTPUT OUT-FILE
           MOVE SPACES TO WS-SYM
           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END EXIT PERFORM END-READ

              IF SYMBOL NOT = WS-SYM
                 PERFORM RESET-WINDOW
                 MOVE SYMBOL TO WS-SYM
              END-IF

              *> Push new CLOSE into ring buffer
              IF WS-CNT < 5
                 ADD 1 TO WS-CNT
              ELSE
                 *> Remove oldest
                 COMPUTE WS-SUM   = WS-SUM   - BUF-VAL (IDX)
                 COMPUTE WS-SUMSQ = WS-SUMSQ - (BUF-VAL (IDX) * BUF-VAL (IDX))
              END-IF

              MOVE CLOSE TO BUF-VAL (IDX)
              COMPUTE WS-SUM   = WS-SUM   + CLOSE
              COMPUTE WS-SUMSQ = WS-SUMSQ + (CLOSE * CLOSE)

              ADD 1 TO IDX
              IF IDX > 5 MOVE 1 TO IDX END-IF

              *> Emit stats
              MOVE SYMBOL     TO SYMBOL OF OUT-REC
              MOVE BAR-DATE   TO BAR-DATE OF OUT-REC
              MOVE BAR-MINUTE TO BAR-MINUTE OF OUT-REC
              MOVE CLOSE      TO CLOSE OF OUT-REC

              IF WS-CNT > 0
                 COMPUTE MEAN5 = WS-SUM / WS-CNT
                 COMPUTE STD5  = FUNCTION SQRT( (WS-SUMSQ / WS-CNT) - (MEAN5 * MEAN5) )
              ELSE
                 MOVE 0 TO MEAN5 STD5
              END-IF

              WRITE OUT-REC
           END-PERFORM
           CLOSE IN-FILE
           CLOSE OUT-FILE
           GOBACK.

       RESET-WINDOW.
           MOVE 0 TO WS-SUM WS-SUMSQ
           MOVE 0 TO WS-CNT
           MOVE 1 TO IDX
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 5
              MOVE 0 TO BUF-VAL (IDX)
           END-PERFORM
           MOVE 1 TO IDX.
