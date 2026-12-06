module Main where

import Control.Exception (IOException, try)
import Data.Char (isDigit)
import Data.List (isPrefixOf)
import Ledger
import System.Environment (getArgs)
import System.Exit (ExitCode(..), exitWith)
import System.IO (hPutStrLn, stderr)

data Options = Options
  { optFiles :: [FilePath]
  , optJson :: Bool
  , optStrict :: Bool
  , optDepth :: Int
  , optHelp :: Bool
  } deriving (Eq, Show)

defaultOptions :: Options
defaultOptions = Options [] False False 0 False

usage :: String
usage = unlines
  [ "ledger-audit - validate plain-text double-entry journals"
  , ""
  , "Usage: runghc src/Main.hs [OPTIONS] FILE..."
  , ""
  , "Options:"
  , "  --json          emit a machine-readable JSON report"
  , "  --strict        fail when warnings are present (zero postings, mixed commodities)"
  , "  --depth N       roll accounts up to N colon-separated segments (1-9)"
  , "  --help          show this help"
  , ""
  , "Input format: a header line 'YYYY-MM-DD Payee' followed by indented postings"
  , "of the form 'Account  COMMODITY AMOUNT'. Lines starting with ';' or '#' are"
  , "comments; inline ';' comments are ignored. The commodity is uppercased."
  , ""
  , "Exit codes: 0 clean, 1 validation or strict warning failure, 2 usage or I/O error"
  ]

parseDepth :: String -> Either String Int
parseDepth raw
  | null raw || length raw > 2 || not (all isDigit raw) =
      Left "--depth expects an integer between 1 and 9"
  | otherwise =
      let n = read raw
      in if n >= 1 && n <= 9
           then Right n
           else Left "--depth expects an integer between 1 and 9"

parseArgs :: [String] -> Either String Options
parseArgs = go defaultOptions
  where
    go opts [] =
      if optHelp opts
        then Right opts
        else if null (optFiles opts)
          then Left "no journal files supplied"
          else Right opts
    go opts ("--help":rest) = go opts { optHelp = True } rest
    go opts ("--json":rest) = go opts { optJson = True } rest
    go opts ("--strict":rest) = go opts { optStrict = True } rest
    go opts ("--depth":[]) = Left "--depth requires a value"
    go opts ("--depth":v:rest) =
      case parseDepth v of
        Left err -> Left err
        Right d -> go opts { optDepth = d } rest
    go opts (arg:rest)
      | "--depth=" isPrefixOf arg =
          case parseDepth (drop 8 arg) of
            Left err -> Left err
            Right d -> go opts { optDepth = d } rest
      | "-" isPrefixOf arg = Left ("unknown option: " ++ arg)
      | otherwise = go opts { optFiles = optFiles opts ++ [arg] } rest

readJournalFile :: FilePath -> IO (Either String String)
readJournalFile path = do
  result <- try (readFile path) :: IO (Either IOException String)
  pure $ case result of
    Left err -> Left ("cannot read " ++ path ++ ": " ++ show err)
    Right txt -> Right txt

main :: IO ()
main = do
  args <- getArgs
  case parseArgs args of
    Left err -> do
      hPutStrLn stderr ("error: " ++ err)
      hPutStrLn stderr usage
      exitWith (ExitFailure 2)
    Right opts
      | optHelp opts -> putStr usage
      | otherwise -> do
          loaded <- mapM (\fp -> fmap ((,) fp) (readJournalFile fp)) (optFiles opts)
          case sequence loaded of
            Left err -> do
              hPutStrLn stderr ("error: " ++ err)
              exitWith (ExitFailure 2)
            Right files -> run opts files

run :: Options -> [(FilePath, String)] -> IO ()
run opts files = do
  let results =
        [ (fp, ts, ds ++ validateJournal ts)
        | (fp, txt) <- files
        , let (ts, ds) = parseJournal txt
        ]
      txns = concatMap (\(_, ts, _) -> ts) results
      diagsWithFile = [ (fp, d) | (fp, _, ds) <- results, d <- ds ]
      bal = trialBalance txns
      hasErrors = any (\(_, d) -> diagSeverity d == "error") diagsWithFile
      hasWarnings = any (\(_, d) -> diagSeverity d == "warning") diagsWithFile
      failed = hasErrors || (optStrict opts && hasWarnings)
  if optJson opts
    then putStrLn (renderJson (optDepth opts) txns diagsWithFile bal)
    else do
      mapM_
        (\(fp, d) ->
          putStrLn (fp ++ ":" ++ show (diagLine d) ++ ": " ++ diagSeverity d ++ ": " ++ diagMessage d))
        diagsWithFile
      if null diagsWithFile then pure () else putStrLn ""
      putStr (renderTrialBalance (optDepth opts) bal)
      if optStrict opts && hasWarnings && not hasErrors
        then putStrLn "strict mode: warnings treated as failures"
        else pure ()
  if failed then exitWith (ExitFailure 1) else pure ()
