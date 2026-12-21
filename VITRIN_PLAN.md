# Uyku Kanallari Vitrin Sitesi — Plan (21 Aralik 2026)
Amac: Hearthlight Sleep, Frostpine Sleep ve Moonsleep icin tek link-in-bio sayfasi.
TikTok / Instagram / X biyografisine konacak link buraya gelir; izleyici 3 kanala dagilir.
Yer: C:\Users\PC\Developer\ai-builders\uyku-vitrin

## Yontem
API anahtari gerektirmeyen yol: statik site (tek index.html + style + js), Python uretici betik ile.
Open Lovable sonradan (anahtarlar girilince) tasarim yenilemek icin kullanilabilir.

## Sayfa yapisi
1. Ust: "Sleep Sounds Collection" basligi, gece mavisi tema, yavas yanip sonen yildizlar (hareket azaltma ayarina uyar)
2. 3 kanal karti: ad, tek cumlelik tanitim, "Abone ol" dugmesi (YouTube kanal linki)
   - Hearthlight Sleep: uyuyan yavru kediler, somine/kar sesleri
   - Frostpine Sleep: sahil evinde uyuyan golden yavru kopek, okyanus/somine sesleri
   - Moonsleep: ay isiginda sakin sahneler
3. Her kartin altinda son 3 Short (kucuk resim + tiklayinca YouTube):
   kucuk resim = https://img.youtube.com/vi/<VIDEO_ID>/hqdefault.jpg
4. Sosyal: Instagram @hearthlightsleep, TikTok @hearthlightsleep, X @akut25uu
5. Alt: kucuk yazi, gizlilik/cerez yok (izleme kodu KOYMA)

## Otomatik guncelleme
- olustur.py: ..\kanal-paneli\yayinlar.json'dan her kanalin son 3 yayinini okur, index.html'i yeniden uretir.
- kanallar.json: kanal adlari, tanitim yazilari, YouTube kanal linkleri (bos olanlari Claude dolduracak).

## Yayina alma (SADECE kullanici onayindan sonra)
- Copilot: GitHub'da public depo + GitHub Pages. Kullanici onay vermeden depo acilmaz, yayinlanmaz.

## Ekip
Cline: site + olustur.py (yerel)  ->  Claude: kontrol, kanal linkleri  ->  (onayla) Copilot: GitHub Pages
- 21 Ara: Claude siteyi yazdi; YAYINLA.bat ile GitHub Pages'e yayinlanir (kullanici onay verdi).
