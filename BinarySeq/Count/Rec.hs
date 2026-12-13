module BinarySeq.Count.Rec (countRec) where

-- Tanımdaki özyineleme: a(n) = a(n-1) + a(n-2). Alt problemler tekrar hesaplandığı için O(phi^n).
countRec :: Int -> Integer
countRec n
  | n < 0     = 0
  | n == 0    = 1
  | n == 1    = 2
  | otherwise = countRec (n - 1) + countRec (n - 2)
