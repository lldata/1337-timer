# Writes Resources/<lang>.lproj/Localizable.strings for every macOS language. Edit the table here, then run it.
import os
KEYS = ["Close (show it again from the stopwatch in the menu bar)","Lap – Space, or Hyper+Space anywhere","Start/pause – P, or Hyper+P anywhere","Reset – R, or Hyper+R anywhere","Font and colour","Smaller","Larger","Font","Colour","Background","no background","solid","System","Rounded","Mono","White","Yellow","Orange","Red","Pink","Green","Cyan","Black","taken","Hyper+Space","⌃⇧Space","Lap","Start/pause","Reset","Show clock","Hide clock","Quit Deep Fitness Timer"]
T = {
"da":"Luk (vis igen fra stopuret i menulinjen)|Omgang – mellemrum, eller Hyper+mellemrum overalt|Start/pause – P, eller Hyper+P overalt|Nulstil – R, eller Hyper+R overalt|Skrifttype og farve|Mindre|Større|Skrifttype|Farve|Baggrund|ingen baggrund|helt dækkende|System|Afrundet|Mono|Hvid|Gul|Orange|Rød|Pink|Grøn|Cyan|Sort|optaget|Hyper+mellemrum|⌃⇧mellemrum|Omgang|Start/pause|Nulstil|Vis uret|Skjul uret|Afslut Deep Fitness Timer",
"de":"Schließen (über die Stoppuhr in der Menüleiste wieder einblenden)|Runde – Leertaste, oder überall Hyper+Leertaste|Start/Pause – P, oder überall Hyper+P|Zurücksetzen – R, oder überall Hyper+R|Schrift und Farbe|Kleiner|Größer|Schrift|Farbe|Hintergrund|kein Hintergrund|deckend|System|Abgerundet|Mono|Weiß|Gelb|Orange|Rot|Pink|Grün|Cyan|Schwarz|belegt|Hyper+Leertaste|⌃⇧Leertaste|Runde|Start/Pause|Zurücksetzen|Uhr einblenden|Uhr ausblenden|Deep Fitness Timer beenden",
"fr":"Fermer (réafficher depuis le chronomètre de la barre des menus)|Tour – Espace, ou Hyper+Espace partout|Démarrer/pause – P, ou Hyper+P partout|Réinitialiser – R, ou Hyper+R partout|Police et couleur|Plus petit|Plus grand|Police|Couleur|Arrière-plan|aucun arrière-plan|opaque|Système|Arrondie|Mono|Blanc|Jaune|Orange|Rouge|Rose|Vert|Cyan|Noir|déjà utilisé|Hyper+Espace|⌃⇧Espace|Tour|Démarrer/pause|Réinitialiser|Afficher le chrono|Masquer le chrono|Quitter Deep Fitness Timer",
"es":"Cerrar (vuelve a mostrarlo desde el cronómetro de la barra de menús)|Vuelta – Espacio, o Hyper+Espacio en cualquier lugar|Iniciar/pausa – P, o Hyper+P en cualquier lugar|Restablecer – R, o Hyper+R en cualquier lugar|Tipo de letra y color|Más pequeño|Más grande|Tipo de letra|Color|Fondo|sin fondo|opaco|Sistema|Redondeada|Mono|Blanco|Amarillo|Naranja|Rojo|Rosa|Verde|Cian|Negro|en uso|Hyper+Espacio|⌃⇧Espacio|Vuelta|Iniciar/pausa|Restablecer|Mostrar reloj|Ocultar reloj|Salir de Deep Fitness Timer",
"it":"Chiudi (mostralo di nuovo dal cronometro nella barra dei menu)|Giro – Spazio, o Hyper+Spazio ovunque|Avvia/pausa – P, o Hyper+P ovunque|Azzera – R, o Hyper+R ovunque|Font e colore|Più piccolo|Più grande|Font|Colore|Sfondo|nessuno sfondo|opaco|Sistema|Arrotondato|Mono|Bianco|Giallo|Arancione|Rosso|Rosa|Verde|Ciano|Nero|già in uso|Hyper+Spazio|⌃⇧Spazio|Giro|Avvia/pausa|Azzera|Mostra orologio|Nascondi orologio|Esci da Deep Fitness Timer",
"nl":"Sluiten (weer tonen via de stopwatch in de menubalk)|Ronde – spatie, of overal Hyper+spatie|Start/pauze – P, of overal Hyper+P|Herstel – R, of overal Hyper+R|Lettertype en kleur|Kleiner|Groter|Lettertype|Kleur|Achtergrond|geen achtergrond|dekkend|Systeem|Afgerond|Mono|Wit|Geel|Oranje|Rood|Roze|Groen|Cyaan|Zwart|bezet|Hyper+spatie|⌃⇧spatie|Ronde|Start/pauze|Herstel|Toon klok|Verberg klok|Stop Deep Fitness Timer",
"sv":"Stäng (visa igen från stoppuret i menyraden)|Varv – mellanslag, eller Hyper+mellanslag överallt|Starta/pausa – P, eller Hyper+P överallt|Nollställ – R, eller Hyper+R överallt|Typsnitt och färg|Mindre|Större|Typsnitt|Färg|Bakgrund|ingen bakgrund|täckande|System|Rundad|Mono|Vit|Gul|Orange|Röd|Rosa|Grön|Cyan|Svart|upptagen|Hyper+mellanslag|⌃⇧mellanslag|Varv|Starta/pausa|Nollställ|Visa klockan|Göm klockan|Avsluta Deep Fitness Timer",
"nb":"Lukk (vis igjen fra stoppeklokken i menylinjen)|Runde – mellomrom, eller Hyper+mellomrom overalt|Start/pause – P, eller Hyper+P overalt|Nullstill – R, eller Hyper+R overalt|Skrift og farge|Mindre|Større|Skrift|Farge|Bakgrunn|ingen bakgrunn|dekkende|System|Avrundet|Mono|Hvit|Gul|Oransje|Rød|Rosa|Grønn|Cyan|Svart|opptatt|Hyper+mellomrom|⌃⇧mellomrom|Runde|Start/pause|Nullstill|Vis klokken|Skjul klokken|Avslutt Deep Fitness Timer",
"fi":"Sulje (näytä uudelleen valikkorivin sekuntikellosta)|Kierros – välilyönti, tai Hyper+välilyönti kaikkialla|Käynnistä/tauko – P, tai Hyper+P kaikkialla|Nollaa – R, tai Hyper+R kaikkialla|Fontti ja väri|Pienempi|Suurempi|Fontti|Väri|Tausta|ei taustaa|peittävä|Järjestelmä|Pyöristetty|Mono|Valkoinen|Keltainen|Oranssi|Punainen|Pinkki|Vihreä|Syaani|Musta|varattu|Hyper+välilyönti|⌃⇧välilyönti|Kierros|Käynnistä/tauko|Nollaa|Näytä kello|Piilota kello|Lopeta Deep Fitness Timer",
"pt-BR":"Fechar (mostre de novo pelo cronômetro na barra de menus)|Volta – Espaço, ou Hyper+Espaço em qualquer lugar|Iniciar/pausar – P, ou Hyper+P em qualquer lugar|Zerar – R, ou Hyper+R em qualquer lugar|Fonte e cor|Menor|Maior|Fonte|Cor|Fundo|sem fundo|opaco|Sistema|Arredondada|Mono|Branco|Amarelo|Laranja|Vermelho|Rosa|Verde|Ciano|Preto|em uso|Hyper+Espaço|⌃⇧Espaço|Volta|Iniciar/pausar|Zerar|Mostrar relógio|Ocultar relógio|Encerrar Deep Fitness Timer",
"pt-PT":"Fechar (volte a mostrar a partir do cronómetro na barra de menus)|Volta – Espaço, ou Hyper+Espaço em qualquer lado|Iniciar/pausa – P, ou Hyper+P em qualquer lado|Repor – R, ou Hyper+R em qualquer lado|Tipo de letra e cor|Mais pequeno|Maior|Tipo de letra|Cor|Fundo|sem fundo|opaco|Sistema|Arredondado|Mono|Branco|Amarelo|Laranja|Vermelho|Rosa|Verde|Ciano|Preto|em uso|Hyper+Espaço|⌃⇧Espaço|Volta|Iniciar/pausa|Repor|Mostrar relógio|Ocultar relógio|Sair de Deep Fitness Timer",
"pl":"Zamknij (pokaż ponownie ze stopera na pasku menu)|Okrążenie – spacja, lub Hyper+spacja wszędzie|Start/pauza – P, lub Hyper+P wszędzie|Zeruj – R, lub Hyper+R wszędzie|Czcionka i kolor|Mniejszy|Większy|Czcionka|Kolor|Tło|brak tła|kryjące|Systemowa|Zaokrąglona|Mono|Biały|Żółty|Pomarańczowy|Czerwony|Różowy|Zielony|Cyjan|Czarny|zajęty|Hyper+spacja|⌃⇧spacja|Okrążenie|Start/pauza|Zeruj|Pokaż zegar|Ukryj zegar|Zakończ Deep Fitness Timer",
"cs":"Zavřít (znovu zobrazíte stopkami na řádku nabídek)|Kolo – mezerník, nebo všude Hyper+mezerník|Start/pauza – P, nebo všude Hyper+P|Vynulovat – R, nebo všude Hyper+R|Písmo a barva|Menší|Větší|Písmo|Barva|Pozadí|bez pozadí|neprůhledné|Systémové|Zaoblené|Mono|Bílá|Žlutá|Oranžová|Červená|Růžová|Zelená|Azurová|Černá|obsazeno|Hyper+mezerník|⌃⇧mezerník|Kolo|Start/pauza|Vynulovat|Zobrazit hodiny|Skrýt hodiny|Ukončit Deep Fitness Timer",
"sk":"Zavrieť (znova zobrazíte stopkami na lište ponúk)|Kolo – medzerník, alebo všade Hyper+medzerník|Štart/pauza – P, alebo všade Hyper+P|Vynulovať – R, alebo všade Hyper+R|Písmo a farba|Menšie|Väčšie|Písmo|Farba|Pozadie|bez pozadia|nepriehľadné|Systémové|Zaoblené|Mono|Biela|Žltá|Oranžová|Červená|Ružová|Zelená|Azúrová|Čierna|obsadené|Hyper+medzerník|⌃⇧medzerník|Kolo|Štart/pauza|Vynulovať|Zobraziť hodiny|Skryť hodiny|Ukončiť Deep Fitness Timer",
"hu":"Bezárás (a menüsor stopperével jeleníthető meg újra)|Kör – szóköz, vagy bárhol Hyper+szóköz|Indítás/szünet – P, vagy bárhol Hyper+P|Nullázás – R, vagy bárhol Hyper+R|Betűtípus és szín|Kisebb|Nagyobb|Betűtípus|Szín|Háttér|nincs háttér|átlátszatlan|Rendszer|Lekerekített|Mono|Fehér|Sárga|Narancs|Piros|Rózsaszín|Zöld|Cián|Fekete|foglalt|Hyper+szóköz|⌃⇧szóköz|Kör|Indítás/szünet|Nullázás|Óra megjelenítése|Óra elrejtése|Kilépés a Deep Fitness Timerből",
"ro":"Închide (reafișează din cronometrul din bara de meniu)|Tur – Spațiu, sau Hyper+Spațiu oriunde|Pornește/pauză – P, sau Hyper+P oriunde|Resetează – R, sau Hyper+R oriunde|Font și culoare|Mai mic|Mai mare|Font|Culoare|Fundal|fără fundal|opac|Sistem|Rotunjit|Mono|Alb|Galben|Portocaliu|Roșu|Roz|Verde|Cyan|Negru|ocupat|Hyper+Spațiu|⌃⇧Spațiu|Tur|Pornește/pauză|Resetează|Afișează ceasul|Ascunde ceasul|Ieși din Deep Fitness Timer",
"hr":"Zatvori (ponovno prikaži preko štoperice u traci izbornika)|Krug – razmaknica, ili Hyper+razmaknica bilo gdje|Pokreni/pauza – P, ili Hyper+P bilo gdje|Poništi – R, ili Hyper+R bilo gdje|Font i boja|Manje|Veće|Font|Boja|Pozadina|bez pozadine|neprozirno|Sustav|Zaobljeni|Mono|Bijela|Žuta|Narančasta|Crvena|Ružičasta|Zelena|Cijan|Crna|zauzeto|Hyper+razmaknica|⌃⇧razmaknica|Krug|Pokreni/pauza|Poništi|Prikaži sat|Sakrij sat|Zatvori Deep Fitness Timer",
"sl":"Zapri (znova prikaži prek štoparice v menijski vrstici)|Krog – preslednica, ali Hyper+preslednica kjerkoli|Začni/premor – P, ali Hyper+P kjerkoli|Ponastavi – R, ali Hyper+R kjerkoli|Pisava in barva|Manjše|Večje|Pisava|Barva|Ozadje|brez ozadja|neprosojno|Sistemska|Zaobljena|Mono|Bela|Rumena|Oranžna|Rdeča|Roza|Zelena|Cian|Črna|zasedeno|Hyper+preslednica|⌃⇧preslednica|Krog|Začni/premor|Ponastavi|Pokaži uro|Skrij uro|Zapri Deep Fitness Timer",
"ca":"Tanca (torna-ho a mostrar des del cronòmetre de la barra de menús)|Volta – Espai, o Hyper+Espai a qualsevol lloc|Inicia/pausa – P, o Hyper+P a qualsevol lloc|Restableix – R, o Hyper+R a qualsevol lloc|Tipus de lletra i color|Més petit|Més gran|Tipus de lletra|Color|Fons|sense fons|opac|Sistema|Arrodonida|Mono|Blanc|Groc|Taronja|Vermell|Rosa|Verd|Cian|Negre|en ús|Hyper+Espai|⌃⇧Espai|Volta|Inicia/pausa|Restableix|Mostra el rellotge|Amaga el rellotge|Surt de Deep Fitness Timer",
"ru":"Закрыть (снова показать через секундомер в строке меню)|Круг – пробел, или Hyper+пробел где угодно|Старт/пауза – P, или Hyper+P где угодно|Сброс – R, или Hyper+R где угодно|Шрифт и цвет|Меньше|Больше|Шрифт|Цвет|Фон|без фона|непрозрачный|Системный|Скруглённый|Моно|Белый|Жёлтый|Оранжевый|Красный|Розовый|Зелёный|Голубой|Чёрный|занято|Hyper+пробел|⌃⇧пробел|Круг|Старт/пауза|Сброс|Показать часы|Скрыть часы|Завершить Deep Fitness Timer",
"uk":"Закрити (знову показати через секундомір у смузі меню)|Коло – пробіл, або Hyper+пробіл будь-де|Старт/пауза – P, або Hyper+P будь-де|Скинути – R, або Hyper+R будь-де|Шрифт і колір|Менше|Більше|Шрифт|Колір|Тло|без тла|непрозоре|Системний|Заокруглений|Моно|Білий|Жовтий|Помаранчевий|Червоний|Рожевий|Зелений|Блакитний|Чорний|зайнято|Hyper+пробіл|⌃⇧пробіл|Коло|Старт/пауза|Скинути|Показати годинник|Сховати годинник|Вийти з Deep Fitness Timer",
"el":"Κλείσιμο (εμφανίστε ξανά από το χρονόμετρο στη γραμμή μενού)|Γύρος – Διάστημα, ή Hyper+Διάστημα παντού|Έναρξη/παύση – P, ή Hyper+P παντού|Επαναφορά – R, ή Hyper+R παντού|Γραμματοσειρά και χρώμα|Μικρότερο|Μεγαλύτερο|Γραμματοσειρά|Χρώμα|Φόντο|χωρίς φόντο|αδιαφανές|Σύστημα|Στρογγυλεμένη|Mono|Λευκό|Κίτρινο|Πορτοκαλί|Κόκκινο|Ροζ|Πράσινο|Κυανό|Μαύρο|σε χρήση|Hyper+Διάστημα|⌃⇧Διάστημα|Γύρος|Έναρξη/παύση|Επαναφορά|Εμφάνιση ρολογιού|Απόκρυψη ρολογιού|Έξοδος από Deep Fitness Timer",
"tr":"Kapat (menü çubuğundaki kronometreden yeniden göster)|Tur – Boşluk, veya her yerde Hyper+Boşluk|Başlat/duraklat – P, veya her yerde Hyper+P|Sıfırla – R, veya her yerde Hyper+R|Yazı tipi ve renk|Daha küçük|Daha büyük|Yazı tipi|Renk|Arka plan|arka plan yok|opak|Sistem|Yuvarlak|Mono|Beyaz|Sarı|Turuncu|Kırmızı|Pembe|Yeşil|Camgöbeği|Siyah|kullanımda|Hyper+Boşluk|⌃⇧Boşluk|Tur|Başlat/duraklat|Sıfırla|Saati göster|Saati gizle|Deep Fitness Timer’dan çık",
"ar":"إغلاق (أظهِره مجددًا من ساعة الإيقاف في شريط القوائم)|لفة – مسافة، أو Hyper+مسافة في أي مكان|بدء/إيقاف مؤقت – P، أو Hyper+P في أي مكان|إعادة تعيين – R، أو Hyper+R في أي مكان|الخط واللون|أصغر|أكبر|الخط|اللون|الخلفية|بلا خلفية|معتمة|النظام|مستدير|أحادي المسافة|أبيض|أصفر|برتقالي|أحمر|وردي|أخضر|سماوي|أسود|مستخدَم|Hyper+مسافة|⌃⇧مسافة|لفة|بدء/إيقاف مؤقت|إعادة تعيين|إظهار الساعة|إخفاء الساعة|إنهاء Deep Fitness Timer",
"he":"סגירה (להצגה מחדש דרך שעון העצר בשורת התפריטים)|הקפה – רווח, או Hyper+רווח מכל מקום|התחלה/השהיה – P, או Hyper+P מכל מקום|איפוס – R, או Hyper+R מכל מקום|גופן וצבע|קטן יותר|גדול יותר|גופן|צבע|רקע|ללא רקע|אטום|מערכת|מעוגל|Mono|לבן|צהוב|כתום|אדום|ורוד|ירוק|ציאן|שחור|תפוס|Hyper+רווח|⌃⇧רווח|הקפה|התחלה/השהיה|איפוס|הצגת השעון|הסתרת השעון|יציאה מ-Deep Fitness Timer",
"hi":"बंद करें (मेनू बार में स्टॉपवॉच से फिर दिखाएँ)|लैप – स्पेस, या कहीं भी Hyper+स्पेस|शुरू/रोकें – P, या कहीं भी Hyper+P|रीसेट – R, या कहीं भी Hyper+R|फ़ॉन्ट और रंग|छोटा|बड़ा|फ़ॉन्ट|रंग|बैकग्राउंड|कोई बैकग्राउंड नहीं|अपारदर्शी|सिस्टम|गोलाकार|मोनो|सफ़ेद|पीला|नारंगी|लाल|गुलाबी|हरा|सियान|काला|उपयोग में|Hyper+स्पेस|⌃⇧स्पेस|लैप|शुरू/रोकें|रीसेट|घड़ी दिखाएँ|घड़ी छिपाएँ|Deep Fitness Timer बंद करें",
"th":"ปิด (แสดงอีกครั้งได้จากนาฬิกาจับเวลาในแถบเมนู)|รอบ – Space หรือ Hyper+Space จากทุกที่|เริ่ม/หยุดชั่วคราว – P หรือ Hyper+P จากทุกที่|รีเซ็ต – R หรือ Hyper+R จากทุกที่|ฟอนต์และสี|เล็กลง|ใหญ่ขึ้น|ฟอนต์|สี|พื้นหลัง|ไม่มีพื้นหลัง|ทึบ|ระบบ|มน|โมโน|ขาว|เหลือง|ส้ม|แดง|ชมพู|เขียว|ฟ้าอมเขียว|ดำ|ถูกใช้อยู่|Hyper+Space|⌃⇧Space|รอบ|เริ่ม/หยุดชั่วคราว|รีเซ็ต|แสดงนาฬิกา|ซ่อนนาฬิกา|ออกจาก Deep Fitness Timer",
"vi":"Đóng (hiện lại từ đồng hồ bấm giờ trên thanh menu)|Vòng – Phím cách, hoặc Hyper+Phím cách ở mọi nơi|Bắt đầu/tạm dừng – P, hoặc Hyper+P ở mọi nơi|Đặt lại – R, hoặc Hyper+R ở mọi nơi|Phông chữ và màu|Nhỏ hơn|Lớn hơn|Phông chữ|Màu|Nền|không có nền|đục|Hệ thống|Bo tròn|Mono|Trắng|Vàng|Cam|Đỏ|Hồng|Xanh lá|Lục lam|Đen|đã dùng|Hyper+Phím cách|⌃⇧Phím cách|Vòng|Bắt đầu/tạm dừng|Đặt lại|Hiện đồng hồ|Ẩn đồng hồ|Thoát Deep Fitness Timer",
"id":"Tutup (tampilkan lagi dari stopwatch di bar menu)|Putaran – Spasi, atau Hyper+Spasi di mana saja|Mulai/jeda – P, atau Hyper+P di mana saja|Atur ulang – R, atau Hyper+R di mana saja|Font dan warna|Lebih kecil|Lebih besar|Font|Warna|Latar|tanpa latar|pekat|Sistem|Membulat|Mono|Putih|Kuning|Oranye|Merah|Merah muda|Hijau|Sian|Hitam|sudah dipakai|Hyper+Spasi|⌃⇧Spasi|Putaran|Mulai/jeda|Atur ulang|Tampilkan jam|Sembunyikan jam|Keluar dari Deep Fitness Timer",
"ms":"Tutup (tunjukkan semula dari jam randik di bar menu)|Pusingan – Ruang, atau Hyper+Ruang di mana-mana|Mula/jeda – P, atau Hyper+P di mana-mana|Set semula – R, atau Hyper+R di mana-mana|Fon dan warna|Lebih kecil|Lebih besar|Fon|Warna|Latar belakang|tiada latar belakang|legap|Sistem|Bulat|Mono|Putih|Kuning|Jingga|Merah|Merah jambu|Hijau|Sian|Hitam|sudah digunakan|Hyper+Ruang|⌃⇧Ruang|Pusingan|Mula/jeda|Set semula|Tunjukkan jam|Sembunyikan jam|Keluar Deep Fitness Timer",
"ja":"閉じる（メニューバーのストップウォッチから再表示できます）|ラップ – スペース、またはどこでも Hyper+スペース|開始/一時停止 – P、またはどこでも Hyper+P|リセット – R、またはどこでも Hyper+R|フォントと色|小さく|大きく|フォント|色|背景|背景なし|不透明|システム|丸ゴシック|等幅|白|黄|オレンジ|赤|ピンク|緑|シアン|黒|使用中|Hyper+スペース|⌃⇧スペース|ラップ|開始/一時停止|リセット|時計を表示|時計を隠す|Deep Fitness Timer を終了",
"ko":"닫기(메뉴 막대의 스톱워치에서 다시 표시)|랩 – Space, 또는 어디서나 Hyper+Space|시작/일시정지 – P, 또는 어디서나 Hyper+P|재설정 – R, 또는 어디서나 Hyper+R|서체 및 색상|작게|크게|서체|색상|배경|배경 없음|불투명|시스템|둥근꼴|고정폭|흰색|노란색|주황색|빨간색|분홍색|초록색|청록색|검은색|사용 중|Hyper+Space|⌃⇧Space|랩|시작/일시정지|재설정|시계 보기|시계 가리기|Deep Fitness Timer 종료",
"zh-Hans":"关闭（可从菜单栏的秒表再次显示）|计圈 – 空格键，或在任意位置按 Hyper+空格键|开始/暂停 – P，或在任意位置按 Hyper+P|复位 – R，或在任意位置按 Hyper+R|字体和颜色|缩小|放大|字体|颜色|背景|无背景|不透明|系统|圆体|等宽|白色|黄色|橙色|红色|粉色|绿色|青色|黑色|已被占用|Hyper+空格键|⌃⇧空格键|计圈|开始/暂停|复位|显示时钟|隐藏时钟|退出 Deep Fitness Timer",
"zh-Hant":"關閉（可從選單列的碼錶再次顯示）|計圈 – 空白鍵，或在任何地方按 Hyper+空白鍵|開始/暫停 – P，或在任何地方按 Hyper+P|重置 – R，或在任何地方按 Hyper+R|字體和顏色|縮小|放大|字體|顏色|背景|無背景|不透明|系統|圓體|等寬|白色|黃色|橙色|紅色|粉紅色|綠色|青色|黑色|已被佔用|Hyper+空白鍵|⌃⇧空白鍵|計圈|開始/暫停|重置|顯示時鐘|隱藏時鐘|結束 Deep Fitness Timer",
}
T["fr-CA"] = T["fr"]
T["zh-HK"] = T["zh-Hant"]
T["es-419"] = T["es"].replace("Tipo de letra y color","Fuente y color").replace("|Tipo de letra|","|Fuente|")
brit = "|".join(KEYS)
T["en-GB"] = brit; T["en-AU"] = brit
T["en"] = brit.replace("Font and colour","Font and color").replace("|Colour|","|Color|")
# Later keys: (Shortcut, Record a new shortcut…, Press the new shortcut – Esc cancels); "Space" comes from "Hyper+Space".
NEW_KEYS = ["Shortcut", "Record a new shortcut…", "Press the new shortcut – Esc cancels", "Show on all desktops"]
NEW = {
"da":"Genvej|Optag ny genvej…|Tryk den nye genvej – Esc fortryder",
"de":"Kurzbefehl|Neuen Kurzbefehl aufnehmen …|Neuen Kurzbefehl drücken – Esc bricht ab",
"fr":"Raccourci|Enregistrer un nouveau raccourci…|Appuyez sur le nouveau raccourci – Échap pour annuler",
"es":"Atajo|Grabar un atajo nuevo…|Pulsa el atajo nuevo – Esc para cancelar",
"es-419":"Atajo|Grabar un atajo nuevo…|Presiona el atajo nuevo – Esc para cancelar",
"it":"Abbreviazione|Registra una nuova abbreviazione…|Premi la nuova abbreviazione – Esc per annullare",
"nl":"Toetscombinatie|Nieuwe toetscombinatie opnemen…|Druk op de nieuwe toetscombinatie – Esc annuleert",
"sv":"Kortkommando|Spela in nytt kortkommando …|Tryck på det nya kortkommandot – Esc avbryter",
"nb":"Snarvei|Ta opp ny snarvei …|Trykk den nye snarveien – Esc avbryter",
"fi":"Pikanäppäin|Tallenna uusi pikanäppäin…|Paina uutta pikanäppäintä – Esc peruu",
"pt-BR":"Atalho|Gravar novo atalho…|Pressione o novo atalho – Esc cancela",
"pt-PT":"Atalho|Gravar novo atalho…|Prima o novo atalho – Esc cancela",
"pl":"Skrót|Nagraj nowy skrót…|Naciśnij nowy skrót – Esc anuluje",
"cs":"Zkratka|Nahrát novou zkratku…|Stiskněte novou zkratku – Esc zruší",
"sk":"Skratka|Nahrať novú skratku…|Stlačte novú skratku – Esc zruší",
"hu":"Billentyűparancs|Új billentyűparancs rögzítése…|Nyomja le az új billentyűparancsot – Esc: mégse",
"ro":"Scurtătură|Înregistrează o scurtătură nouă…|Apasă scurtătura nouă – Esc anulează",
"hr":"Prečac|Snimi novi prečac…|Pritisnite novi prečac – Esc poništava",
"sl":"Bližnjica|Posnemi novo bližnjico …|Pritisnite novo bližnjico – Esc prekliče",
"ca":"Drecera|Enregistra una drecera nova…|Prem la drecera nova – Esc per cancel·lar",
"ru":"Сочетание клавиш|Записать новое сочетание…|Нажмите новое сочетание – Esc для отмены",
"uk":"Сполучення клавіш|Записати нове сполучення…|Натисніть нове сполучення – Esc скасовує",
"el":"Συντόμευση|Καταγραφή νέας συντόμευσης…|Πατήστε τη νέα συντόμευση – Esc για ακύρωση",
"tr":"Kısayol|Yeni kısayol kaydet…|Yeni kısayola basın – Esc iptal eder",
"ar":"الاختصار|تسجيل اختصار جديد…|اضغط الاختصار الجديد – Esc للإلغاء",
"he":"קיצור מקשים|הקלטת קיצור חדש…|יש להקיש את הקיצור החדש – Esc לביטול",
"hi":"शॉर्टकट|नया शॉर्टकट रिकॉर्ड करें…|नया शॉर्टकट दबाएँ – रद्द करने के लिए Esc",
"th":"ปุ่มลัด|บันทึกปุ่มลัดใหม่…|กดปุ่มลัดใหม่ – Esc เพื่อยกเลิก",
"vi":"Phím tắt|Ghi phím tắt mới…|Nhấn phím tắt mới – Esc để hủy",
"id":"Pintasan|Rekam pintasan baru…|Tekan pintasan baru – Esc untuk batal",
"ms":"Pintasan|Rakam pintasan baharu…|Tekan pintasan baharu – Esc untuk batal",
"ja":"ショートカット|新しいショートカットを記録…|新しいショートカットを押してください – Esc でキャンセル",
"ko":"단축키|새 단축키 기록…|새 단축키를 누르십시오 – Esc로 취소",
"zh-Hans":"快捷键|录制新快捷键…|按下新快捷键 – 按 Esc 取消",
"zh-Hant":"快速鍵|錄製新的快速鍵…|按下新的快速鍵 – 按 Esc 取消",
}
ALL = {'da': 'Vis på alle skriveborde', 'de': 'Auf allen Schreibtischen zeigen', 'fr': 'Afficher sur tous les bureaux', 'es': 'Mostrar en todos los escritorios', 'es-419': 'Mostrar en todos los escritorios', 'it': 'Mostra su tutte le scrivanie', 'nl': 'Op alle bureaubladen tonen', 'sv': 'Visa på alla skrivbord', 'nb': 'Vis på alle skrivebord', 'fi': 'Näytä kaikilla työpöydillä', 'pt-BR': 'Mostrar em todas as mesas', 'pt-PT': 'Mostrar em todas as secretárias', 'pl': 'Pokazuj na wszystkich biurkach', 'cs': 'Zobrazit na všech plochách', 'sk': 'Zobraziť na všetkých plochách', 'hu': 'Megjelenítés minden íróasztalon', 'ro': 'Afișează pe toate birourile', 'hr': 'Prikaži na svim radnim površinama', 'sl': 'Prikaži na vseh namizjih', 'ca': 'Mostra a tots els escriptoris', 'ru': 'Показывать на всех рабочих столах', 'uk': 'Показувати на всіх робочих столах', 'el': 'Εμφάνιση σε όλες τις επιφάνειες εργασίας', 'tr': 'Tüm masaüstlerinde göster', 'ar': 'العرض على كل أسطح المكتب', 'he': 'הצגה בכל שולחנות העבודה', 'hi': 'सभी डेस्कटॉप पर दिखाएँ', 'th': 'แสดงบนเดสก์ท็อปทั้งหมด', 'vi': 'Hiển thị trên mọi màn hình nền', 'id': 'Tampilkan di semua desktop', 'ms': 'Tunjukkan pada semua desktop', 'ja': 'すべてのデスクトップに表示', 'ko': '모든 데스크탑에 표시', 'zh-Hans': '在所有桌面上显示', 'zh-Hant': '在所有桌面上顯示'}
for k, v in ALL.items(): NEW[k] += "|" + v
NEW["fr-CA"] = NEW["fr"]; NEW["zh-HK"] = NEW["zh-Hant"]
for e in ("en", "en-GB", "en-AU"): NEW[e] = "|".join(NEW_KEYS)
# Keys no longer used by the app.
DROP = {"Lap – Space, or Hyper+Space anywhere", "Start/pause – P, or Hyper+P anywhere", "Reset – R, or Hyper+R anywhere", "Hyper+Space", "⌃⇧Space"}

out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Resources")
esc = lambda x: x.replace("\\","\\\\").replace('"','\\"')
for lang, line in T.items():
    vals = line.split("|")
    assert len(vals) == len(KEYS), (lang, len(vals))
    pairs = dict(zip(KEYS, vals))
    space = pairs["Hyper+Space"].split("+", 1)[1]
    extra = NEW[lang].split("|")
    assert len(extra) == len(NEW_KEYS), lang
    keys = [k for k in KEYS if k not in DROP] + NEW_KEYS + ["Space"]
    vals = [pairs[k] for k in KEYS if k not in DROP] + extra + [space]
    d = os.path.join(out, lang + ".lproj"); os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, "Localizable.strings"), "w", encoding="utf-8") as f:
        f.write("/* Deep Fitness Timer */\n")
        for k, v in zip(keys, vals): f.write(f'"{esc(k)}" = "{esc(v)}";\n')
print(len(T), "languages")
