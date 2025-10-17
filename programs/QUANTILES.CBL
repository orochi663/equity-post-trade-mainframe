IDENTIFICATION DIVISION.
       PROGRAM-ID. QUANTILES.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Compute P50/P95/P99 per (ACCOUNT, SYMBOL, TRADE-DATE) for slippage (in bps)
       *>   using a fixed-bin histogram over range [-1000, +1000] bps.
       *> Notes:
       *>   - 201 bins => each bin ≈ 10 bps if range is [-1000, +1000].
       *>   - Adjust BIN-LOW/BIN-HIGH as needed for your data.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO "SLIPPAGE.DAT".
           SELECT OUT-FILE ASSIGN TO "QUANTILES.DAT".

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC.
       COPY "SLIPPAGE.CPY".

       FD  OUT-FILE.
       01  OUT-REC.
       COPY "QUANTILE.CPY".

       WORKING-STORAGE SECTION.
       01  WS-KEY.
           05  WS-ACCOUNT-ID            PIC X(12).
           05  WS-SYMBOL                PIC X(12).
           05  WS-DATE                  PIC X(8).

       01  BIN-COUNT                    PIC 9(4) VALUE 201.
       01  BIN-LOW                      PIC S9(5)V9(2) COMP-3 VALUE -1000.00.
       01  BIN-HIGH                     PIC S9(5)V9(2) COMP-3 VALUE +1000.00.
       01  BIN-WIDTH                    COMP-2.
       01  BINS OCCURS 201 TIMES.
           05  BIN-CNT                  PIC 9(9).

       01  TOTAL-SAMPLES                PIC 9(9) VALUE 0.
       01  I                            PIC 9(4).

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IN-FILE
           OPEN OUTPUT OUT-FILE
           PERFORM INIT-GROUP

           COMPUTE BIN-WIDTH = (BIN-HIGH - BIN-LOW) / (BIN-COUNT - 1)

           PERFORM UNTIL 1 = 0
              READ IN-FILE AT END
                 PERFORM FLUSH-GROUP
                 EXIT PERFORM
              END-READ
              IF ACCOUNT-ID NOT = WS-ACCOUNT-ID
                 OR SYMBOL NOT = WS-SYMBOL
                 OR TRADE-DATE NOT = WS-DATE
                 PERFORM FLUSH-GROUP
                 PERFORM INIT-GROUP
              END-IF
              PERFORM ACCUMULATE
           END-PERFORM

           CLOSE IN-FILE
           CLOSE OUT-FILE
           GOBACK.

       INIT-GROUP.
           MOVE ACCOUNT-ID TO WS-ACCOUNT-ID
           MOVE SYMBOL     TO WS-SYMBOL
           MOVE TRADE-DATE TO WS-DATE
           MOVE 0 TO TOTAL-SAMPLES
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > BIN-COUNT
              MOVE 0 TO BIN-CNT (I)
           END-PERFORM.

       ACCUMULATE.
           ADD 1 TO TOTAL-SAMPLES
           *> Compute bin index = floor((value - low) / width) + 1
           DECLARE IDX BINARY-LONG.
           COMPUTE IDX = FUNCTION INTEGER( (SLIPPAGE-BPS - BIN-LOW) / BIN-WIDTH ) + 1
           IF IDX < 1 MOVE 1 TO IDX END-IF
           IF IDX > BIN-COUNT MOVE BIN-COUNT TO IDX END-IF
           ADD 1 TO BIN-CNT (IDX).

       FLUSH-GROUP.
           IF TOTAL-SAMPLES = 0 EXIT PARAGRAPH END-IF
           MOVE WS-ACCOUNT-ID TO ACCOUNT-ID OF OUT-REC
           MOVE WS-SYMBOL     TO SYMBOL OF OUT-REC
           MOVE WS-DATE       TO TRADE-DATE OF OUT-REC
           MOVE TOTAL-SAMPLES TO SAMPLE-COUNT OF OUT-REC

           PERFORM COMPUTE-PERCENTILES
           WRITE OUT-REC.

       COMPUTE-PERCENTILES.
           DECLARE CUM PIC 9(9) VALUE 0.
           DECLARE P50T PIC 9(9).
           DECLARE P95T PIC 9(9).
           DECLARE P99T PIC 9(9).
           COMPUTE P50T = FUNCTION INTEGER(TOTAL-SAMPLES * 0.50 + 0.5)
           COMPUTE P95T = FUNCTION INTEGER(TOTAL-SAMPLES * 0.95 + 0.5)
           COMPUTE P99T = FUNCTION INTEGER(TOTAL-SAMPLES * 0.99 + 0.5)

           DECLARE P50V COMP-2 VALUE 0.
           DECLARE P95V COMP-2 VALUE 0.
           DECLARE P99V COMP-2 VALUE 0.

           MOVE 0 TO CUM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > BIN-COUNT
              ADD BIN-CNT (I) TO CUM
              IF CUM >= P50T AND P50V = 0
                 COMPUTE P50V = BIN-LOW + (I - 1) * BIN-WIDTH
              END-IF
              IF CUM >= P95T AND P95V = 0
                 COMPUTE P95V = BIN-LOW + (I - 1) * BIN-WIDTH
              END-IF
              IF CUM >= P99T AND P99V = 0
                 COMPUTE P99V = BIN-LOW + (I - 1) * BIN-WIDTH
              END-IF
           END-PERFORM

           MOVE P50V TO P50-BPS
           MOVE P95V TO P95-BPS
           MOVE P99V TO P99-BPS.
