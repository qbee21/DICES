# Комнаты Лунного зала

Для Godot нужны фоны без текста и кнопок. Ниже приведены сокращённые запросы для встроенного image_gen и ссылки на исходные макеты. Цены, карточки, цифры и действия рисует игра.

## Общий запрос для фонов

Precise inpainting of the reference DICES mockup into one clean widescreen 16:9 edge-to-edge hand-painted video game background for Godot. Keep the original lighting, saturated sapphire stained glass with golden moon and star, warmly illuminated rich violet purple and gold fantasy game room. Erase all UI and lettering including DICES logo, headings, buttons, panels, cards, prices, digits, UI icons and chips. Game objects are rendered separately by the engine. No text. Do not frame the image.

* [Магазин](shop.png) → [shop22.png](../../../assets/textures/shop22.png). Preserve the smiling purple hooded merchant, shelves, potions and books. Counter at 34% of the height. Empty purple velvet below.
* [Сокровищница](treasury.png) → [treasury22.png](../../../assets/textures/treasury22.png). Keep a glowing treasure chest in the center at 14–33% of the height. Leave the lower two thirds empty purple felt.
* [Карта](route.png) → [felt22.png](../../../assets/textures/felt22.png). Retain the stained glass and braziers along the top 16%. An empty dark purple velvet gaming table fills the lower 84%. Remove routes, figures and markers.
* [Кузница](forge.png) → [forge22.png](../../../assets/textures/forge22.png). Preserve the glowing orange furnace against the left wall, tools and workbench, windows, columns, lights, banners. Remove the floating diamond die entirely, leaving ambient embers and glowing sparks hanging above an empty steel anvil. Center the top striking surface at x=18% and y=65%, with its gold moon sigil below on its side. Continue the workshop seamlessly to the right with darker out-of-focus shelves in shadows, diffuse stained glass glow and dark purple workbench at bottom. No character or dice.

## Листы значков

Chunky stylized fantasy inventory icons on a transparent background. Saturated gem colors, gold trim, crisp silhouettes, painted highlights, dark keylines. Evenly spaced grid of square cells with consistent padding. No letters, frames, labels or adjacent objects touching.

* [kits22.png](../../../assets/textures/kits22.png) содержит 10 стартовых наборов, фишки и книгу уровня. Сетка 4 × 3 в порядке KIT_ART.
* [places22.png](../../../assets/textures/places22.png) содержит 12 комнат. Сетка 4 × 3 в порядке PLACE_ART.
* [relics22.png](../../../assets/textures/relics22.png) содержит реликвии 63–68. Сетка 3 × 2.

Порядок ячеек задан в [canvas.gd](../../../scripts/ui/canvas.gd). Миниатюры бойцов и материалов отрисованы в Godot по [инструкции](../../ARCHITECTURE.md).
