# Product Requirements Document (PRD)

**Project:** Hobby Manager Mini App
**Author:** \[Senin adın]
**Date:** \[Tarih]

---

## 1. Amaç

Bu mini uygulama, kullanıcının (benim) hobilerini haftalık bazda kolayca yönetebilmesini sağlar. Uygulamanın başarısı, kullanıcının gerçekten bu uygulamayı günlük hayatında kullanmaya devam etmesi ve haftalık hobi sürelerinin artması ile ölçülecektir.

---

## 2. Kullanıcı Profili

* **Kullanıcı:** Sadece ben (tek kullanıcı).
* **Beklenti:**

  * Boş vakitlerde hızlıca uygulamaya bakarak sıradaki en önemli hobiyi görebilmek.
  * Uygulamanın hobilerin önem, tekrar ve enerji durumuna göre akıllı bir sıralama yapması.
  * İstendiğinde sıradaki değil, sonraki hobilerden birini seçme esnekliği.

---

## 3. Özellikler

### 3.1 Hobi Yönetimi

Hobi yapısı hiyerarşik olacak: **Ana Hobiler** ve **Alt Hobiler**

#### 3.1.1 Ana Hobiler
* Maximum 5 ana hobi olabilir (ör. Müzik, Spor, Kitap, İngilizce, İş)
* Her ana hobi için şu alanlar bulunacak:
  * **Ad** (ör. Müzik, Spor, Kitap)
  * **Süre (dk)** - varsayılan süre
  * **Önem (1–5)**
  * **Hedef Tekrar (haftalık)**
  * **Tekrar Önemi (1–3)**
  * **Mekan (örn. Ev, Spor Salonu, Her yer)**
  * **Enerji (1–3)**

#### 3.1.2 Alt Hobiler
* Her ana hobi için maximum 5 alt hobi olabilir
* Alt hobiler (ör. Gitar, Piyano → Müzik altında; Koşu, Basketbol → Spor altında)
* Alt hobiler için sadece **Ad** alanı olacak
* Hedef belirleme ve süre belirleme ana hobi seviyesinde yapılacak

### 3.2 Görev Tipleri

* **Event:** Zamanı sabit (örn. KickBox dersi, havuz).
* **Task:** Esnek, stack mantığı ile sıralanan hobiler (örn. kitap okuma, İngilizce çalışma).

#### 3.2.1 Event-Task Entegrasyonu
* Ana hobiden event oluşturulduğunda, o hobi stack'ten otomatik çıkarılır.
* Event tarihi geldiğinde ve tamamlandığında, haftalık hedef sayacı otomatik artar.
* Event tamamlandıktan sonra ana hobi tekrar stack'e dahil olur.
* Bu sayede planlı etkinlikler için stack'te gereksiz öncelik sırası oluşmaz.

### 3.3 Sıralama Mantığı (Stack)

* İlk tekrar için puan = önem değeri.
* Tekrar önemi (TÖ) düşüş kuralı:

  * TÖ=3 → her tekrar 0.5 puan düşer.
  * TÖ=2 → her tekrar 1 puan düşer.
  * TÖ=1 → her tekrar 1.5 puan düşer.
* Minimum puan: 1 (daha aşağı düşmez).
* Stack listesi, bu puanlara göre dinamik olarak sıralanacak.

### 3.4 Ana Ekran (Home)

* **Summary:** Haftalık hedeflerin ve mevcut ilerlemenin kısa özeti.
* **Takvim Preview:** Event’lerin hızlı görünümü.
* **Stacked Tasks Preview:** Önem sırasına göre görev listesi (etkileşimli).
* **Rapor Preview:** Haftalık ilerleme grafikleri.

### 3.5 Raporlama

* Haftanın sonunda (Pazartesi) kullanıcıya “ne kadarını yaptın?” sorulacak.
* Tamamlanan hedeflere göre rapor oluşturulacak.
* Raporlar mümkün olduğunca detaylı olacak: saatler, tamamlanan görev sayısı, önceki hafta ile karşılaştırma.

### 3.6 Bildirimler

* Hobiler ve görevler için hatırlatma bildirimleri.
* **Future Scope:** Deprem bildirimi (iOS sertifika), SMS/AI entegrasyonu.

---

## 4. Teknik Gereksinimler

* **Framework:** Flutter (sadece Cupertino kütüphanesi kullanılacak, istisna: iOS tasarımında olan ama Cupertino’da olmayan bileşenler).
* **Kod Yapısı:**

  * `_build` metodu olmayacak.
  * `subview/` klasörü altında widget’lar modüler yazılacak.
* **Veri Tabanı:** SQLite (sqflite paketi).

  * **main_hobbies** tablosu (id, ad, süre, önem, hedef\_tekrar, tekrar\_onemi, mekan, enerji).
  * **sub_hobbies** tablosu (id, main\_hobby\_id, ad).
  * **events** tablosu (id, main\_hobby\_id, sub\_hobby\_id, ad, tarih/saat, mekan, not).
  * **tasks** tablosu (id, main\_hobby\_id, sub\_hobby\_id, tarih, süre, tamamlandı\_mı).
* **Repository Pattern:** Daha önceki hazır repo yapısı kopyalanıp kullanılacak.

---

## 5. MVP Kapsamı

* Ana hobi ekleme, güncelleme, silme (max 5).
* Alt hobi ekleme, güncelleme, silme (ana hobi başına max 5).
* Event ekleme (ana hobi + alt hobi seçimi) ve takvim görünümü.
* Stack algoritmasına göre sıralama (ana hobi bazında).
* Haftalık rapor ve özet ekranı.
* Bildirim altyapısı (temel hatırlatıcı).

---

## 6. Future Scope

* iOS ana ekran widget’i.
* AI destekli öneriler.
* SMS/arama entegrasyonu.
* Deprem bildirimi (sertifika).

---

## 7. Başarı Kriterleri

* Kullanıcı (ben) uygulamayı haftada en az 5 gün açıyor muyum?
* Haftalık hobi sürelerim önceye göre artıyor mu?
* Stack sıralaması gerçekten doğru hissettiriyor mu?


