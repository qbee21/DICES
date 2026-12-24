# Комплект BLOCK ROLLERS

[Задания для иллюстраций](ASSET_GENERATION_PROMPTS.md) и [соответствие предметов](CONTENT_RETHEME.md). Размеры в пикселях при базовом экране 1920 × 1080. Поддерживаемый масштаб окна от 1280 × 720 до 2560 × 1440. На карте портреты уменьшаются до 77–124 пикселей исходного холста.

## Аудит исходных ресурсов

| Решение | Исходники | Применение |
|---|---|---|
| Оставить | assets/fonts, 2 TTF и 2 OFL, assets/fx, 3 PNG и лицензия | Текст и нейтральные короткие вспышки удара |
| Оставить | assets/icons/d1.svg … d6.svg | Обозначение граней в формулах и справках |
| Адаптировать | assets/sfx, 11 WAV, assets/shaders, 8 исходных программ | Удары, покупки и пометки дополнены звуками улицы. Меняются покрытие, тени и площадка. Старые окна и слоновая кость выведены из показа |
| Заменить | Остальные 321 SVG в assets/icons, 14 файлов в assets/textures, 2 WAV в assets/music | Загружаются новые наклейки, портреты, покрытия и музыкальная петля. Исходные материалы оставлены в проекте |
| Добавить | assets/block, assets/shaders/block_ink.gdshaderinc и block_sky.gdshader | Новые изображения, графика кубиков, небо и звук |

## Рабочие файлы в assets/block

| Файл | Размер | Альфа | Вариантов внутри | Назначение |
|---|---|---|---|---|
| menu.png | 1672 × 941 | нет | 1 | Двор на закате, меню и итог матча |
| court.png | 1672 × 941 | нет | 1 | Общий асфальт и корт |
| shop.png | 1672 × 941 | нет | 1 | Фон багажника, наград и гаража |
| day.png | 1672 × 941 | нет | 4 | Двор, площадка, магазин у дома, автомойка |
| night.png | 1672 × 941 | нет | 4 | Парикмахерская, парковка, крыша, праздник |
| logo.png | 1774 × 887 | да | 1 | Две строки BLOCK ROLLERS с кубиками |
| roster.png | 1774 × 887 | да | 8 | Основной состав и болельщики |
| players.png | 1774 × 887 | да | 8 | Второй ряд участников |
| locals.png | 1774 × 887 | да | 8 | Соперники и продавец |
| cup/opening.svg, cup/front.svg | 840 × 408, 840 × 506 | да | 2 | Задний край и передняя стенка стакана с пантерой |
| radio/deck.svg | 818 × 506 | да | 1 | Корпус магнитолы для индикаторов боя |
| chalk/stroke.svg | 1024 × 256 | да | 1 | Мазок для кнопок, подложек и подчёркиваний |
| hand/grip.svg, hand/thumb.svg, hand/sleeve.svg | 300 × 344, 332 × 245, 428 × 864 | да | 3 | Кисть за стаканом, большой палец и рукав ветровки |
| items/*.svg | 128 × 128 | да | 228 по одному | Снаряжение, испытания, наклейки, стили, связки |
| icons/*.svg | 128 × 128 | да | 68 по одному | Служебные метки, районы, занятия, наборы, значок приложения |
| audio/*.ogg | Vorbis | — | 16 | [Музыка, улицы и шумы](BLOCK_AUDIO.md) |

Поддерживайте порядок портретов в Block.PEOPLE. Каждая строка в следующей ведомости соответствует одному файлу SVG 128 × 128 с прозрачностью. Для иллюстрации предметов используйте задание «Предметы» с указанной английской подстановкой. Для служебных символов используйте задание «Метки» и видимое название. Файлы каталогов и импортированные ссылки проверяются при запуске тестов.

## Ведомость наклеек

| Файл | Подпись | English |
|---|---|---|
| icons/alchemist19.svg | Механик | Mechanic |
| icons/altar.svg | Ломбард | Pawnshop |
| icons/arcade.svg | Аркада | Arcade |
| icons/arena19.svg | Арена волн | Wave arena |
| icons/bag.svg | Пакет с вещами | Gear bag |
| icons/bet14.svg | Билет (запасной значок) | Ticket (unused) |
| icons/black.svg | Чёрный рынок | Black market |
| icons/body.svg | Усиление кубика | Die boost |
| icons/cache.svg | Тайник | Stash |
| icons/casino.svg | Стол ставок | Betting table |
| icons/casino19.svg | Закрытый клуб | Private club |
| icons/chip.svg | Игровые фишки | Cash stack |
| icons/contract.svg | Контракт | Deal |
| icons/crypt14.svg | Сейф в гараже | Garage safe |
| icons/cursed19.svg | Сумка с подвохом | Risky bag |
| icons/dealer14.svg | С багажника | Trunk sale |
| icons/dices.svg | Значок BLOCK ROLLERS | BLOCK ROLLERS app icon |
| icons/ember22.svg | Барбекю | BBQ |
| icons/epic.svg | Эпическая награда | Epic reward |
| icons/face.svg | Замена грани | Change face |
| icons/fire14.svg | Покрасочная | Paint booth |
| icons/forge.svg | Гараж | Garage |
| icons/frost22.svg | Лёд | Ice |
| icons/gift.svg | Подарок | Gift |
| icons/grandforge.svg | Большой гараж | Big garage |
| icons/hard.svg | Сложный раунд | Hard round |
| icons/hex17.svg | Фол | Foul |
| icons/ice17.svg | Блок | Block |
| icons/kit.svg | Набор мастера | Mod kit |
| icons/lab.svg | Студия | Studio |
| icons/level.svg | Уровень комбинации | Hand level |
| icons/mint22.svg | Наличные | Cash |
| icons/multi.svg | Множитель числа | Value multiplier |
| icons/normal.svg | Обычный раунд | Standard round |
| icons/pawn.svg | Барахолка | Flea market |
| icons/points.svg | Усиление грани | Face boost |
| icons/poison21.svg | Газировка | Soda spill |
| icons/press14.svg | Штаб тренера | Coach’s office |
| icons/rare.svg | Редкая награда | Rare reward |
| icons/scrap.svg | Переработка | Recycling |
| icons/seer19.svg | Организатор | Promoter |
| icons/set0.svg | Дворовая классика | Block classic |
| icons/set1.svg | Кэш на старте | Cash upfront |
| icons/set2.svg | Парный разряд | Doubles |
| icons/set3.svg | Перетасовка | Shuffle |
| icons/set4.svg | Тысяча | A grand |
| icons/set5.svg | Хрупкий груз | Fragile cargo |
| icons/set6.svg | Умелые руки | Handyman |
| icons/set7.svg | Коллекционер | Collector |
| icons/set8.svg | Соло | Solo |
| icons/set9.svg | Ва-банк | All in |
| icons/shade22.svg | Риск | Risk |
| icons/shop.svg | Магазин | Shop |
| icons/slot.svg | Новый слот | Extra slot |
| icons/smith14.svg | Мастер тюнинга | Custom shop |
| icons/spring14.svg | Автомойка | Car wash |
| icons/storm22.svg | Пас | Pass |
| icons/toll14.svg | Платная парковка | Paid parking |
| icons/tower14.svg | Матч на крыше | Rooftop |
| icons/training.svg | Тренировка | Training |
| icons/treasury.svg | Тайник | Stash |
| icons/tricks.svg | Приёмы | Tricks |
| icons/trophy.svg | Трофей | Trophy |
| icons/up.svg | Улучшение | Upgrade |
| icons/value.svg | Ценность числа | Value boost |
| icons/vault.svg | Склад | Storage |
| icons/venom22.svg | SOUR | SOUR |
| icons/workshop.svg | Мастерская | Workshop |
| items/c1.svg | Один вне игры | One sits out |
| items/c10.svg | Комендантский час | Curfew |
| items/c2.svg | Мало места | Short bench |
| items/c3.svg | Комиссия | Finders’ fee |
| items/c4.svg | Без разгона | Slow start |
| items/c5.svg | Строгий судья | Strict ref |
| items/c6.svg | Потеряшки | Lost and found |
| items/c7.svg | Без звука | Muted |
| items/c8.svg | Сбой записи | Tracking error |
| items/c9.svg | Полцены | Half price |
| items/f1.svg | Фишка | Cash chip |
| items/f10.svg | Универсал | All-rounder |
| items/f11.svg | BAD LUCK | BAD LUCK |
| items/f2.svg | Искра | Spark |
| items/f3.svg | Копия | Copy |
| items/f4.svg | Скрепка | Clip |
| items/f5.svg | Джокер | Wild card |
| items/f6.svg | Хрупкая | Fragile |
| items/f7.svg | Заплатка | Patch |
| items/f8.svg | В гору | Uphill |
| items/f9.svg | Пропуск | Pass |
| items/m1.svg | Красный пластик | Red plastic |
| items/m10.svg | Бумбокс | Boombox |
| items/m11.svg | Высокое напряжение | High voltage |
| items/m12.svg | Наклейки | Stickers |
| items/m13.svg | Долларовый | Dollar print |
| items/m14.svg | Изолента | Duct tape |
| items/m15.svg | Кассетный | Cassette |
| items/m16.svg | Золотой | Gold |
| items/m17.svg | Магнитный | Magnetic |
| items/m18.svg | Газировка | Soda |
| items/m19.svg | Эхо | Echo |
| items/m2.svg | Граффити | Graffiti |
| items/m20.svg | SOUR | SOUR |
| items/m21.svg | Деревянный | Wood |
| items/m22.svg | ICE COLD | ICE COLD |
| items/m23.svg | HOT STREAK | HOT STREAK |
| items/m24.svg | Район | Block |
| items/m25.svg | VIP | VIP |
| items/m3.svg | Латунь | Brass |
| items/m4.svg | Чёрный глянец | Black gloss |
| items/m5.svg | Старый пластик | Old plastic |
| items/m6.svg | Медь | Copper |
| items/m7.svg | Баскетбольный | Basketball |
| items/m8.svg | Сталь | Steel |
| items/m9.svg | Хром | Chrome |
| items/r1.svg | Счастливая кепка | Lucky cap |
| items/r10.svg | Семейный билет | Family pass |
| items/r100.svg | Очки наизнанку | Inside-out shades |
| items/r101.svg | Свитер 16 | Number 16 |
| items/r102.svg | Билет на двоих | Two-seat pass |
| items/r103.svg | Кассета с дублем | Tape dub |
| items/r104.svg | Доска с горки | Downhill deck |
| items/r105.svg | Пятая улица | Fifth Street |
| items/r106.svg | Сменный козырёк | Spare visor |
| items/r107.svg | Альбом наклеек | Sticker album |
| items/r108.svg | Кеды для прохода | Drive kicks |
| items/r109.svg | Свисток защиты | Defense whistle |
| items/r11.svg | Коробка из-под пиццы | Pizza box |
| items/r110.svg | Толстый маркер | Fat marker |
| items/r111.svg | Стикерпак | Sticker pack |
| items/r112.svg | Платный вход | Cover charge |
| items/r113.svg | Горсть мелочи | Loose change |
| items/r114.svg | Связка железа | Steel links |
| items/r115.svg | Сетка для мячей | Ball net |
| items/r116.svg | Кнопка повтора | Replay button |
| items/r117.svg | Первый бесплатно | Free sample |
| items/r118.svg | Форма сборной | All-star jersey |
| items/r119.svg | Финальный свисток | Final whistle |
| items/r12.svg | Стартовая пятёрка | Starting five |
| items/r120.svg | Носки-близнецы | Matching socks |
| items/r121.svg | Шнурки в тон | Matching laces |
| items/r122.svg | Ящик инструментов | Tool kit |
| items/r123.svg | Малярная лента | Masking tape |
| items/r124.svg | Очки с лупой | Zoom specs |
| items/r125.svg | Цепь до колен | Knee-length chain |
| items/r126.svg | Сабвуфер | Subwoofer |
| items/r127.svg | Горячий сингл | Hot single |
| items/r128.svg | Наушники диджея | DJ cans |
| items/r129.svg | Радиоэфир | Live mic |
| items/r13.svg | Парные наушники | Stereo buds |
| items/r130.svg | Тренерский свисток | Coach’s whistle |
| items/r131.svg | Скамейка сборной | Team bench |
| items/r132.svg | Набор мелков | Sidewalk chalk |
| items/r133.svg | Лоскутная майка | Patchwork jersey |
| items/r134.svg | Белые кеды | White sneakers |
| items/r135.svg | Гаражная заплатка | Garage patch |
| items/r136.svg | Фотокопия | Photocopy |
| items/r137.svg | Пешеходный переход | Crosswalk |
| items/r138.svg | Стереопара | Stereo pair |
| items/r139.svg | Вентилятор фургона | Van fan |
| items/r14.svg | Носок из сушилки | Laundry sock |
| items/r140.svg | Ведро льда | Ice bucket |
| items/r141.svg | Красная стрелка | Red needle |
| items/r142.svg | Запасная резинка | Spare band |
| items/r143.svg | Острый соус XL | Hot sauce XL |
| items/r144.svg | Пропуск на бис | Encore pass |
| items/r15.svg | Пульт без батареек | Dead remote |
| items/r16.svg | Банка чаевых | Tip jar |
| items/r17.svg | Купон на бургер | Burger coupon |
| items/r18.svg | Чужие ключи | Mystery car keys |
| items/r19.svg | Часы с рынка | Flea market watch |
| items/r2.svg | Золотая цепь | Gold chain |
| items/r20.svg | Изолента тренера | Coach’s tape |
| items/r21.svg | Командная кепка | Team cap |
| items/r22.svg | Баллон краски | Paint marker |
| items/r23.svg | Газировка XXL | XXL soda |
| items/r24.svg | Мятая двадцатка | Crumpled twenty |
| items/r25.svg | Знак «Прямо» | One way |
| items/r26.svg | Диван с крыльца | Porch couch |
| items/r27.svg | Двойные очки | Double shades |
| items/r28.svg | Тетрадь тренера | Coach’s notes |
| items/r29.svg | Дедов магнитофон | Grandpa’s stereo |
| items/r3.svg | Маркер судьи | Ref’s marker |
| items/r30.svg | Последний кусок | Last slice |
| items/r31.svg | Общий снимок | Group shot |
| items/r32.svg | Кассета с повтором | Replay tape |
| items/r33.svg | Фирменная форма | Custom jersey |
| items/r34.svg | Золотая улыбка | Gold grin |
| items/r35.svg | Шагомер дяди Рэя | Ray’s pedometer |
| items/r36.svg | Красный кед | Red high-top |
| items/r37.svg | Синий кед | Blue high-top |
| items/r38.svg | Усилитель баса | Bass booster |
| items/r39.svg | Страховка двора | Block insurance |
| items/r4.svg | Майка №1 | Number one jersey |
| items/r40.svg | Соус «Ещё!» | Extra hot sauce |
| items/r41.svg | Часы на паузе | Stopped watch |
| items/r42.svg | Поясная сумка | Fanny pack |
| items/r43.svg | Двойная сдача | Double change |
| items/r44.svg | Цветной спрей | Spray paint |
| items/r45.svg | Мяч чемпионов | Champ ball |
| items/r46.svg | Пластиковый стул | Plastic throne |
| items/r47.svg | Липовый автограф | Fake autograph |
| items/r48.svg | Безразмерный рюкзак | Bottomless backpack |
| items/r49.svg | Телефон без заряда | Dead phone |
| items/r5.svg | Дай пять | High five |
| items/r50.svg | Вечный микстейп | Endless mixtape |
| items/r51.svg | Карандаш счётовода | Scorekeeper’s pencil |
| items/r52.svg | Очки вверх дном | Upside-down shades |
| items/r53.svg | Свободный игрок | Free agent |
| items/r54.svg | Лимонад со льдом | Iced lemonade |
| items/r55.svg | Край пиццы | Last crust |
| items/r56.svg | Липкий скотч | Sticky tape |
| items/r57.svg | Запасной ключ | Spare key |
| items/r58.svg | Кроссы на вырост | Oversized kicks |
| items/r59.svg | Сломанный счётчик | Busted calculator |
| items/r6.svg | Папины кроссы | Dad’s sneakers |
| items/r60.svg | Покупка в долг | Store credit |
| items/r61.svg | Майка дебютанта | Rookie jersey |
| items/r62.svg | Полароид с дублем | Double exposure |
| items/r63.svg | Длинная доска | Longboard |
| items/r64.svg | Баттл-микрофон | Battle mic |
| items/r65.svg | Мяч с парковки | Parking lot ball |
| items/r66.svg | Монокль судьи | Ref’s monocle |
| items/r67.svg | Заначка в носке | Sock stash |
| items/r68.svg | Хриплый свисток | Hoarse whistle |
| items/r69.svg | Кепка чемпиона | Winner’s cap |
| items/r7.svg | Носки на удачу | Lucky socks |
| items/r70.svg | Секундомер Рэя | Ray’s stopwatch |
| items/r71.svg | Мяч с автографом | Signed ball |
| items/r72.svg | Часы на два двора | Two-zone watch |
| items/r73.svg | Карман с молнией | Zipped pocket |
| items/r74.svg | Ключ от гаража | Garage pick |
| items/r75.svg | Двойной альбом | Double album |
| items/r76.svg | Третий наушник | Third earbud |
| items/r77.svg | Пустышка | Empty wallet |
| items/r78.svg | Горячий отскок | Hot bounce |
| items/r79.svg | Дубль два | Take two |
| items/r8.svg | Трёхочковый мяч | Three-point ball |
| items/r80.svg | Кеды под дождём | Rainy kicks |
| items/r81.svg | Плата за промах | Miss money |
| items/r82.svg | Банковский чехол | Bank pouch |
| items/r83.svg | Талон на обед | Lunch voucher |
| items/r84.svg | Острый перец | Hot pepper |
| items/r85.svg | Острое манго | Spicy mango |
| items/r86.svg | Соло на крыльце | Porch solo |
| items/r87.svg | Чаевые солисту | Solo tips |
| items/r88.svg | Очки фокусника | Trick shades |
| items/r89.svg | Белая замазка | Whiteout |
| items/r9.svg | Уличный скейт | Sidewalk deck |
| items/r90.svg | Чёрный скотч | Black tape |
| items/r91.svg | Штрафной талон | Parking ticket |
| items/r92.svg | Пицца овертайма | Overtime pizza |
| items/r93.svg | Мелкий шрифт | Fine print |
| items/r94.svg | Потайной карман | Hidden pocket |
| items/r95.svg | Тройной бас | Triple bass |
| items/r96.svg | Копилка на кеды | Sneaker fund |
| items/r97.svg | Тугой бумажник | Tight wallet |
| items/r98.svg | Билет без возврата | One-way ticket |
| items/r99.svg | Запасная кола | Backup cola |
| items/u1.svg | Переключатель | Channel changer |
| items/u2.svg | Второе дыхание | Second wind |
| items/u3.svg | Ластик судьи | Ref’s eraser |
| items/u4.svg | Маркер для точек | Pip marker |
| items/u5.svg | Книга рекордов | Record book |
| items/u6.svg | Баллончик | Spray can |
| items/u7.svg | Звонок организатору | Call the organizer |
| items/u8.svg | Каска курьера | Courier helmet |
| items/y1.svg | На полной громкости | Full blast |
| items/y10.svg | Двойной штраф | Double fine |
| items/y11.svg | Крепкий бас | Bass line |
| items/y12.svg | Ноль покупок | Window shopping |
| items/y13.svg | Финальная ставка | Last bet |
| items/y14.svg | С другого угла | Another angle |
| items/y15.svg | Полный комплект | Full set |
| items/y16.svg | Пять поворотов | Five turns |
| items/y17.svg | Первый показ | First screening |
| items/y18.svg | Проход под кольцо | Drive to the hoop |
| items/y19.svg | Свой почерк | Signature style |
| items/y2.svg | Левый и правый | Left and right |
| items/y20.svg | Последняя мелочь | Last change |
| items/y21.svg | Стальной захват | Steel grip |
| items/y22.svg | Клуб своих | Local club |
| items/y23.svg | Команда мечты | Dream team |
| items/y24.svg | Первая пара | First pair |
| items/y25.svg | Из гаража | Garage built |
| items/y26.svg | Блеск на солнце | Sun glare |
| items/y27.svg | Перегрузка | Overdrive |
| items/y28.svg | Прямой эфир | On air |
| items/y29.svg | Один припев | Same hook |
| items/y3.svg | Пятёрка двора | Home five |
| items/y30.svg | Стена славы | Wall of fame |
| items/y4.svg | Старт с горки | Rolling start |
| items/y5.svg | Свист трибун | Crowd noise |
| items/y6.svg | Карманный банк | Pocket bank |
| items/y7.svg | Острый сет | Spicy set |
| items/y8.svg | Сольный выход | Solo act |
| items/y9.svg | Правка судьи | Ref’s correction |

## Ведомость звука

Все имена ниже заданы относительно assets/block/audio. Формат Ogg Vorbis, по одному файлу на роль. Основная петля и петли районов независимы от механики броска.

| Файл | Назначение |
|---|---|
| sidewalk.ogg | Основная инструментальная петля |
| street0.ogg | Задний двор |
| street1.ogg | Корт |
| street2.ogg | Магазин у дома |
| street3.ogg | Автомойка |
| street4.ogg | Парикмахерская |
| street5.ogg | Парковка |
| street6.ogg | Крыша |
| street7.ogg | Праздник квартала |
| grit.ogg | Бросок на асфальт |
| marker.ogg | Фиксация |
| paper.ogg | Купюры |
| register.ogg | Оплата |
| stop.ogg | Остановка при штрафе |
| groan.ogg | Реакция на потерю |
| crowd.ogg | Реакция на крупную комбинацию |
