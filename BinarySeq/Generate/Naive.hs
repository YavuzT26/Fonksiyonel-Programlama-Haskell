module BinarySeq.Generate.Naive (generateNaive) where

import Control.Monad (replicateM)
import BinarySeq.Types

-- Çözüm 1: bütün 2^n diziyi üretip geçersizleri süzer. Zaman O(n * 2^n).
-- En kolay doğrulanan yöntemdir; diğerleri için referans olarak kullanılır.
generateNaive :: Int -> [BinSeq]
generateNaive n
  | n < 0     = []
  | otherwise = filter isValid (replicateM n [O, I])
