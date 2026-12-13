module BinarySeq.Count.Binomial (countBinomial) where

-- k tane 1 içeren geçerli dizi sayısı C(n-k+1, k)'dır: n-k tane 0 arasında
-- n-k+1 boşluk oluşur ve k tanesine en fazla birer 1 konabilir.
--   a(n) = sum_{k=0}^{floor((n+1)/2)} C(n-k+1, k)
countBinomial :: Int -> Integer
countBinomial n
  | n < 0     = 0
  | otherwise = sum [ choose (m - k + 1) k | k <- [0 .. (m + 1) `div` 2] ]
  where
    m = toInteger n

choose :: Integer -> Integer -> Integer
choose a b
  | b < 0 || b > a = 0
  | otherwise      = product [a - b + 1 .. a] `div` product [1 .. b]
