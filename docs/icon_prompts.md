# Иконки новых способностей Бекс — промпты для генерации

У Q, W, E, R и Поглощения стоят родные иконки Bex из игры. Свои нужны пяти способностям:
Разлом, Сбор армии, Зов Бездны, Шёпот Бездны и врождённой «Око Шаггота».

## Как генерировать

1. Приложите к запросу 2–3 родные иконки Bex как образец стиля, например Cosmic Horrors, Eldritch Grasp, Howling Mass.
   Все 8 родных иконок, извлечённые из pak01, лежат в `art/reference_bex_icons/`; там же сводный лист `_all_bex_icons.png`.
   Извлекал их `content/dev/vtex2png.py` (иконки Panorama хранятся в DXT5 YCoCg, нужен флаг `--ycocg`).
2. Вставьте общий блок стиля, а за ним промпт конкретной способности.
3. Генерируйте квадрат. Подойдёт любой размер от 256×256, уменьшу я сам.

### Общий блок стиля (вставлять в каждый запрос)

```
Dota 2 ability icon, square, matching the style of the attached Bex & Bogg icons:
hand-painted digital painting, Valve Dota 2 spell icon look, strong silhouette readable at 64 px,
single clear focal subject, dramatic rim lighting, painterly brush strokes, no outlines.
Palette: soft violet-purple background with faint particles, teal-cyan scaly flesh,
acid lime-green glowing highlights and energy, pale bone-colored teeth, magenta-crimson inner maws.
No text, no letters, no frame, no border, no UI elements, no watermark. Full-bleed artwork to the edges.
```

### 1. D «Разлом» → файл `bex_gm_rift.png`
Бекс телепортируется к своему зданию или к ужасу из армии: на выходе открывается портал.
```
A swirling eldritch rift portal torn open in the air, ragged edges made of green tentacle flesh,
violet starry void inside, a small lime-green blob creature emerging from it, energy sparks.
```

### 2. F «Сбор армии» → файл `bex_gm_rally.png`
Армия ужасов идёт в точку, куда кликнули.
```
A pack of small lime-green blob creatures with crimson toothy maws charging toward a glowing violet
rally marker on the ground, seen from a low three-quarter angle, sense of motion and a crowd.
```

### 3. «Зов Бездны» → файл `bex_gm_call_of_abyss.png`
Метка на вражеском здании: оно теряет броню, крипы и ужасы бьют его сильнее.
```
A cracked stone defensive tower marked by a huge glowing violet eldritch sigil,
green tentacles wrapping its base, crimson eye in the center of the sigil, stone chipping away.
```

### 4. «Шёпот Бездны» → файл `bex_gm_whisper.png`
Все видимые вражеские герои по всей карте получают Безумие.
```
A dark silhouette of a human head in profile surrounded by many small whispering crimson mouths
floating in violet mist, thin green tendrils reaching toward the ear, unsettling and hypnotic.
```

### 5. Врождённая «Око Шаггота» → файл `bex_gm_eye_of_shuggoth.png`
Обзор вокруг своих зданий и раскрытие врагов с высоким Безумием.
```
A single enormous slit-pupil eye opening in a mass of lime-green tentacle flesh,
crimson iris glowing, violet cosmic background, the eye staring straight at the viewer.
```

## Куда класть

Исходники в полном размере кладите в `art/icons/` в корне репозитория (`C:\Users\butsa\bex_god_mode\art\icons\`).
Я уменьшу их до 128×128, положу в папку иконок аддона и пропишу `AbilityTextureName` с теми же именами
(`bex_gm_rift`, `bex_gm_rally`, `bex_gm_call_of_abyss`, `bex_gm_whisper`, `bex_gm_eye_of_shuggoth`).
Проверено 10.12.2026 на Разломе: PNG 128×128 в `game/resource/flash3/images/spellicons/<имя>.png` плюс
`"AbilityTextureName" "<имя>"` работает, иконка видна в игре без компиляции.

Готово: `bex_gm_rift`. Ждут: `bex_gm_rally`, `bex_gm_call_of_abyss`, `bex_gm_whisper`, `bex_gm_eye_of_shuggoth`.
