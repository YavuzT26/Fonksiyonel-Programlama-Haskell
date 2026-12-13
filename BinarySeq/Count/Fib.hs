module BinarySeq.Count.Fib (fibs, countFib) where

-- Tembel sonsuz Fibonacci listesi: 0,1,1,2,3,5,8,...
fibs :: [Integer]
fibs = 0 : 1 : zipWith (+) fibs (drop 1 fibs)

-- a(n) = F(n+2)
countFib :: Int -> Integer
countFib n
  | n < 0     = 0
  | otherwise = fibs !! (n + 2)
