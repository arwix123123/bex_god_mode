# Концепты зданий Бекс — промпты для генерации

Цель: свои модели башни и трона команды Бекс (Dire). По концепту модель собирается в Blender,
поэтому концепт должен быть «модельным листом», а не красивой сценой.

## Что важно для модели

- Один объект на картинке, целиком, без обрезанных краёв.
- Ровный нейтральный фон, без земли, тумана, персонажей и эффектов.
- Простой читаемый силуэт: в игре камера сверху под углом, башня занимает на экране ~150 пикселей.
- Широкое устойчивое основание, без тонких висящих деталей (они теряются и плохо моделируются).
- Свечение — как цвет на поверхности, без лучей и дыма вокруг.
- К запросу приложите родные иконки Bex из `art/reference_bex_icons/` как образец палитры.

## Общий блок (вставлять в каждый запрос)

```
Game asset concept art, model sheet for a 3D artist. Dota 2 building style: stylized, hand-painted textures,
chunky readable shapes, strong silhouette. Theme: eldritch corruption of Bex & Bogg — teal-cyan scaly tentacle flesh,
acid lime-green glow from inside, pale bone-colored teeth and spikes, magenta-crimson maws, dark violet stone.
Show ONE object only, full object in frame, centered, on a plain flat mid-gray background.
No ground scene, no characters, no fog, no particles, no light rays, no text, no labels, no UI.
Two views side by side of the SAME object: front view and three-quarter top-down view (camera 50 degrees from above).
```

## 1. Башня → `art/concepts/tower.png`

```
Subject: a defensive tower, about three times taller than wide. A cracked dark violet stone tower base wrapped by
thick teal tentacles growing from the ground; at the top, instead of a crystal, a large toothy maw with a single
glowing lime-green eye above it — this eye is where the tower shoots from. Wide stable base, compact top.
```

## 2. Трон (Древний) → `art/concepts/ancient.png`

```
Subject: the main base building, a massive squat structure about as wide as it is tall. A huge pulsing teal blob mass
with several toothy maws and many lime-green eyes, bursting out of a broken dark violet stone shrine; thick tentacles
spread around its base like roots. It must read as the heart of the infestation. Wide heavy base.
```

## 3. Казармы (по желанию) → `art/concepts/barracks.png`

```
Subject: a low wide spawning structure. A cluster of large teal egg sacs with lime-green glow inside, held together
by tentacles on a cracked dark violet stone platform, one big maw opening forward like a gate.
```

Готовые картинки — в `art/concepts/` (`C:\Users\butsa\bex_god_mode\art\concepts\`).
