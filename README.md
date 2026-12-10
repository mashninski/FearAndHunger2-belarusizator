# Fear & Hunger 2: Termina па-беларуску

Поўны неафіцыйны пераклад гульні **[Fear & Hunger 2: Termina](https://store.steampowered.com/app/2171440/)** на беларускую мову (афіцыйны правапіс, правілы 2008 г.). Перакладзены ўвесь тэкст (≈202 500 англійскіх слоў) і надпісы на частцы малюнкаў. Жорсткасць, мат і чорны гумар не змякчаліся. Ёсць і [пераклад першай Fear & Hunger](https://github.com/mashninski/FearAndHunger-belarusizatar) з тымі ж імёнамі і тэрмінамі.

**Версія перакладу:** 1.4 · **Гульня:** Steam build 10443051 (1.9.1), Windows · **[⬇️ Спампаваць](https://github.com/mashninski/FearAndHunger2-belarusizatar/releases/latest/download/FearAndHunger2_Belarusian_v1.4.zip)** (3,3 МБ)

<br>

### Як усталяваць

1. Спампуй архіў і распакуй у любую папку (лепш не ў папку гульні).
2. Зачыні гульню і двойчы пстрыкні `Install.bat`. Усталёўшчык сам знойдзе гульню ў Steam. Калі не знойдзе, спытае папку з `Game.exe` (Steam: правая кнопка на гульні → Кіраванне → Праглядзець лакальныя файлы).
3. Запусці гульню і на тытульным экране выберы Language → «Беларуская». Гульня перазапусціцца па-беларуску.

Мову змяняй толькі на тытульным экране. Назад на англійскую: Мова → English.

<br>

### Што змяняецца ў папцы гульні

Дадаецца плагін `www\js\plugins\FH2_BelarusianDraft.js`, у канец `www\js\plugins.js` дапісваецца адзін радок. Арыгінальныя файлы не перапісваюцца, захаванні не чапаюцца. Рэзервовая копія `plugins.js` і журнал — у `%LOCALAPPDATA%\FH2-Belarusian`.

<br>

### Калі нешта не так

- **«Доступ забаронены».** Гульня ў `C:\Program Files (x86)`: запусці `Install.bat` (ці `Remove.bat`, `Reapply.bat`) ад імя адміністратара.
- **SmartScreen ці антывірус папярэджвае пра скрыпты.** Так бывае са скрыптамі з інтэрнэту. `patch.ps1` можна прачытаць у Нататніку. У SmartScreen: «Падрабязней» → «Выканаць у любым выпадку».
- **На тытульным экране няма пункта Language.** Steam вярнуў арыгінальныя файлы пасля абнаўлення ці праверкі цэласнасці. Запусці `Reapply.bat`.
- **Усталёўшчык адмаўляецца працаваць.** Версія гульні не build 10443051. Нічога не мяняецца, трэба дачакацца новай версіі перакладу. `Check.bat` паказвае, ці сумяшчальная гульня і ці ўсталяваны пераклад.
- **Steam Deck / Linux.** Не правяралася: усталёўшчык зроблены для Windows.

<br>

### Як выдаліць

Зачыні гульню і двойчы пстрыкні `Remove.bat`. Гульня вернецца да арыгінальнага стану, захаванні застануцца.

<br>

### Загадкі з уводам тэксту

Пусты скрутак і пытанні Новым багам прымаюць адказы і па-беларуску (як у перакладзе), і па-англійску. «Шыбеніца» засталася з лацінскімі літарамі і англійскім словам, як у арыгінале (у гульні ёсць падказка).

<br>

### Вядомыя абмежаванні

- Частка графікі па-англійску: літары «DAY N» (з беларускім субтытрам), шыльды, плакат «The Awakening», стужкі «Birth of a GOD / Death of Innocence», вокладкі кніг, назва бара, дробныя назвы вуліц. Каб перамаляваць іх, трэба было б распаўсюджваць арыгінальныя малюнкі гульні.
- 7 радкоў рытуальнага кола наўмысна не перакладзены і паказваюцца як `********`: там апісаны сэксуальныя дзеянні з дзецьмі-дэманамі і з асобай, якая не дае згоды. Выбары і логіка захаваныя, гульня праходзіцца.
- Поўнага праходжання гульні не было. Памылкі пішы ў [Issues](https://github.com/mashninski/FearAndHunger2-belarusizatar/issues): месца ў гульні, цытата, па магчымасці скрыншот.

<br>

### Па-расейску / In English

<details>
<summary>Как установить</summary>

1. Скачайте архив по ссылке «Спампаваць» выше и распакуйте в любую папку (лучше не в папку игры).
2. Закройте игру и дважды щёлкните `Install.bat`. Установщик сам найдёт игру в Steam или спросит папку с `Game.exe`.
3. Запустите игру и на титульном экране выберите Language → «Беларуская». Язык меняйте только на титульном экране.

Добавляется один файл плагина, в `www\js\plugins.js` дописывается одна строка. Оригинальные файлы и сохранения не затрагиваются. Удаление: `Remove.bat`. После обновления Steam: `Reapply.bat`. Если версия игры не build 10443051, установщик ничего не меняет. «Отказано в доступе»: запустите `Install.bat` от имени администратора.
</details>

<details>
<summary>How to install</summary>

1. Download the archive via the «Спампаваць» link above and extract it to any folder (not the game folder).
2. Close the game and double-click `Install.bat`. It finds the game in your Steam libraries or asks for the folder with `Game.exe`.
3. Start the game and choose Language → «Беларуская» on the title screen. Change the language only there.

One plugin file is added and one line goes into `www\js\plugins.js`. Original files and saves are not touched. Uninstall: `Remove.bat`. After a Steam update: `Reapply.bat`. If the game is not Steam build 10443051, the installer changes nothing. "Access denied": run `Install.bat` as administrator. Some graphics stay in English; 7 ritual-circle lines (sexual acts with demon children and a non-consenting person) are left untranslated. Windows only.
</details>

<br>

### Пра праект

Пераклад зроблены з англійскай па глосарыі з 1347 тэрмінаў. Вычытка: моўны праход па ўсіх 19 275 запісах, літаратурны — па ≈16 000, праверка роду героя (412 месцаў), дзве выбарачныя праверкі. Праблем на 1000 запісаў: 90 у чарнавіку → 2,2 у фінале.

Плагін для RPG Maker MV дадае выбар мовы і падстаўляе тэкст падчас гульні. Ён змяшчае і англійскі тэкст гульні, каб супастаўляць радкі. Назва `FH2_BelarusianDraft.js` гістарычная. Усталёўшчык правярае SHA-256 507 файлаў гульні і на іншай версіі нічога не мяняе.

У рэпазіторыі: `translation/be.json` — пераклад (19 275 запісаў), `installer/` — усталёўшчык, `licenses/` — ліцэнзіі шрыфтоў. Плагін (≈31 МБ) — толькі ў архіве рэліза.

<br>

### Ліцэнзіі

Пераклад і код плагіна і ўсталёўшчыка — [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) ([LICENSE.md](LICENSE.md)). Тэрміналогія зверана з «[Дапаможнікам для перакладчыкаў фэнтэзі](https://docs.google.com/document/d/1UXVF6uktrqd1EcK4CvzN9iXP7y7oxuxtvQg0EbRbygg/)» (CC BY-SA 4.0). Шрыфты PT Serif (ParaType) і Old Standard TT (Alexey Kryukov) — SIL OFL 1.1.

Гульня і арыгінальны тэкст © Miro Haverinen, патрэбная ўласная легальная копія. Неафіцыйны фанацкі праект. Аўтар перакладу — mashninski.
