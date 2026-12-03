# RussianTranslit

**Пишите по-русски в World of Warcraft на английской раскладке.** Переключать раскладку в системе не нужно: латинские буквы превращаются в русские прямо во время набора.

**Type Russian in World of Warcraft on a Latin keyboard.** [English below](#english).

Работает в **WoW Forever** и **Retail**.

---

## Как пользоваться

Набираете латиницей, в поле ввода появляется кириллица:

```
privet, kak dela?       ->  привет, как дела?
ya tebya zhdu u vhoda   ->  я тебя жду у входа
```

Транслит работает в любом поле ввода: чат, поиск на аукционе, фильтр сумок, макросы и так далее.

Команды чата (`/w`, `/raid`, `/2`, `/dance`, ...) набираются как есть, латиницей. Транслит снова включается после первого пробела.

### Буквы

| Клавиши | Буква | Клавиши | Буква | Клавиши | Буква |
|---|---|---|---|---|---|
| a | а | k | к | f | ф |
| b | б | l | л | h, x | х |
| v | в | m | м | c | ц |
| g | г | n | н | ch | ч |
| d | д | o | о | sh | ш |
| e | е | p | п | w | щ |
| yo, jo | ё | r | р | # | ъ |
| zh | ж | s | с | y | ы |
| z | з | t | т | ' | ь |
| i | и | u | у | je | э |
| j | й | yu, ju | ю | ya, ja | я |

- Заглавные: `Sh` → Ш, `Ya` → Я, `Je` или `Ye` → Э, `''` → Ь, `##` → Ъ.
- `ye` даёт «ые» (`novye` → новые). Для «э» пишите `je` (`jeto` → это).
- Для «сх», «цх», «зх» используйте `x`: `sxema` → схема.

### Команды

| Команда | Что делает |
|---|---|
| `/rus`, `/ru`, `/рус` | включить транслит |
| `/ang`, `/анг`, `/en`, `/eng` | выключить транслит |
| `/translit` | переключить |
| `/translit on`, `/translit off` | включить / выключить |
| `/translit reset` | вернуть индикатор на место |

Можно назначить клавишу: Настройки → Назначение клавиш → Russian Translit. Клавиша работает и во время набора, так что можно переключиться посреди фразы (здесь назначена F12):

```
ya ispol'zuyu addon [F12]OpenMap [F12]no on rabotaet   ->  я использую аддон OpenMap но он работает
```

### Индикатор

Над чатом висит маленький значок **RU** / **EN**, такая же метка видна внутри строки ввода чата. Значок можно перетащить мышью. При входе в игру транслит включён.

### Установка

- **CurseForge**: выберите в приложении WoW Forever (или Retail) и найдите RussianTranslit, или откройте [страницу аддона](https://www.curseforge.com/wow/addons/russiantranslit).
- **Вручную**: скачайте zip со страницы [Releases](https://github.com/illidan80/RussianTranslit/releases) и распакуйте папку `RussianTranslit` в `World of Warcraft\_forever_\Interface\AddOns\` (для Retail: `_retail_`).

---

## English

RussianTranslit lets you type Russian in any WoW edit box using a Latin keyboard layout. You type `privet`, the box shows `привет`.

- Works in every edit box: chat, auction house search, bag filter, macros, and so on.
- Slash commands (`/w`, `/raid`, `/2`, ...) are typed as-is. Translit resumes after the first space.
- A small draggable **RU** / **EN** indicator above the chat shows the current state. Translit is on after login.
- Supports WoW Forever and Retail.

Letter mapping is in the table above. Two-key combinations: `zh` ж, `ch` ч, `sh` ш, `yo`/`jo` ё, `yu`/`ju` ю, `ya`/`ja` я, `je` э, `'` ь, `#` ъ, `w` щ, `y` ы.

### Commands

| Command | Action |
|---|---|
| `/rus`, `/ru` | turn translit on |
| `/ang`, `/en`, `/eng` | turn translit off |
| `/translit` | toggle |
| `/translit on`, `/translit off` | turn on / off |
| `/translit reset` | move the indicator back to its default place |

You can also bind a key: Key Bindings → Russian Translit. The key works while you are typing too, so you can switch in the middle of a message, for example to type an English addon name.

### Install

- **CurseForge**: pick WoW Forever (or Retail) in the app and search for RussianTranslit, or open the [addon page](https://www.curseforge.com/wow/addons/russiantranslit).
- **Manual**: download the zip from [Releases](https://github.com/illidan80/RussianTranslit/releases) and extract the `RussianTranslit` folder into `World of Warcraft\_forever_\Interface\AddOns\` (or `_retail_`).

## License

[MIT](LICENSE)
