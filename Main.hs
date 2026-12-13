-- |
-- Modül    : Main
-- Açıklama : Kısıtlı İkili Dizi Sayma projesi için CLI giriş noktası (demo, tekil n, benchmark).
-- Kullanım :
--   runghc Main.hs          -> Örnek çıktılar ve doğrulama tablosu (demo)
--   runghc Main.hs 6        -> n = 6 için geçerli dizileri listele ve say
--   runghc Main.hs bench    -> Üretim ve sayım yöntemlerinin CPU süresini karşılaştır
-- Not      : Çıktı metinleri Windows konsolunda karakter sorunu çıkmaması için ASCII'dir.
module Main (main) where

import BinarySeq
import Control.Exception (evaluate)
import System.CPUTime (getCPUTime)
import System.Environment (getArgs)

-- ============================================================================
-- 1. Giriş Noktası ve Komut Yönlendirme
-- ============================================================================

main :: IO ()
main = do
  args <- getArgs
  case args of
    [] -> runDemo
    ["bench"] -> runBenchmarks
    [arg] -> case reads arg of
      [(n, "")] | n >= 0 -> runSingle n
      _ -> printUsage
    _ -> printUsage

printUsage :: IO ()
printUsage =
  mapM_
    putStrLn
    [ "Kullanim:",
      "  runghc Main.hs          -> ornek calistirma (demo)",
      "  runghc Main.hs <n>      -> n uzunluklu gecerli dizileri listele ve say",
      "  runghc Main.hs bench    -> yontemleri karsilastir (sure olcumu)"
    ]

-- ============================================================================
-- 2. Demo ve Tekil Girdi Modları
-- ============================================================================

-- | Örnek dizileri, çapraz doğrulamayı ve büyük n sayımlarını ekrana yazar.
runDemo :: IO ()
runDemo = do
  putStrLn "=== Kisitli Ikili Dizi Sayma: ardisik iki 1 icermeyen ikili diziler ==="
  putStrLn ""
  mapM_ printSampleSection [3, 5, 8]

  putStrLn "--- Uc yontemin ayni diziyi uretmesi (n = 10) ---"
  let naiveSeqs = generateNaive 10
      recSeqs = generateRec 10
      stateSeqs = generateState 10
  putStrLn $ "  naive == rec == state  : " ++ show (naiveSeqs == recSeqs && recSeqs == stateSeqs)
  putStrLn $ "  hepsi gecerli          : " ++ show (all isValid recSeqs)
  putStrLn $ "  tekrar yok (kesin artan): " ++ show (strictlyAscending recSeqs)
  putStrLn ""

  putStrLn "--- Sayim tablosu: uretilen dizi sayisi ve formul/DP/binom sonuclari ---"
  printTableHeader 7
  mapM_ (printGeneratedSummary 7) ([0 .. 10] ++ [15, 20])
  putStrLn ""

  putStrLn "--- Buyuk n (yalnizca sayim, dizi uretilmez) ---"
  printTableHeader 23
  mapM_ (printCountOnlySummary 23) [50, 100]

-- | Belirli bir n değeri için dizileri listeler veya büyükse yalnızca sayım yapar.
runSingle :: Int -> IO ()
runSingle n
  | n > 25 = do
      putStrLn $ "n = " ++ show n ++ " cok buyuk, dizileri listelemiyorum; yalnizca sayim:"
      let colW = max 10 (length (show (countDP n)) + 2)
      printTableHeader colW
      printCountOnlySummary colW n
  | otherwise = do
      let seqs = generateRec n
          total = length seqs
      putStrLn $
        "n = "
          ++ show n
          ++ ", gecerli dizi sayisi = "
          ++ show total
          ++ "  (F(n+2) = "
          ++ show (countFib n)
          ++ ")"
      mapM_ (putStrLn . ("  " ++) . unwords . map showSeq) (chunksOf 8 (take 200 seqs))
      if total > 200
        then putStrLn $ "... (" ++ show (total - 200) ++ " dizi daha)"
        else return ()

-- ============================================================================
-- 3. Benchmark (CPU Süresi Karşılaştırması)
-- ============================================================================

runBenchmarks :: IO ()
runBenchmarks = do
  putStrLn "Not: Windows'ta zaman olcer cozunurlugu yaklasik 15 ms'dir."
  putStrLn "     'sure=0 us' ifadesi 'bu islem 15 ms'den hizli' demektir."
  putStrLn ""
  putStrLn "--- Uretim yontemleri (n uzunluklu dizileri uretip say) ---"
  mapM_ benchGeneration [12, 16, 20]
  mapM_ benchGenerationLarge [22, 24]
  putStrLn ""

  putStrLn "--- Sayim yontemleri (dizi uretmeden) ---"
  mapM_ benchCounting [20, 25, 30]
  putStrLn ""

  putStrLn "--- Buyuk n: yalnizca ustel olmayan sayim yontemleri ---"
  mapM_ benchLargeCounting [2000, 20000]
  measureCPU "countBinomial n=2000" (countBinomial 2000)

benchGeneration :: Int -> IO ()
benchGeneration n = do
  measureCPU ("generateNaive  n=" ++ show n) (toInteger (length (generateNaive n)))
  measureCPU ("generateRec    n=" ++ show n) (toInteger (length (generateRec n)))
  measureCPU ("generateState  n=" ++ show n) (toInteger (length (generateState n)))

-- | Naif yontem bu boyutlarda cok yavas oldugu icin yalnizca ikisi olculur.
benchGenerationLarge :: Int -> IO ()
benchGenerationLarge n = do
  measureCPU ("generateRec    n=" ++ show n) (toInteger (length (generateRec n)))
  measureCPU ("generateState  n=" ++ show n) (toInteger (length (generateState n)))

benchLargeCounting :: Int -> IO ()
benchLargeCounting n = do
  measureCPU ("countFib      n=" ++ show n) (countFib n)
  measureCPU ("countDP       n=" ++ show n) (countDP n)

benchCounting :: Int -> IO ()
benchCounting n = do
  measureCPU ("countRec       n=" ++ show n) (countRec n)
  measureCPU ("countFib       n=" ++ show n) (countFib n)
  measureCPU ("countDP        n=" ++ show n) (countDP n)
  measureCPU ("countBinomial  n=" ++ show n) (countBinomial n)

-- | İfadeyi WHNF'ye zorlayarak sonucunu ve CPU süresini mikrosaniye cinsinden yazar.
measureCPU :: String -> Integer -> IO ()
measureCPU label expr = do
  start <- getCPUTime
  result <- evaluate expr
  end <- getCPUTime
  let rawText = show result
      shownText =
        if length rawText > 30
          then "(" ++ show (length rawText) ++ " basamakli sayi)"
          else rawText
      microSec = (end - start) `div` 1000000
  putStrLn $
    "  "
      ++ padRight 24 label
      ++ " sonuc="
      ++ padRight 14 shownText
      ++ " sure="
      ++ show microSec
      ++ " us"

-- ============================================================================
-- 4. Biçimlendirme ve Tablo Yardımcıları
-- ============================================================================

printSampleSection :: Int -> IO ()
printSampleSection n = do
  let seqs = generateRec n
  putStrLn $ "--- Ornek: n = " ++ show n ++ " (" ++ show (length seqs) ++ " gecerli dizi) ---"
  mapM_ (putStrLn . ("  " ++) . unwords . map showSeq) (chunksOf 8 seqs)
  putStrLn ""

printTableHeader :: Int -> IO ()
printTableHeader colW = do
  let header =
        "  "
          ++ padLeft 4 "n"
          ++ " | "
          ++ padLeft colW "sayim"
          ++ " | "
          ++ padLeft colW "fib"
          ++ " | "
          ++ padLeft colW "dp"
          ++ " | "
          ++ padLeft colW "binom"
          ++ " | "
          ++ "esit"
      sep = "  " ++ replicate (length header - 2) '-'
  putStrLn header
  putStrLn sep

printGeneratedSummary :: Int -> Int -> IO ()
printGeneratedSummary colW n =
  putStrLn $ formatSummaryLine colW n (toInteger (length (generateRec n)))

printCountOnlySummary :: Int -> Int -> IO ()
printCountOnlySummary colW n =
  putStrLn $ formatSummaryLine colW n (countDP n)

formatSummaryLine :: Int -> Int -> Integer -> String
formatSummaryLine colW n refCount =
  let fibVal = countFib n
      dpVal = countDP n
      binomVal = countBinomial n
      allEqual = all (== refCount) [fibVal, dpVal, binomVal]
      status = if allEqual then "EVET" else "HAYIR"
   in "  "
        ++ padLeft 4 (show n)
        ++ " | "
        ++ padLeft colW (show refCount)
        ++ " | "
        ++ padLeft colW (show fibVal)
        ++ " | "
        ++ padLeft colW (show dpVal)
        ++ " | "
        ++ padLeft colW (show binomVal)
        ++ " | "
        ++ status

chunksOf :: Int -> [a] -> [[a]]
chunksOf _ [] = []
chunksOf k xs =
  let (chunk, rest) = splitAt k xs
   in chunk : chunksOf k rest

padLeft :: Int -> String -> String
padLeft width s = replicate (max 0 (width - length s)) ' ' ++ s

padRight :: Int -> String -> String
padRight width s = s ++ replicate (max 0 (width - length s)) ' '