IDENTIFICATION DIVISION.
       PROGRAM-ID. BUILD-BARS.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Build per-symbol per-minute bars (OHLCV, VWAP) from quotes/ticks.
       *> Assumptions:
       *>   - QUOTES.DAT is roughly ordered by (SYMBOL, QUOTE-DATE, QUOTE-TIME).
       *>   - BAR minute key is QUOTE-TIME(1:4) = HHMM.
       *> Business Meaning:
       *>   - Bars summarize intraday market activity for reporting and joins (e.g., slippage).

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "QUOTES.DAT".
           SELECT OUT-FILE ASSIGN TO "BARS.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  Q-REC.
       COPY "QUOTE.CPY".

       FD  OUT-FILE.
       01  B-REC.
       COPY "BAR.CPY".

       WORKING-STORAGE SECTION.
       01  WS-SYM           PIC X(12).
       01  WS-DATE          PIC X(8).
       01  WS-MIN           PIC X(4).
       01  WS-FIRST         PIC X VALUE 'Y'.
       01  WS-VOL           PIC 9(12) VALUE 0.
       01  WS-VWAP-N        PIC S9(15)V99 COMP-3 VALUE 0.
       01  WS-LAST          PIC S9(7)V9999 COMP-3.

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IN-FILE
           OPEN OUTPUT OUT-FILE
           MOVE 'Y' TO WS-FIRST
           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END
                 PERFORM FLUSH-BAR
                 EXIT PERFORM
              END-READ

              IF WS-FIRST = 'Y'
                 PERFORM INIT-BAR
                 MOVE 'N' TO WS-FIRST
              END-IF

              IF SYMBOL NOT = WS-SYM
                 PERFORM FLUSH-BAR
                 PERFORM INIT-BAR
              ELSE
                 IF QUOTE-DATE NOT = WS-DATE OR QUOTE-TIME (1:4) NOT = WS-MIN
                    PERFORM FLUSH-BAR
                    PERFORM INIT-BAR
                 END-IF
              END-IF

              *> Update OHLCV & VWAP accumulators
              MOVE LAST TO WS-LAST
              IF OPEN = 0 MOVE LAST TO OPEN END-IF
              IF LAST > HIGH MOVE LAST TO HIGH END-IF
              IF LAST < LOW  MOVE LAST TO LOW  END-IF
              MOVE LAST TO CLOSE
              ADD SIZE TO WS-VOL
              COMPUTE WS-VWAP-N = WS-VWAP-N + (LAST * SIZE)
           END-PERFORM

           CLOSE IN-FILE
           CLOSE OUT-FILE
           GOBACK.

       INIT-BAR.
           MOVE SYMBOL              TO WS-SYM
           MOVE QUOTE-DATE          TO WS-DATE
           MOVE QUOTE-TIME (1:4)    TO WS-MIN
           MOVE SYMBOL              TO SYMBOL OF B-REC
           MOVE QUOTE-DATE          TO BAR-DATE
           MOVE QUOTE-TIME (1:4)    TO BAR-MINUTE
           MOVE 0 TO OPEN HIGH LOW CLOSE VWAP VOLUME
           MOVE 0 TO WS-VOL
           MOVE 0 TO WS-VWAP-N.

       FLUSH-BAR.
           IF WS-FIRST = 'Y' EXIT PARAGRAPH END-IF
           IF WS-VOL > 0
              MOVE WS-VOL TO VOLUME
              COMPUTE VWAP = WS-VWAP-N / VOLUME
           END-IF
           WRITE B-REC
           MOVE 'Y' TO WS-FIRST.
