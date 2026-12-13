module BinarySeq.Types
  ( Bit (..),
    BinSeq,
    showBit,
    showSeq,
    isValid,
    strictlyAscending,
  )
where

-- Bit: O = 0, I = 1. O < I olduğundan türetilen Ord, listeleri sözlük sırasında karşılaştırır.
data Bit = O | I
  deriving (Eq, Ord, Enum, Bounded, Show)

type BinSeq = [Bit]

showBit :: Bit -> Char
showBit O = '0'
showBit I = '1'

showSeq :: BinSeq -> String
showSeq = map showBit

-- Komşu bit çiftlerinde "11" yoksa dizi geçerlidir.
isValid :: BinSeq -> Bool
isValid xs = and (zipWith (\a b -> not (a == I && b == I)) xs (drop 1 xs))

-- Sözlük sırasında kesin artan liste tekrar içeremez; "tekrar yok" kanıtı olarak kullanılır.
strictlyAscending :: (Ord a) => [a] -> Bool
strictlyAscending xs = and (zipWith (<) xs (drop 1 xs))
