IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN-POST-TRADE.
       AUTHOR. MAINFRAME-DEMO.
       *> Purpose:
       *>   Full orchestrator for the retail equity batch, including:
       *>   - Trade validation and sorting
       *>   - Netting, clearing, and GL posting
       *>   - Market bars, rolling stats, and slippage quantiles

       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "STEP 1: Validation"
           CALL 'VALIDATE-TRADES'

           DISPLAY "STEP 1a: Sort for netting"
           CALL 'SORT-VALIDATED'

           DISPLAY "STEP 1b: Sort trades by minute for slippage"
           CALL 'SORT-TRADES-MINUTE'

           DISPLAY "STEP 2: Aggregation/Netting"
           CALL 'NET-AGGREGATE'

           DISPLAY "STEP 3: Clearing obligations"
           CALL 'CLEARING'

           DISPLAY "STEP 4: GL Posting"
           CALL 'POST-GL'

           DISPLAY "STEP 5: Build per-minute bars from quotes"
           CALL 'BUILD-BARS'

           DISPLAY "STEP 5a: Ensure bars are sorted"
           CALL 'SORT-BARS'

           DISPLAY "STEP 6: Rolling window stats (5-min)"
           CALL 'WINDOW-STATS'

           DISPLAY "STEP 7: Compute slippage vs minute bars"
           CALL 'COMPUTE-SLIPPAGE'

           DISPLAY "STEP 8: Quantiles (P50/P95/P99) per account/symbol/day"
           CALL 'QUANTILES'

           DISPLAY "DONE."
           GOBACK.
