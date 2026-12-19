---
name: klanlar-mis-arasi
description: >-
  Klanlar (Tribal Wars) oyununda herhangi bir dünya, köy veya saatte gelen
  misyoner trenlerine (mis treni) karşı milisaniye hassasiyetinde kalibreli
  mis arası (noble snipe) planlamak, zamanlamak ve uygulamak için kullanılır.
  Kullanıcı "mis arası", "mis arası at", "mis treni geliyor", "saldırı geliyor
  destek zamanla" veya "noble snipe" dediğinde bu skill'i etkinleştir.
---

# Klanlar — Zaman Bağımsız Kalibreli Mis Arası (Noble Snipe) Runbook

Bu prosedür, herhangi bir Klanlar dünyasında (dünya hızından, köy koordinatlarından veya saatten bağımsız olarak) gelen misyoner trenlerinin arasına milisaniye hassasiyetinde destek sokmak için tasarlanmıştır.

## Temel Kurallar

- **Asla statik hız veya gecikme varsayma:** Her dünya ve her oturumda varış sürelerini (`Süre`) ve sunucu gecikmesini (`RTT offset`) oyun içinden canlı ölç.
- **Asla izinsiz Premium Puan (PP) harcama** ve **asla oyuncu köyüne saldırı çıkma**.
- Tarayıcı işlemleri için mevcut `browser` alt ajanını (`send_message`) veya yeni bir `browser` alt ajanını (`Model: "flash"`) kullan.

---

## Adım 1 — Gelen Saldırıları ve Hazır Birlikleri Oku (Salt Okunur)

1. `Gelen -> Saldırılar` (`screen=overview_villages&mode=incomings&subtype=attacks`) sayfasını aç ve şunları çek:
   - **Büyük Op / Çoklu Saldırı Filtresi (150–200 saldırı durumu):** Gelen saldırıları **hedef köye göre grupla**. Aynı köye `< 2 saniye` aralıkla gelen `2+` saldırıları **Mis Treni** olarak işaretle; tekil/uzak saldırılardan hız-mesafe oranıyla fake ve temizlik ordularını ayır.
   - Her hedef köy için: köy adı, ID, koordinat (`X|Y`), **Sur seviyesi**, **Sadakat (`Sadakat`)**, saldıran köy/oyuncu, tüm mis treni saldırılarının **milisaniyeli varış saatleri** (`HH:MM:SS:mmm`), kalan süre ve anlık sunucu saati.
2. `Birlikler` (`screen=overview_villages&mode=units&type=own_home`) sayfasından tüm köylerde şu an evde hazır olan birlikleri (ve varsa temizlik dönüş saatlerini) listele.
3. **Hedef aralığı ve önceliği belirle:**
   - Gelen tren `#1 (t1)`, `#2 (t2)`, `#3 (t3)`, `#4 (t4)` ise:
     - **Birincil hedef (`#1 – #2`):** `t1 + 1 ms` ile `t2 - 1 ms` arası; orta nokta `targetMs = Math.round((ms(t1) + ms(t2)) / 2)`. *(Özellikle hedef köy sadakati `< 50` ise `#1 – #2` aralığı kritiktir.)*
     - **İkincil hedefler (`#2 – #3`, `#3 – #4`):** Çifte mis arası (double-snipe) veya yedek olarak tut.
   - **Geri Alma (Recap) Yedeği:** Hedef köy sadakati düşükse ve yakında Misyoner bulunan bir köyümüz varsa, köy düşerse diye **`t4 + 1–2 sn`** varışlı geri alma (recap) çıkış saatini de hesaplayıp kullanıcıya sun.

---

## Adım 2 — Kesin Varış Sürelerini Ölç ve Çıkış Takvimi Çıkar

Dünya hızını ezbere hesaplama; doğrudan oyun içi `İçtima Meydanı` onay önizlemesinden oku (`1` birim yaz → `Destekle` tıkla → **`Süre: HH:MM:SS`** değerini oku, **Onayla'ya basma!**):

1. Aday destek köylerinden hedef köye `Kılıç`, `Mızrak`, `Ağır atlı`, `Hafif atlı` ve gerekirse `Koçbaşı` (1 adet) için kesin `HH:MM:SS` sürelerini ölç.
2. Her biri için kesin çıkış saniyesini hesapla:
   - `T_launch = T_arrival_sec - Süre`
   - `T_launch <= mevcut_sunucu_saati + 2 dk` olanları ele.
   - *İpucu:* Güçlü savunma köyleri kıl payı yetişmiyorsa (`< %30` fark), `Envanter`de `Huzursuzluk Mührü (%30 / %10)` olup olmadığını kontrol et ve kullanıcıya öner.
3. **Çoklu Deneme Takvimi** oluştur: En erken çıkıştan en geçe doğru sırala; aynı köyden yavaş hız tutmazsa 10 dk içinde iptal edip hızlı birimle (ör. Kılıç → Mızrak) tekrar çıkabileceğini hesaba kat.
   - *Çakışma Kuralı:* İki çıkış arasında `< 90 saniye` varsa sadece daha güçlü savunma çıkışı seç (tek tarayıcı sekmesi ardışık `< 90s` çıkışlarda risklidir).

---

## Adım 3 — Son Dakika (JIT) Canlı 1 Birimlik RTT Kalibrasyonu

Sunucu gecikmesi (`+230 ms` ile `+600 ms` arası) saat içinde değişebilir. 30 dakika önceki kalibrasyona güvenmek yerine **çıkıştan hemen 90–120 saniye önce** (`T_launch - 2 dk`) taze bir 1 birimlik test yap:

1. `T_launch - 3 dk` zamanlayıcısı uyandığında, önce çıkacak köyden (veya aynı sunucudaki başka bir köyden) `İçtima Meydanı` → hedef köy koordinatı → **`1` Mızrak** → `Destekle` onay ekranını (`#troop_confirm_submit`) aç.
2. `#serverTime` saniye dönüşünü (`tFlip`) izleyip `tFlip + 1000 + targetMs - offsetGuess` anında `#troop_confirm_submit` butonuna tıkla *(başlangıç için `offsetGuess = 350 ms`)*.
3. Sayfa yüklenir yüklenmez `İçtima Meydanı` giden komutlar tablosundan **gerçek sunucu varış milisaniyesini** (`actualMs`) oku ve **anında `İptal et`e tıkla** *(1 Mızrak 5 saniye içinde eve döner, hiçbir kayıp olmaz)*.
4. O anın canlı sunucu gecikmesini hesapla:
   - `liveOffsetMs = actualMs - intendedFireMs` *(1000 ms taşmasını dikkate al)*.
   - **Taze `liveOffsetMs` değerini** hemen 60–90 saniye sonraki gerçek çıkışta kullan! *(Böylece sunucu yoğunluğu değişse bile ilk gerçek atışta `±15–25 ms` isabet sağlanır.)*

---

## Adım 4 — Zamanlayıcı Kur ve Erken Tetik Kilitle

1. Her deneme için `schedule` aracını kullanarak **`T_launch - 3 dakika`** anına zamanlayıcı kur.
2. Zamanlayıcı uyandığında `browser` alt ajanına şu kesin talimatları ver:
   - İlgili köyün `İçtima Meydanı`nı aç, hedef koordinatı ve tam birlikleri gir *(en yavaş birimin ölçülen `Süre` ile birebir aynı olduğundan emin ol; `Koçbaşı` hızı kullanıyorsan sadece `1` Koçbaşı koy, **Misyoner koyma**)*.
   - `Destekle`ye basıp `#troop_confirm_submit` onay ekranına gel ve **`Süre`** + **hedef köy** doğrulamasını yap.
   - **KRİTİK KURAL — ERKEN KİLİTLEME:** `#serverTime` izleme ve tıklama script'ini **en geç `T_launch - 28 saniye`** (ör. `T_launch - 30s`) anında başlat! Asla son 10–15 saniyeye bırakma; yoksa araç çağrısı gecikmesiyle çıkış saniyesi kaçar.
   - `#serverTime` değeri **`T_launch - 1 saniye`** olduğu anda (`tFlip`), **`1000 + targetMs - calibratedOffsetMs`** milisaniye bekleyip `#troop_confirm_submit`e tıkla.

---

## Adım 5 — Anında Doğrulama, Tut / İptal Et ve Yeniden Kalibrasyon

Tıklamadan hemen sonra `İçtima Meydanı`ndaki giden desteğin kesin varış saatini (`HH:MM:SS:mmm`) oku:

- **Hedef aralığa OTURDUYSA (`t1 < varış < t2` veya geçerli başka bir aralık):**
  - **KESİNLİKLE İPTAL ETME, TUT!**
  - Eğer hedef köyün sadakati düşükse ve destek `#3 – #4` (veya `#2 – #3`) aralığına oturduysa, bunu tutup sıradaki köy/hızla **`#1 – #2`** aralığına da ikinci bir destek (çifte mis arası) planla.
- **ARALIĞI KAÇIRDIYSA (çok erken `<= t1` veya çok geç `>= t_last` ya da yanlış saniye):**
  - **10 dakika dolmadan ANINDA `İptal et`e tıkla** ki birlikler sıradaki deneme için köye dönsün.
  - Yeni sapmayı hesapla (`newOffset = actualMs - clickOffsetMs`), önceki ölçümlerle ortalamasını al ve takvimdeki bir sonraki çıkış için `T_next - 3 dakika` zamanlayıcısını hemen kur.

---

## Adım 6 — Hedef Köyden İptal-Mis Arası (Cancel-Snipe)

Dış köyler yetişmiyorsa veya hedef köyün kendi askerlerini `#1` temizlik ordusundan kaçırıp `#1–#2` arasına geri sokmak istiyorsan, varışa son `10 dakika` içinde şu kanıtlanmış formülü uygula:

1. **Dünya Kuralı Testi (15 sn):** `1` birimle yakın dost köye destek çık, 4 sn sonra iptal et ve dönüş milisaniyesini oku.
   - Milisaniye korunuyorsa (ör. 106. Dünya: `:907 → :907`), aynı saniye içindeki trenlere bile milisaniyesine girilebilir!
   - `:000` sıfırlanıyorsa iptal-mis arası sadece tam saniye sınırını geçen trenlerde (`28:950 → 29:050`) çalışır.
2. **Çıkış Milisaniyesini Kilitle (`T_send`):**
   - Varış saniyesi çiftse (`28`) **`T_send` de ÇİFT saniye**, tekse **`T_send` de TEK saniye** olmalı ki `T_arrival - T_send = 2 × D` çift saniye çıksın ve `T_cancel = T_send + D` tam saniye olsun!
   - Hedef köydeki savunmayı yakın köye destek çıkarken hedef milisaniyeye (`targetMs`) nişan al.
   - Çıkış milisaniyesi `t1 < ms < t2` içine oturmazsa **5 sn içinde iptal et**, asker 5–10 sn'de eve dönünce gecikmeyi düzeltip bir sonraki uygun saniyede **tekrar dene** *(15 saniyede bir sınırsız deneme hakkı!)*.
3. **Tam Orta Saniyede İptal Et (`T_cancel`):**
   - Çıkış `T_send` tam aralığa oturduğunda, `T_cancel = T_send_sec + (T_arrival_sec - T_send_sec) / 2` anında **`İptal et`** butonuna tıkla.
   - **Altın Kural:** Sunucunun `İptal et` isteğini **`T_cancel` saniyesi içinde ve `launch_ms`'den hemen sonra** (ör. `launch_ms = :592` ise `T_cancel:700–:850`) işlemesi, hem tam-saniye hem de geçen-süre (floor) hesaplarında **birebir `T_arrival:launch_ms`** dönüşünü garanti eder!

---

## Adım 7 — Pro Savaş Taktikleri (Kaçırma, Etiketleme, Güvenlik Freni)

Gerçek bir klan savaşında (op altında) mis arasını tamamlayan 4 kritik önlem:

1. **Saldırı Hızı Doğrulaması (Fake'e Düşme):**
   - Mis arası planlamadan önce `kalan_süre / kare_mesafesi` oranına bak; gelen trenin gerçekten Misyoner hızında (`~30–35 dk/kare`, dünya hızına göre) olduğunu doğrula. Sadece casus/HA hızındaki sahte trenlere savunma harcama.
2. **1. Saldırı (Temizlik Ordusu) Öncesi Kaçırma (Dodge):**
   - Gelen trende `#1` temizlik ordusu (nuke) ise, hedef köyde evde duran askerleri `#1`'e boş yere kırdırma. `#1`'den 30–60 sn önce köydeki askerleri yakına çıkıp (veya iptal-mis arası için tam `2 × D` önce çıkıp) `#1`'i boşa düşür; ardından `#1 – #2` arasına geri sok. Fazla hammaddeleri de bina/asker/pazara harca veya kaçır.
3. **Acil Savunma Çarpanları (Sur, Bayrak, Envanter):**
   - Gerçek savaşta hedef köyün Suru düşükse (`< 15`) saldırı öncesi yükseltmeyi öner.
   - Hedef köyün bayrağı kilitli değilse **`Savunma gücü`** bayrağına geçmeyi; envanterde varsa **`Savunma Güçlendiricisi`**, **`Mızrakçı/Kılıç Güçlendirici`**, **`Güçlendirilmiş Yapılar`** veya **`Huzursuzluk Mührü (%30)`** eşyalarını kullanıcı onayıyla açmayı öner.
4. **Sıfır Hata Güvenlik Freni (Watchdog):**
   - Onay ekranında **mutlaka `Destekle`** modunda olduğunu (`Saldır` değil!), hedef koordinatları ve `Süre`yi doğrulamadan tetik script'ini başlatma.
   - `#serverTime` zaten `T_launch` saniyesini geçmişse **asla tıklama** — temizce iptal edip sıradaki köye/hıza geç.
   - Her çıkıştan hemen sonra `Komutlar`ı kontrol ederek tam milisaniyeyi ve istenmeyen bir saldırı olmadığını doğrula.

---

## Başarı ve Raporlama Kontrol Listesi

Her deneme sonrasında kullanıcıya kısaca şunları raporla:
- Gönderilen köy, birlik sayısı ve süre
- Kesin kaydedilen sunucu varış saati (`HH:MM:SS:mmm`)
- Hangi mislerin arasına oturduğu (`#1–#2`, `#2–#3`, `#3–#4`) veya kaçtıysa iptal edildiği ve sıradaki zamanlanmış deneme saati.
