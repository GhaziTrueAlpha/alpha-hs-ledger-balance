module Main where

import Control.Monad (unless)
import Data.List (isInfixOf)
import Ledger
import qualified Data.Map.Strict as M
import System.Exit (exitFailure)

assertEq :: (Eq a, Show a) => String -> a -> a -> IO ()
assertEq label expected actual =
  unless (expected == actual) $ do
    putStrLn ("FAIL " ++ label ++ ": expected " ++ show expected ++ ", got " ++ show actual)
    exitFailure

assertLeft :: Show a => String -> Either String a -> IO ()
assertLeft label value =
  case value of
    Left _ -> pure ()
    Right x -> do
      putStrLn ("FAIL " ++ label ++ ": expected Left, got " ++ show x)
      exitFailure

main :: IO ()
main = do
  assertEq "parseAmount decimal" (Right (Amount 12050 2 "USD")) (parseAmount "usd 120.50")
  assertEq "parseAmount negative" (Right (Amount (-5) 2 "USD")) (parseAmount "USD -0.05")
  assertEq "formatAmount" "USD -0.05" (formatAmount (Amount (-5) 2 "USD"))
  assertLeft "rejects empty fraction" (parseAmount "USD 12.")
  assertLeft "rejects more than 8 decimals" (parseAmount "USD 1.123456789")
  assertLeft "rejects bad commodity" (parseAmount "US$ 12.00")

  let clean = "2026-02-28 Coffee\n  Expenses:Food  USD 4.50\n  Assets:Cash  USD -4.50\n"
      (txns, parseDiags) = parseJournal clean
  assertEq "clean txn count" 1 (length txns)
  assertEq "clean parse diagnostics" 0 (length parseDiags)
  assertEq "clean validates" [] (validateJournal txns)

  let invalidMonth = "2026-13-01 Bad month\n  Assets:Cash  USD 10\n  Income:Pay  USD -10\n"
  assertEq "invalid month rejected" 0 (length (fst (parseJournal invalidMonth)))

  let leapBad = "2025-02-29 Not a leap year\n  Assets:Cash  USD 10\n  Income:Pay  USD -10\n"
  assertEq "leap day rejected" 0 (length (fst (parseJournal leapBad)))
  let leapOk = "2024-02-29 Leap day\n  Assets:Cash  USD 10\n  Income:Pay  USD -10\n"
  assertEq "leap day accepted" 1 (length (fst (parseJournal leapOk)))
  let aprilBad = "2026-04-31 Too long\n  Assets:Cash  USD 10\n  Income:Pay  USD -10\n"
  assertEq "april 31 rejected" 0 (length (fst (parseJournal aprilBad)))

  let bad = "2026-01-02 Drift\n  Assets:Cash  USD 10\n  Income:Pay  USD -9\n"
      (badTxns, _) = parseJournal bad
      badDiags = validateJournal badTxns
  assertEq "unbalanced detected" 1 (length [d | d <- badDiags, diagSeverity d == "error"])

  let mixed = unlines
        [ "2026-01-04 FX"
        , "  Assets:USD  USD 10"
        , "  Assets:EUR  EUR -10"
        , "  Equity:Opening  USD -10"
        , "  Equity:Opening  EUR 10"
        ]
      (mixedTxns, _) = parseJournal mixed
      mixedDiags = validateJournal mixedTxns
  assertEq "mixed commodity warning" 1 (length [d | d <- mixedDiags, diagSeverity d == "warning"])
  assertEq "mixed commodity balanced" 0 (length [d | d <- mixedDiags, diagSeverity d == "error"])

  let sample = unlines
        [ "2026-01-01 Opening"
        , "  Assets:Bank:Checking  USD 100.00"
        , "  Equity:Opening  USD -100.00"
        , "2026-01-02 Supplies"
        , "  Expenses:Office  USD 12.25"
        , "  Assets:Bank:Checking  USD -12.25"
        ]
      (sampleTxns, _) = parseJournal sample
      rolled = rollupBalances 2 (trialBalance sampleTxns)
  assertEq "rollupAccount" "Assets:Bank" (rollupAccount 2 "Assets:Bank:Checking")
  assertEq "rollup adds sibling balances" (Just (8775, 2)) (M.lookup "Assets:Bank" rolled >>= M.lookup "USD")

  let (_, quoteDiags) = parseJournal "2026-01-03 Broken\n  Assets:Cash  USD \"12\"\n"
      report = renderJson 0 [] [("x.ledger", head quoteDiags)] M.empty
  assertEq "json escapes quotes" True ("invalid amount: \\\"12\\\"" isInfixOf report)
  assertEq "json labels file" True ("\"file\":\"x.ledger\"" isInfixOf report)
  assertEq "json marks not ok" True ("\"ok\": false" isInfixOf report)
  putStrLn "Spec: all assertions passed"
