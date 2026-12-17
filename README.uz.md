🌐 [English](README.md) | **O'zbekcha**

# E-commerce savdo va mijozlar tahlili

O'zbekistonning 14 ta hududida savdo qiladigan onlayn do'kon uchun to'liq tahlil loyihasi (2024-yil yanvar – 2025-yil dekabr):
ma'lumotlar modeli va biznes so'rovlari uchun **SQL**, tahlil, RFM segmentatsiya va cohort retention uchun **Python / Jupyter**,
hamda interaktiv **Power BI** dashboard.

`SQL (SQLite)` · `Python` · `pandas` · `NumPy` · `Matplotlib` · `Jupyter` · `Power BI` · `DAX`

📄 **[Dashboardni PDF ko'rinishida ochish](powerbi/Ecommerce_Dashboard.pdf)** (2 sahifa, brauzerda ochiladi) · 📊 [Power BI fayli (.pbix)](powerbi/Ecommerce_Dashboard.pbix)

![Dashboard - Sales Overview](images/dashboard_overview.png)

![Dashboard - Customers & Operations](images/dashboard_customers.png)

---

## Biznes savollari

1. Biznes qanchalik katta va qanchalik tez o'syapti?
2. Mijozlar qachon xarid qiladi (mavsumiylik, hafta kunlari)?
3. Qaysi kategoriyalar, mahsulotlar va hududlar daromad va foyda keltiradi?
4. Operatsiyalar qanday ishlaydi: yetkazib berish vaqti, bekor qilish, qaytarish?
5. Eng qimmatli mijozlar kimlar, ular qaytib keladimi va ularni qaysi kanallar olib keladi?

## Ma'lumotlar

Ma'lumotlar sun'iy, lekin realistik. Ular `notebooks/01_data_generation.ipynb` da yaratilgan (random seed belgilangan, natija har safar bir xil):

| Jadval | Qatorlar | Tavsif |
|---|---:|---|
| customers | 4 000 | hudud, shahar, jins, yosh, jalb qilish kanali, ro'yxatdan o'tgan sana |
| products | 80 | 6 kategoriya, 22 subkategoriya, narx va tannarx |
| orders | 30 000 | buyurtma/yetkazish sanasi, holati, to'lov usuli, yetkazish narxi |
| order_items | 49 626 | mahsulot, soni, narxi, chegirma |

Ma'lumotlarga real qonuniyatlar kiritilgan: yildan-yilga o'sish, Navro'z / Black Friday / Yangi yil mavsumiyligi, sodiq mijozlarning "uzun dumi",
masofaga bog'liq yetkazish vaqti va naqd to'lovda (cash on delivery) ko'proq bekor qilishlar.

## Loyiha tuzilmasi

```
ecommerce-sales-analytics/
├── sql/
│   ├── 01_schema.sql               # jadvallar, cheklovlar, indekslar, vw_order_lines view
│   └── 02_analysis.sql             # 17 ta nomlangan biznes so'rovi (CTE, window funksiyalar)
├── notebooks/
│   ├── 01_data_generation.ipynb    # ma'lumot yaratish, SQLite baza, sifat tekshiruvlari
│   ├── 02_sql_sales_analysis.ipynb # SQL so'rovlarini ishga tushirish + grafiklar
│   └── 03_customer_analytics_rfm_cohort.ipynb  # RFM, cohort retention, Power BI uchun eksport
├── data/raw/                       # manba CSV fayllar
├── powerbi/
│   ├── data/                       # Power BI uchun star schema (fact + dimension jadvallar)
│   ├── DAX_measures.md             # ma'lumotlar modeli, bog'lanishlar, DAX formulalar
│   ├── ecommerce_theme.json        # hisobot uchun maxsus mavzu (ranglar, shriftlar, kartochka uslubi)
│   ├── icons/                      # KPI kartochka ikonlari
│   ├── Ecommerce_Dashboard.pbix    # Power BI hisoboti
│   └── Ecommerce_Dashboard.pdf     # hisobotning PDF nusxasi
└── images/                         # grafiklar va dashboard skrinshotlari
```

## Ishlatilgan SQL usullari

- Primary/foreign key, `CHECK` va `UNIQUE` cheklovlari hamda indekslar bilan normallashtirilgan sxema
- Daromad, xarajat va foydani bir marta hisoblaydigan qayta ishlatiladigan view (`vw_order_lines`)
- CTE, shartli agregatsiya (`CASE WHEN`), sana funksiyalari
- Window funksiyalar: `LAG` (oyma-oy o'sish), yig'ma summa (`SUM() OVER`), `RANK`, `ROW_NUMBER() OVER (PARTITION BY)`, `NTILE`
- Ma'lumotlar sifatini tekshirish: bog'lanmagan kalitlar, imkonsiz sanalar, holatlar mosligi

## Asosiy xulosalar

| | |
|---|---|
| **Daromad** | **$5.48M**, foyda **$1.70M** (marja 31.0%), 27 035 ta yetkazilgan buyurtma, o'rtacha chek **$203** |
| **O'sish** | 2025 va 2024 solishtirilganda: daromad **+34.9%**, foyda **+53.9%**, faol mijozlar **+64%** |
| **Mavsumiylik** | Eng yuqori oy — noyabr (Black Friday): 2025-yilda daromad oldingi oyga nisbatan **+77%**; iyun–iyul eng past |
| **Kategoriyalar** | Electronics daromadning **50%** ini beradi, lekin marjasi atigi **17%**; Beauty & Health **55%**, Fashion **49%** marja |
| **Hududlar** | Toshkent shahrining o'zi daromadning **30%** ini beradi |
| **Yetkazish** | Toshkent shahri: o'rtacha 1.8 kun, 95% o'z vaqtida. Qoraqalpog'iston, Xorazm va Surxondaryo: 5.8–6.8 kun, 3 kun ichida 0% |
| **To'lovlar** | Naqd to'lovli buyurtmalar **3 baravar ko'proq** bekor qilinadi (7.8% va ~2.5%) |
| **Mijozlar** | Mijozlarning eng yaxshi 20% i daromadning **58%** ini beradi. Tavsiya (referral) orqali kelgan mijozlar Google Ads mijozlariga qaraganda **56% ko'proq** xarid qiladi |
| **RFM** | *Champions* — mijozlarning 22% i va daromadning 49% i. *At Risk* (mijozlarning 18% i, daromadning ~20% i) — mijoz yo'qotishning asosiy xavfi |
| **Retention** | Yangi mijozlarning taxminan **36%** i keyingi oyda yana xarid qiladi |

## Tahlil grafiklari (Python)

| Oylik daromad trendi | Kategoriyalar bo'yicha daromad |
|---|---|
| ![Monthly trend](images/monthly_trend.png) | ![Category](images/category.png) |
| **Hududlar bo'yicha daromad** | **Yangi va qaytgan mijozlar** |
| ![Regions](images/regions.png) | ![New vs returning](images/new_vs_returning.png) |
| **RFM segmentlari** | **Cohort retention** |
| ![RFM segments](images/rfm_segments.png) | ![Cohort retention](images/cohort_retention.png) |

## Tavsiyalar

1. **Yuqori marjali kategoriyalarni rivojlantirish.** Umumiy marjani oshirish uchun Electronics xaridorlariga Beauty va Fashion mahsulotlarini taklif qilish (cross-sell).
2. ***At Risk* mijozlarni qaytarish.** Daromadning taxminan 20% ini beradigan bu segment uchun maxsus kampaniya o'tkazish.
3. **Naqd to'lovdagi bekor qilishlarni kamaytirish.** Karta yoki elektron hamyon orqali oldindan to'lov uchun kichik chegirma berish.
4. **Uzoq hududlarga yetkazishni yaxshilash.** 6 kundan ortiq kutadigan hududlar uchun mintaqaviy punkt ochish (masalan, Urganch yoki Nukusda).
5. **Referral marketingga sarmoya kiritish.** Tavsiya orqali kelgan mijozlarning umrboqiy qiymati (LTV) eng yuqori.
6. **Noyabrga zaxira va logistikani tayyorlash.** Black Friday davrida buyurtmalar soni deyarli ikki baravar oshadi.

## Qanday ishga tushirish

```bash
pip install pandas numpy matplotlib jupyter
cd notebooks
jupyter notebook    # 01 → 02 → 03 tartibida ishga tushiring
```

Notebook 01 `data/ecommerce.db` bazasini yaratadi, notebook 03 esa Power BI jadvallarini `powerbi/data/` ga yozadi.
`powerbi/Ecommerce_Dashboard.pbix` ni Power BI Desktop'da oching. Agar kompyuteringizda CSV yo'llari boshqacha bo'lsa, ularni
*Transform data → Data source settings* bo'limida yangilang.
