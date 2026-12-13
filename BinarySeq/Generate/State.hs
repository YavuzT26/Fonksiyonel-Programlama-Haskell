module BinarySeq.Generate.State (generateState) where

import BinarySeq.Types

-- Çözüm 3: önceki biti durum olarak taşır. Önceki bit 1 ise sonraki bit için 1
-- hiç denenmez (erken budama), böylece geçersiz dizi hiç oluşturulmaz.
generateState :: Int -> [BinSeq]
generateState n
  | n < 0     = []
  | otherwise = go O n
  where
    go :: Bit -> Int -> [BinSeq]
    go _    0 = [[]]
    go prev k = [ b : rest
                | b    <- [O, I]
                , allowed prev b
                , rest <- go b (k - 1)
                ]

    allowed :: Bit -> Bit -> Bool
    allowed I I = False
    allowed _ _ = True
