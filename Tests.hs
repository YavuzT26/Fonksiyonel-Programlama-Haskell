-- |
-- Modül    : Tests
-- Açıklama : Kısıtlı İkili Dizi Sayma projesi için otomatik doğrulama paketi.
-- Kullanım : runghc Tests.hs (çıkış kodu 0 = tüm testler geçti)
module Main (main) where

import BinarySeq
import System.Exit (exitFailure, exitSuccess)

-- ============================================================================
-- 1. Ana Test Çalıştırıcısı
-- ============================================================================

main :: IO ()
main = do
  putStrLn "=== Uzunluk Bazli Capraz Dogrulama (n = 0..16) ==="
  putStrLn "  Durum  |  n  | uretim | gecerli | artan | sayim | adet"
  putStrLn "  -------+-----+--------+---------+-------+-------+--------"
  loopResults <- mapM runTestsForLength [0 .. 16]

  putStrLn ""
  putStrLn "=== Referans Degerler ve Sinir Durumlari ==="
  edgeResults <- sequence edgeAndReferenceTests

  let allResults = concat loopResults ++ edgeResults
      totalCount = length allResults
      failedCount = length (filter not allResults)

  putStrLn ""
  putStrLn $ "Toplam test: " ++ show totalCount ++ ", basarisiz: " ++ show failedCount
  if failedCount == 0
    then exitSuccess
    else exitFailure

-- ============================================================================
-- 2. Test Yardımcıları
-- ============================================================================

assertTest :: String -> Bool -> IO Bool
assertTest testName passed = do
  let status = if passed then "[OK]  " else "[FAIL]"
  putStrLn ("  " ++ status ++ " " ++ testName)
  return passed

-- ============================================================================
-- 3. Uzunluk Bazlı Çapraz Doğrulama (n = 0..16)
-- ============================================================================

-- | Verilen n uzunluğu için 4 kontrolü tek bir hizalı özet satırında raporlar.
runTestsForLength :: Int -> IO [Bool]
runTestsForLength n = do
  let naiveList = generateNaive n
      recList = generateRec n
      stateList = generateState n
      generatedCount = toInteger (length recList)
      fibCount = countFib n
      dpCount = countDP n
      binomCount = countBinomial n

      okGen = naiveList == recList && recList == stateList
      okValid = all isValid recList && all ((== n) . length) recList
      okAsc = strictlyAscending recList
      okCount = generatedCount == fibCount && fibCount == dpCount && dpCount == binomCount
      allOk = okGen && okValid && okAsc && okCount

      tag = if allOk then "[OK]  " else "[FAIL]"
      mark b = if b then "OK    " else "FAIL  "
      nStr = replicate (max 0 (3 - length (show n))) ' ' ++ show n

  putStrLn $
    "  "
      ++ tag
      ++ " | "
      ++ nStr
      ++ " | "
      ++ mark okGen
      ++ " | "
      ++ mark okValid
      ++ " "
      ++ " | "
      ++ (if okAsc then "OK   " else "FAIL ")
      ++ " | "
      ++ (if okCount then "OK   " else "FAIL ")
      ++ " | "
      ++ show generatedCount
  return [okGen, okValid, okAsc, okCount]

-- ============================================================================
-- 4. Referans Değerler ve Sınır Durumu Testleri
-- ============================================================================

edgeAndReferenceTests :: [IO Bool]
edgeAndReferenceTests =
  [ assertTest
      "n=3 acik liste kontrolu"
      (map showSeq (generateRec 3) == ["000", "001", "010", "100", "101"]),
    assertTest
      "isValid: 10101 gecerli, 10110 ve 11 gecersiz"
      ( isValid [I, O, I, O, I]
          && not (isValid [I, O, I, I, O])
          && not (isValid [I, I])
      ),
    assertTest
      "n=0..10 sayilari Fibonacci (1,2,3,5,8,13,21,34,55,89,144)"
      (map countDP [0 .. 10] == [1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144]),
    assertTest
      "countRec n=0..20 diger sayim yontemleriyle esit"
      (map countRec [0 .. 20] == map countDP [0 .. 20]),
    assertTest
      "n=100: fib = dp = binom = F(102)"
      (all (== expectedF102) [countFib 100, countDP 100, countBinomial 100]),
    assertTest
      "negatif n: bos liste ve 0 donuyor"
      ( all (null . ($ (-1))) [generateNaive, generateRec, generateState]
          && all ((== 0) . ($ (-1))) [countRec, countFib, countDP, countBinomial]
      )
  ]
  where
    expectedF102 = 927372692193078999176