module BinarySeq.Generate.Rec (generateRec) where

import BinarySeq.Types

-- Çözüm 2: geçerli dizi ya "0" ya da "10" ile başlar.
--   "0..."  : kalan n-1 bit herhangi bir geçerli dizidir
--   "10..." : kalan n-2 bit herhangi bir geçerli dizidir
-- İki durum ayrık olduğundan aynı dizi iki kez üretilmez; sonuç sözlük sırasındadır.
generateRec :: Int -> [BinSeq]
generateRec n
  | n < 0     = []
  | n == 0    = [[]]
  | n == 1    = [[O], [I]]
  | otherwise = map (O :) (generateRec (n - 1))
             ++ map ([I, O] ++) (generateRec (n - 2))
