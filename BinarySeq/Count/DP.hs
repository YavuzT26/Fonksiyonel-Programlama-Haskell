module BinarySeq.Count.DP (countDP) where

import Data.List (foldl')

-- Dinamik programlama. Durum (e0, e1): 0 ile biten ve 1 ile biten geçerli dizi sayısı.
--   yeni e0 = e0 + e1   (sona 0 her zaman eklenebilir)
--   yeni e1 = e0        (sona 1 yalnızca 0'dan sonra eklenebilir)
-- Boş dizi "0 ile bitiyor" sayılır, başlangıç (1, 0). Zaman O(n), bellek O(1).
countDP :: Int -> Integer
countDP n
  | n < 0     = 0
  | otherwise = uncurry (+) (foldl' step (1, 0) [1 .. n])
  where
    step (e0, e1) _ =
      let a = e0 + e1
      in  a `seq` (a, e0)
