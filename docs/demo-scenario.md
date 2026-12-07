# Larpo - scenario za snimanje demonstracije

**Ciljno trajanje 7 min 40 s.** Scenario je podeljen na kadrove koji mogu da se snime i spoje pojedinačno. Tekst u polju „Naracija” može da se pročita ili da se koristi kao smernica za govor.

## Priprema pre prvog kadra

- Pokreni API i PostgreSQL prema README-u. Proveri da trkač i gost koriste isti API. Na iOS Simulatoru podrazumevana adresa je `http://localhost:4000`. Za gostujući prikaz može da posluži posebna, neprijavljena sesija veb aplikacije.
- Pripremi sintetički nalog **Demo Trkač**, startni broj **52041** i distancu **10K**. Koristi slobodan broj ako je ovaj već zauzet. Unos lozinke preskoči u snimku. Režim **Try the demo** koristi se samo u završnom kadru.
- U simulatoru postavi probnu lokaciju u Beogradu blizu **44.8162, 20.4603**. Drugu tačku postavi na primer na **44.8164, 20.4603** i isprobaj prelaz nekoliko sekundi posle uključivanja deljenja. Trkački ekran treba da ostane u prvom planu dok gost čeka ažuriranje.
- Isprobaj ceo tok u posebnoj test bazi. Podesi veličinu snimka tako da se čitaju kontrole, čas pregleda i oznake na mapi. Koristi isključivo demonstracione lokacije i naloge.

## Kadar po kadar

### 00:00-00:35 · Uvod

**Na ekranu** Početni ekran, naziv Larpo i opcije **Log in**, **Create account** i **Friends & family**. Kursor zadrži nad opcijom za goste, zatim pređi na kreiranje naloga.

**Naracija** „Larpo je aplikacija za Beogradski maraton. Trkač može da prati svoju putanju i tempo, a prijatelji mogu da vide gde je tokom trke ako im podeli lokaciju. Posle trke rezultat ostaje u istoriji.”

### 00:35-01:25 · Nalog i provera forme

**Na ekranu** Uđi u **Create account**, popuni ime i privremeno unesi slovo u polje za startni broj. Prikaži poruku ako platforma dozvoljava taj unos. Alternativno pokušaj slanje sa praznim brojem. Zatim upiši **52041**, odaberi **10K**, završi registraciju i na ekranu za avatar izaberi **Save and enter race**.

**Naracija** „Na registraciji upisujem ime i startni broj i biram distancu. Aplikacija proverava broj pre slanja. Prijava trkača koristi i lozinku. Na sledećem ekranu biram kako će izgledati moj startni broj.”

### 01:25-02:30 · GPS trka trkača

**Na ekranu** Na tabu **Run** izaberi **Start GPS run** i odobri lokaciju ako se pojavi zahtev. Prikaži status trke, vreme, tempo i mapu. U početku ostavi **Share live location** isključeno. Pomeri simuliranu lokaciju jednom i zadrži ekran nekoliko sekundi.

**Naracija** „Pokrećem GPS trku. Na mapi vidim položaj i snimljenu putanju, uz vreme i tempo. Podaci se čuvaju na serveru dok je aplikacija otvorena. Ovde koristim simuliranu lokaciju u Beogradu da bi se tok mogao ponoviti.”

### 02:30-03:35 · Gost i deljenje lokacije

**Na ekranu** Prikaži gostujuću sesiju pored trkačke ili napravi rez između njih. Gost bira **Friends & family**, unosi **Demo Trkač** i **52041**, pa bira **Track runner**. Pokaži čekanje dok je deljenje isključeno. U trkačkoj sesiji uključi **Share live location** i promeni simuliranu lokaciju. Sačekaj da gost dobije iglu i vreme poslednjeg očitavanja.

**Naracija** „Gostu su dovoljni puno ime i startni broj. Dok je deljenje isključeno, prikaz čeka. Kada trkač uključi deljenje i stigne nova tačka, gost vidi samo trenutnu lokaciju i vreme poslednjeg ažuriranja.”

### 03:35-04:55 · Završetak i istorija

**Na ekranu** Izaberi **Stop run**, pa u gostujućoj sesiji sačekaj sledeće osvežavanje. Na trkačkom uređaju otvori meni preko startnog broja pa **Account → Run history**. Otvori upravo snimljenu trku i pokaži mapu i statistiku. Izaberi **Rename run**, upiši **Krug kroz centar** i sačuvaj uz **Save title**. Vrati se na listu da se vidi novi naziv. Ponovo otvori zapis i za testni zapis izaberi **Delete run → Delete permanently**. Pokaži rezultat u istoriji.

**Naracija** „Završetkom trke gasi se deljenje. Sačuvani zapis mogu da otvorim iz istorije i promenim mu naziv. Kada obrišem završenu probnu trku, uklanjaju se zapis i snimljena putanja, a zbirni podaci se osvežavaju.”

### 04:55-06:00 · Staza, oznake i rang

**Na ekranu** Otvori **Route**, udalji mapu pa približi deo staze kod centra Beograda. Pokaži pregled trase i čitljivu oznaku pri odgovarajućem zumu. Zatim pokaži **Leaderboard** i kroz **Account** profil i **Friends on course**. Ako koristiš podatke iz demonstracione baze, potraži **Marko Jović**, broj **7**.

**Naracija** „Na Route tabu vidim trasu i preostalu distancu. Pomoćne oznake ne zaklanjaju kartu kada gledam širu oblast. Rang lista prikazuje redosled trkača, a na profilu se vidi napredak. Iz profila mogu i da pronađem druge trkače.”

### 06:00-07:05 · Orijentacija i povratne informacije

**Na ekranu** Otvori **Settings**, rotiraj simulator i pomeri prikaz do **Send feedback**. U formi izaberi **Suggest an improvement**, unesi poruku „Demo predlog: dodati filter trka po datumu.” i pritisni **Send feedback**. Zadrži potvrdu da je poruka poslata.

**Naracija** „Na kratkom ekranu i u pejzažnoj orijentaciji mogu da pomerim sadržaj i dođem do podešavanja. Prijavljeni trkač može da prijavi grešku ili predloži izmenu. Ova demonstraciona poruka je sačuvana u bazi.”

### 07:05-07:40 · Lokalni demo i završetak

**Na ekranu** Vrati se na početni ekran i izaberi **Try the demo**. Pokaži simulirano kretanje i završi kadrom sa nazivom aplikacije i adresom [GitHub repozitorijuma](https://github.com/NikolaKNS/Larpo-HZS).

**Naracija** „Lokalni demo je tu za brz pregled aplikacije uz pripremljene podatke, bez prave GPS trke. Larpo povezuje trkača, njegovu istoriju aktivnosti i ljude koji ga prate na stazi.”

## Poseban kadar za proveru Apple Maps

Za snimanje koristi Mac sa Xcode-om i pokrenutim iOS Simulatorom. Pokreni API prema uputstvu iz README-a. Iz direktorijuma `mobile` pripremi Expo direktorijum, ukloni generisani `ios/build` i pokreni čistu iOS verziju.

```bash
mkdir -p "$HOME/.expo"
rm -rf -- ios/build
npx expo prebuild --clean --platform ios
npx expo run:ios
```

Otvori **Run**, približi mapu na centar Beograda i sačekaj da se učitaju ulice i trasa. Proveri da je vidljiva oznaka Apple mape. Proveri i **Route** i detalj sačuvane trke. Za prilog u pull requestu napravi sliku direktno iz simulatora.

```bash
xcrun simctl io booted screenshot /tmp/larpo-run-apple-maps.png
```
