# Fonksiyonel Programlama Dönem Projesi — Kısıtlı İkili Dizi Sayma

**Problem:** Ardışık iki `1` içermeyen (yani `11` alt dizisi bulunmayan) `n` uzunluğundaki
bütün ikili dizileri üret ve say.

Örnek: `n = 3` için geçerli diziler `000 001 010 100 101` (5 adet = F(5)).

## Dosya düzeni

```
Main.hs                      çalıştırılabilir demo / bench
Tests.hs                     otomatik testler
BinarySeq.hs                 giriş modülü: aşağıdakileri tek yerden dışa aktarır
BinarySeq/
  Types.hs                   Bit, BinSeq, isValid, strictlyAscending, showSeq
  Generate/
    Naive.hs                 Çözüm 1: generateNaive  (üret ve süz)
    Rec.hs                   Çözüm 2: generateRec    (0... veya 10... ayrımı)
    State.hs                 Çözüm 3: generateState  (budamalı liste kavrayışı)
  Count/
    Rec.hs                   Sayım 1: countRec       (üstel özyineleme)
    Fib.hs                   Sayım 2: countFib       (tembel Fibonacci listesi)
    DP.hs                    Sayım 3: countDP        (dinamik programlama)
    Binomial.hs              Sayım 4: countBinomial  (binom toplamı)
rapor.pdf                    proje raporu
GRUP_BILGILERI.txt           ad-soyad ve katkı
```

Modül adları klasör yoluyla eşleşir (`BinarySeq.Generate.Rec` → `BinarySeq/Generate/Rec.hs`).

Yalnızca GHC ile gelen standart kütüphaneler (`base`) kullanılır; ek paket kurmak gerekmez.

## GHC Kurulumu

Projeyi çalıştırmak için GHC (derleyici), GHCi (etkileşimli yorumlayıcı) ve `runghc` gerekir. Üçü de GHC ile birlikte gelir. Ek paket kurmak gerekmez.

**Önerilen yol: GHCup** (<https://www.haskell.org/ghcup/>)

- **Windows (PowerShell):**

  ```powershell
  Set-ExecutionPolicy Bypass -Scope Process -Force
  [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
  try {
    & ([ScriptBlock]::Create((Invoke-WebRequest https://www.haskell.org/ghcup/sh/bootstrap-haskell.ps1 -UseBasicParsing))) -Interactive -DisableCurl
  } catch {
    Write-Error $_
  }
```
- **Linux / macOS:**
  ```bash
  curl --proto '=https' --tlsv1.2 -sSf https://get-ghcup.haskell.org | sh
  ```

**Paket yöneticisiyle alternatifler**

```bash
sudo apt install ghc      # Debian / Ubuntu
brew install ghc          # macOS (Homebrew)
```

**Kurulumu kontrol etme** (yeni bir terminal açıp):

```bash
ghc --version
ghci --version
runghc --version
```

Sürüm numaraları yazılıyorsa kurulum tamamdır. Proje GHC 8.x ve sonrasıyla uyumlu olacak şekilde yalnızca `base` kütüphanesini kullanır.

## Çalıştırma (GHC / GHCi)

Komutlar `Main.hs` dosyasının bulunduğu proje klasöründen çalıştırılmalıdır. Depo kökünden
PowerShell kullanıyorsanız önce proje klasörüne geçin:

```powershell
Set-Location .\FP_Proje_YavuzTahaTulumbaci
```

Bu klasörde çalıştırma:

```bash
# Hızlı çalıştırma (yorumlayıcı ile)
runghc Main.hs            # demo: n = 3, 5, 8 örnekleri, sayım tablosu, n = 50 ve 100
runghc Main.hs 6          # n = 6 için dizileri listele ve say
runghc Main.hs 30         # n > 25 ise yalnızca sayım yapılır
runghc Main.hs bench       # yöntemlerin CPU süresi karşılaştırması
runghc Tests.hs           # otomatik testler (çıkış kodu 0 = hepsi geçti)
```

**Derleyerek — Windows PowerShell:**

```powershell
ghc -O2 Main.hs -o main.exe
.\main.exe bench
ghc -O2 Tests.hs -o tests.exe
.\tests.exe
```

**Derleyerek — Linux / macOS:**

```bash
ghc -O2 Main.hs -o main
./main bench
ghc -O2 Tests.hs -o tests
./tests
```

GHCi içinde:

```haskell
$ ghci BinarySeq.hs
ghci> map showSeq (generateRec 4)
["0000","0001","0010","0100","0101","1000","1001","1010"]
ghci> length (generateState 10)
144
ghci> countDP 100
927372692193078999176
ghci> countBinomial 10
144
ghci> generateNaive 12 == generateState 12
True  
```

## Yöntemler

**Üretim** (dizileri listeler): `generateNaive` (2ⁿ dizi üret + süz, referans),
`generateRec` (ilk bite göre ayırma: `0…` veya `10…`), `generateState` (önceki biti durum
olarak taşıyan budamalı liste kavrayışı).

**Sayım** (dizi üretmeden): `countRec` (tanımdaki özyineleme, üstel), `countFib` (tembel Fibonacci
listesi), `countDP` (O(n) zaman, O(1) bellek), `countBinomial` (Σ C(n−k+1, k), bağımsız doğrulama).

Sayım sonucu: a(n) = F(n+2) → 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, …

## Not

Çıktı metinleri, Windows konsolunda karakter sorunu çıkmaması için bilerek ASCII yazılmıştır.
