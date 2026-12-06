module Ledger
  ( Amount(..)
  , Posting(..)
  , Txn(..)
  , Diagnostic(..)
  , parseAmount
  , formatQty
  , formatAmount
  , parseJournal
  , validateJournal
  , trialBalance
  , rollupAccount
  , rollupBalances
  , renderTrialBalance
  , renderJson
  ) where

import Data.Char (isAlphaNum, isDigit, isSpace, toUpper)
import Data.List (foldl', intercalate)
import qualified Data.Map.Strict as M
import Text.Printf (printf)

data Amount = Amount
  { amtQty :: Integer
  , amtScale :: Int
  , amtCommodity :: String
  } deriving (Eq, Ord, Show)

data Posting = Posting
  { postAccount :: String
  , postAmount :: Amount
  } deriving (Eq, Show)

data Txn = Txn
  { txnLine :: Int
  , txnDate :: String
  , txnPayee :: String
  , txnPostings :: [Posting]
  } deriving (Eq, Show)

data Diagnostic = Diagnostic
  { diagLine :: Int
  , diagSeverity :: String
  , diagMessage :: String
  } deriving (Eq, Show)

type Balances = M.Map String (M.Map String (Integer, Int))

trim :: String -> String
trim = dropWhile isSpace . reverse . dropWhile isSpace . reverse

validateCommodity :: String -> Either String String
validateCommodity raw
  | null raw || length raw > 12 || not (all isAlphaNum raw) = Left ("invalid commodity: " ++ raw)
  | otherwise = Right (map toUpper raw)

parseQty :: String -> Either String (Integer, Int)
parseQty raw =
  let (sign, rest) = case raw of
        ('-':xs) -> (-1, xs)
        ('+':xs) -> (1, xs)
        _ -> (1, raw)
  in case break (== '.') rest of
       (whole, "") ->
         if not (null whole) && all isDigit whole
           then Right (sign * read whole, 0)
           else Left ("invalid amount: " ++ raw)
       (whole, '.':frac) ->
         if not (null whole) && all isDigit whole && not (null frac) && all isDigit frac
           then if length frac > 8
             then Left ("amount supports at most 8 decimal places: " ++ raw)
             else Right (sign * read (whole ++ frac), length frac)
           else Left ("invalid amount: " ++ raw)
       _ -> Left ("invalid amount: " ++ raw)

parseAmount :: String -> Either String Amount
parseAmount raw =
  case words raw of
    [commodityRaw, qtyRaw] -> do
      commodity <- validateCommodity commodityRaw
      (qty, scale) <- parseQty qtyRaw
      Right (Amount qty scale commodity)
    _ -> Left ("expected 'COMMODITY AMOUNT', got: " ++ raw)

formatQty :: Integer -> Int -> String
formatQty qty scale
  | scale <= 0 = show qty
  | otherwise =
      let sign = if qty < 0 then "-" else ""
          unit = 10 ^ scale
          absQty = abs qty
          frac = show (mod absQty unit)
      in sign ++ show (div absQty unit) ++ "." ++ replicate (scale - length frac) '0' ++ frac

formatAmount :: Amount -> String
formatAmount (Amount q s c) = c ++ " " ++ formatQty q s

combineQty :: (Integer, Int) -> (Integer, Int) -> (Integer, Int)
combineQty (q1, s1) (q2, s2) =
  let s = max s1 s2
  in (q1 * 10 ^ (s - s1) + q2 * 10 ^ (s - s2), s)

validDate :: String -> Bool
validDate s =
  case splitOn '-' s of
    [yS, mS, dS]
      | length yS == 4 && length mS == 2 && length dS == 2 && all isDigit (yS ++ mS ++ dS) ->
          let y = read yS
              m = read mS
              d = read dS
          in m >= 1 && m <= 12 && d >= 1 && d <= daysInMonth y m
    _ -> False

daysInMonth :: Int -> Int -> Int
daysInMonth y m
  | elem m [1, 3, 5, 7, 8, 10, 12] = 31
  | elem m [4, 6, 9, 11] = 30
  | m == 2 = if isLeapYear y then 29 else 28
  | otherwise = 0

isLeapYear :: Int -> Bool
isLeapYear y = mod y 400 == 0 || (mod y 4 == 0 && mod y 100 /= 0)

splitOn :: Char -> String -> [String]
splitOn _ [] = [""]
splitOn sep str =
  let (chunk, rest) = break (== sep) str
  in case rest of
       [] -> [chunk]
       (_:more) -> chunk : splitOn sep more

validAccount :: String -> Bool
validAccount acct =
  not (null acct)
    && length acct <= 80
    && all (\c -> isAlphaNum c || elem c ":_-.") acct

parsePosting :: String -> Either String Posting
parsePosting cleaned =
  case words cleaned of
    (acct:rest) ->
      if not (validAccount acct)
        then Left ("invalid account name: " ++ acct)
        else do
          amt <- parseAmount (unwords rest)
          Right (Posting acct amt)
    [] -> Left "empty posting line"

parseHeader :: String -> Either String (String, String)
parseHeader cleaned =
  case words cleaned of
    [] -> Left "empty transaction header"
    [date] -> Left ("transaction header needs a payee after " ++ date)
    (date:rest) ->
      if validDate date
        then Right (date, unwords rest)
        else Left ("invalid transaction date: " ++ date)

stripLine :: String -> String
stripLine raw =
  let body = takeWhile (/= ';') raw
      t = trim body
  in if not (null t) && head t == '#' then "" else body

isIndented :: String -> Bool
isIndented raw = not (null raw) && isSpace (head raw)

parseJournal :: String -> ([Txn], [Diagnostic])
parseJournal content = go (zip [1..] (lines content)) Nothing [] []
  where
    go [] pending txns diags =
      let (txns', diags', _) = flush pending txns diags
      in (reverse txns', reverse diags')
    go ((ln, raw):rest) pending txns diags
      | null cleaned =
          let (txns', diags', _) = flush pending txns diags
          in go rest Nothing txns' diags'
      | isIndented raw =
          case pending of
            Nothing -> go rest Nothing txns (Diagnostic ln "error" "posting without a transaction header" : diags)
            Just (start, date, payee, ps) ->
              case parsePosting cleaned of
                Right p -> go rest (Just (start, date, payee, p : ps)) txns diags
                Left msg -> go rest pending txns (Diagnostic ln "error" msg : diags)
      | otherwise =
          let (txns', diags', _) = flush pending txns diags
          in case parseHeader cleaned of
               Left msg -> go rest Nothing txns' (Diagnostic ln "error" msg : diags')
               Right (date, payee) -> go rest (Just (ln, date, payee, [])) txns' diags'
      where
        cleaned = trim (stripLine raw)
    flush Nothing txns diags = (txns, diags, Nothing)
    flush (Just (start, date, payee, ps)) txns diags =
      (Txn start date payee (reverse ps) : txns, diags, Nothing)

validateJournal :: [Txn] -> [Diagnostic]
validateJournal = concatMap checkTxn
  where
    checkTxn (Txn ln _ _ ps) =
      let sums = foldl' addOne M.empty ps
          addOne m (Posting _ (Amount q s c)) = M.insertWith combineQty c (q, s) m
          legErr = [Diagnostic ln "error" "transaction needs at least two postings" | length ps < 2]
          balErr =
            [ Diagnostic ln "error" ("unbalanced " ++ c ++ " leg: " ++ formatQty q s)
            | (c, (q, s)) <- M.toList sums
            , q /= 0
            ]
          zeroWarn =
            [ Diagnostic ln "warning" ("zero amount posting on " ++ postAccount p)
            | p <- ps
            , amtQty (postAmount p) == 0
            ]
          mixedWarn =
            [ Diagnostic ln "warning" "mixed commodities: each commodity must balance on its own"
            | M.size sums > 1
            ]
      in legErr ++ balErr ++ zeroWarn ++ mixedWarn

trialBalance :: [Txn] -> Balances
trialBalance = foldl' addTxn M.empty
  where
    addTxn acc (Txn _ _ _ ps) = foldl' addPost acc ps
    addPost acc (Posting acct (Amount q s c)) =
      M.insertWith (M.unionWith combineQty) acct (M.singleton c (q, s)) acc

rollupAccount :: Int -> String -> String
rollupAccount depth acct
  | depth <= 0 = acct
  | otherwise = intercalate ":" (take depth (splitOn ':' acct))

rollupBalances :: Int -> Balances -> Balances
rollupBalances depth bal
  | depth <= 0 = bal
  | otherwise = M.foldlWithKey' addAccount M.empty bal
  where
    addAccount acc acct cs =
      M.insertWith (M.unionWith combineQty) (rollupAccount depth acct) cs acc

renderTrialBalance :: Int -> Balances -> String
renderTrialBalance depth bal =
  let rolled = rollupBalances depth bal
      rows =
        [ (acct, formatAmount (Amount q s c))
        | (acct, cs) <- M.toList rolled
        , (c, (q, s)) <- M.toList cs
        ]
      width = maximum (0 : map (length . fst) rows)
      title = if depth > 0 then "Trial balance (rollup depth " ++ show depth ++ ")" else "Trial balance"
      body = [ acct ++ replicate (width - length acct) ' ' ++ "  " ++ amt | (acct, amt) <- rows ]
  in if null rows
       then title ++ "\n  (no postings)\n"
       else unlines (title : body) ++ show (length rows) ++ " account line(s)\n"

jsonString :: String -> String
jsonString s = "\"" ++ concatMap esc s ++ "\""
  where
    esc '"' = "\\\""
    esc '\\' = "\\\\"
    esc '\n' = "\\n"
    esc '\r' = "\\r"
    esc '\t' = "\\t"
    esc c
      | fromEnum c < 32 = printf "\\u%04x" (fromEnum c)
      | otherwise = [c]

renderJson :: Int -> [Txn] -> [(String, Diagnostic)] -> Balances -> String
renderJson depth txns diags bal =
  let rolled = rollupBalances depth bal
      ok = not (any (\(_, d) -> diagSeverity d == "error") diags)
      diagObjs =
        [ "    {\"file\":" ++ jsonString fp
            ++ ",\"line\":" ++ show (diagLine d)
            ++ ",\"severity\":" ++ jsonString (diagSeverity d)
            ++ ",\"message\":" ++ jsonString (diagMessage d) ++ "}"
        | (fp, d) <- diags
        ]
      balObjs =
        [ "    {\"account\":" ++ jsonString acct
            ++ ",\"commodity\":" ++ jsonString c
            ++ ",\"amount\":" ++ jsonString (formatQty q s) ++ "}"
        | (acct, cs) <- M.toList rolled
        , (c, (q, s)) <- M.toList cs
        ]
      section name items =
        "  " ++ jsonString name ++ ": ["
          ++ (if null items then "" else "\n" ++ intercalate ",\n" items ++ "\n  ")
          ++ "]"
  in "{\n  \"ok\": " ++ (if ok then "true" else "false") ++ ",\n"
       ++ "  \"transactions\": " ++ show (length txns) ++ ",\n"
       ++ section "diagnostics" diagObjs ++ ",\n"
       ++ section "balances" balObjs ++ "\n}"
