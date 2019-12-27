module Ledger
  ( Amount(..)
  , parseAmount
  , formatQty
  , formatAmount
  ) where

import Data.Char (isAlphaNum, isDigit, toUpper)

data Amount = Amount
  { amtQty :: Integer
  , amtScale :: Int
  , amtCommodity :: String
  } deriving (Eq, Ord, Show)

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
           then Right (sign * read (whole ++ frac), length frac)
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
