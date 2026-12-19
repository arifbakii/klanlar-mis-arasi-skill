# Klanlar — Kalibreli Mis Arası (Noble Snipe) Antigravity Skill

Klanlar (Tribal Wars) oyununda **herhangi bir dünya, köy veya saatte** gelen misyoner trenlerine (mis treni) karşı milisaniye hassasiyetinde **dış köyden destek mis arası** ve **hedef köyden iptal-mis arası (cancel-snipe)** planlamak, zamanlamak ve uygulamak için hazırlanmış zaman bağımsız Antigravity skill'idir.

## Özellikler
- **Canlı Keşif & Büyük Op Filtresi (150–200 saldırı):** Gelen saldırıları hedef köye göre gruplar, `< 2 sn` aralıklı gerçek mis trenlerini fake'lerden ayırır.
- **Dinamik Süre Ölçümü:** Dünya hızını tahmin etmeden oyun içi `İçtima Meydanı` önizlemesinden kesin `HH:MM:SS` sürelerini ve çıkış saniyelerini hesaplar.
- **Son Dakika (JIT) 1 Birimlik RTT Kalibrasyonu:** Gerçek çıkıştan 90–120 saniye önce zararsız 1 Mızrak testiyle o dakikanın canlı sunucu gecikmesini ölçüp anında iptal eder (`±15–25 ms` isabet).
- **Erken Tetik Kilidi (`T - 28 sn`):** `T - 3 dk` zamanlayıcısıyla uyanır, tetiği 28–30 saniye önceden `#serverTime` saatine kilitleyerek saniye kaçırma riskini sıfırlar.
- **Hedef Köyden İptal-Mis Arası (Cancel-Snipe):** Dünyanın iptal-dönüş milisaniye kuralını 15 sn'de test eder, çift/tek saniye kuralıyla çıkış milisaniyesini kilitleyip tam orta saniyede (`T_cancel`) iptal ederek birlikleri tam araya indirir.
- **Pro Savaş Korumaları:** Temizlik ordusu öncesi kaçırma (dodge), düşük sadakatte geri alma (recap) hesabı, `Saldır`/`Destekle` güvenlik freni ve `0 PP` kuralı.

---

## Kurulum (Windows — Tek Komut)

PowerShell'i açıp şu komutu çalıştırman yeterli:

```powershell
git clone https://github.com/arifbakii/klanlar-mis-arasi-skill.git "$env:TEMP\klanlar-mis-arasi-skill"; & "$env:TEMP\klanlar-mis-arasi-skill\install.ps1"
```

### Manuel Kurulum (Windows / macOS / Linux)
1. Bu repodaki [`skills/klanlar-mis-arasi/SKILL.md`](./skills/klanlar-mis-arasi/SKILL.md) dosyasını indir.
2. Şu klasöre kopyala:
   - **Windows:** `C:\Users\<KullanıcıAdı>\.gemini\config\skills\klanlar-mis-arasi\SKILL.md`
   - **macOS / Linux:** `~/.gemini/config/skills/klanlar-mis-arasi/SKILL.md`

---

## Kullanım
Antigravity sohbetinde oyunun açık olduğu tarayıcı sekmesinde şu ifadelerden birini yazman yeterli:
- `"saldırı geliyor mis arası at"`
- `"mis treni geliyor destek zamanla"`
- `"saldırı gelen köye iptal mis arası yap"`
