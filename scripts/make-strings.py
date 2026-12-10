#!/usr/bin/env python3
"""Writes App/Resources/*.lproj/Localizable.strings for the app.

Run from the project root: python3 scripts/make-strings.py
Keys are the English text, so the English table is the identity map; values are
Swift-style interpolations such as %@ and %lld.
"""
import os
import plistlib

EN = {}
RU = {}


def add_ru(key_ru, en):
    """A key written in Russian in the code: Russian is the value, English the translation."""
    EN.setdefault(key_ru, en)
    RU.setdefault(key_ru, key_ru)

def add(key, ru):
    EN.setdefault(key, key)
    RU.setdefault(key, ru)

# ---- Console list, add console, PSN ----
add("No consoles yet", "Пока ни одной консоли")
add(
    "Link your PS5 to start streaming. Have it on the same Wi-Fi, then open Settings › System › Remote Play › Link Device on the PS5 to get a PIN.\n\nPlay with a connected game controller or use the virtual controls.",
    "Свяжите PS5, чтобы начать играть. Консоль должна быть в той же Wi-Fi сети; на PS5 откройте «Настройки › Система › Remote Play › Связать устройство» и получите PIN.\n\nИграйте подключённым геймпадом или виртуальными кнопками.",
)
add("Add console", "Добавить консоль")
add("Remove", "Удалить")
add("Settings", "Настройки")
add("Console settings", "Настройки консоли")
add("Озвучка", "Озвучка")
add("Ready", "Готова")
add("Rest mode", "Режим отдыха")
add("Waking…", "Включается…")
add("Not found", "Не найдена")
add("Wake", "Включить")
add("Play", "Играть")
add("8-digit PIN", "PIN из 8 цифр")
add("Link code", "Код связи")
add("On the PS5: Settings › System › Remote Play › Link Device.", "На PS5: «Настройки › Система › Remote Play › Связать устройство».")
add("Link", "Связать")
add("Cancel", "Отмена")
add("Looking for consoles…", "Ищу консоли…")
add("PlayStation", "PlayStation")
add("IP address, e.g. 192.168.1.50", "IP-адрес, например 192.168.1.50")
add("PS5", "PS5")
add("Search the network instead", "Искать в сети")
add("Enter IP address manually", "Ввести IP-адрес вручную")
add("Console", "Консоль")
add("Sign in to PSN", "Войти в PSN")
add("Or paste it, e.g. AbCdEfGhIjk=", "Или вставьте, например AbCdEfGhIjk=")
add("Change", "Изменить")
add("PSN account", "Аккаунт PSN")
add("Signing in only looks up your account ID, which the PS5 needs to link. Your password and login aren't stored.", "Вход нужен только чтобы узнать ID аккаунта — он требуется PS5 для связи. Пароль и логин не сохраняются.")
add("On this network", "В этой сети")
add("Not on this network", "Не в этой сети")
add("Unknown", "Неизвестно")
add("Online", "В сети")
add("Offline", "Не в сети")
add("Standby", "В режиме отдыха")

# ---- Add console: state text ----
add("Add", "Добавить")

# ---- About ----
add("Version", "Версия")
add("Source code", "Исходный код")
add("Licences", "Лицензии")
add("Privacy policy", "Конфиденциальность")
add("About", "О приложении")
add(
    "Озвучка is free software under the GNU Affero General Public License v3. You can get its source, change it and share it under the same licence. Not affiliated with or endorsed by Sony Interactive Entertainment.",
    "Озвучка — свободное ПО под GNU Affero General Public License v3. Вы можете получить исходники, изменить приложение и распространять его на тех же условиях. Приложение не связано с Sony Interactive Entertainment и не одобрено ею.",
)

# ---- Controls guide ----
add("Controls Guide", "Управление")
add("Virtual controls layout on a compact iPhone and the Duo inner screen", "Раскладка виртуальных кнопок на компактном iPhone и внутреннем экране Duo")
add("Touchpad and sticks", "Тачпад и стики")
add(
    "Tap the picture to click the PS5 touchpad, or drag to swipe. When virtual controls are visible, only the upper half is the touchpad: touch open space on either side of the lower half to start a floating stick. L3 and R3 sit diagonally inward from the D-pad and face buttons.",
    "Коснитесь картинки, чтобы нажать тачпад PS5, или проведите пальцем для свайпа. Когда видны виртуальные кнопки, тачпадом работает только верхняя половина: коснитесь пустого места по бокам нижней половины, чтобы появился плавающий стик. L3 и R3 стоят по диагонали внутрь от крестовины и кнопок.",
)
add("Stream shortcuts", "Быстрые действия")
add(
    "Tap the top-left corner to reveal the PS button, or the top-right for Settings. Create and Options sit in the lower black bar if there’s room, otherwise at the bottom centre. Tap the bottom-right corner to reveal Frame Generation, then tap again to toggle it. Capture is in the bottom-left corner when enabled.",
    "Коснитесь левого верхнего угла, чтобы показать кнопку PS, правого верхнего — «Настройки». Create и Options находятся в нижней чёрной полосе, если там есть место, иначе внизу по центру. Коснитесь правого нижнего угла, чтобы показать генерацию кадров, и ещё раз — чтобы включить её. При включении в левом нижнем углу появляется захват кадров.",
)

# ---- PSN sign in ----
add("Passkey or password manager not working? Use Safari", "Ключ доступа или менеджер паролей не работают? Откройте в Safari")
add("Getting your account ID…", "Получаю ID аккаунта…")
add("Couldn't get account ID", "Не удалось получить ID аккаунта")
add("OK", "ОК")
add("Open PSN sign-in in Safari", "Открыть вход в PSN в Safari")
add(
    "Sign in with your passkey or password manager as usual. You'll end up on a blank or error page on remoteplay.dl.playstation.net. That's expected: tap the address bar, copy the whole URL and come back here.",
    "Войдите как обычно — ключом доступа или менеджером паролей. Вы попадёте на пустую страницу или страницу с ошибкой на remoteplay.dl.playstation.net. Так и должно быть: коснитесь адресной строки, скопируйте весь адрес и вернитесь сюда.",
)
add("Paste the redirect URL", "Вставьте адрес перенаправления")
add(
    "The code in the URL only works once and expires after a few minutes, so paste it soon after signing in.",
    "Код в адресе работает один раз и живёт несколько минут, поэтому вставляйте его сразу после входа.",
)
add("Sign in inside the app instead", "Войти прямо в приложении")
add("Continue", "Продолжить")
add(
    "That doesn't look like the redirect URL. It should start with %@ and contain code=…",
    "Это не похоже на адрес перенаправления. Он должен начинаться с %@ и содержать code=…",
)

# ---- Settings: root ----
add("Done", "Готово")
add("Display", "Изображение")
add("Controller", "Геймпад")
add("Virtual controls", "Виртуальные кнопки")
add("Audio", "Звук")
add("Network", "Сеть")
add("Debug", "Отладка")
add("Help", "Помощь")
add("Включена", "Включена")
add("Выключена", "Выключена")

# ---- Settings: summaries ----
add("Frame gen", "Генерация кадров")
add("%@ stats", "Статистика: %@")
add("Gyro aim always", "Гироскоп всегда")
add("Gyro aim on L2", "Гироскоп на L2")
add("Gyro aim on R1", "Гироскоп на R1")
add("Rumble on", "Вибрация вкл.")
add("Rumble off", "Вибрация выкл.")
add("Select is touchpad", "Select — тачпад")
add("Fixed sticks", "Закреплённые стики")
add("Smoothing on", "Сглаживание вкл.")
add("Smoothing off", "Сглаживание выкл.")
add("Takion v20", "Takion v20")
add("Microphone on", "Микрофон вкл.")
add("Microphone off", "Микрофон выкл.")
add("Frame capture on", "Захват кадров вкл.")
add("Off", "Выкл.")
add("On", "Вкл.")
add("120 Hz", "120 Гц")
add("60 Hz", "60 Гц")

# ---- Settings: bitrate ----
add("Auto bitrate", "Автоматический битрейт")
add("Forget learned bitrates", "Забыть изученные битрейты")
add(
    "Remembers the bitrate that works for each console on each Wi-Fi network, so you don't have to keep tuning it. A new network starts at the starting bitrate above. It never changes mid-game.",
    "Запоминает битрейт, который подходит каждой консоли в каждой Wi-Fi сети, чтобы не подбирать его каждый раз. В новой сети используется начальный битрейт, указанный выше. Во время игры он не меняется.",
)
add(
    "After a few minutes of smooth play it goes up about a fifth next time (up to 100 Mbps, or your starting bitrate if that's higher). After a session that drops video it comes down a quarter. Moving the bitrate slider while you play, or applying an Optimise connection suggestion, sets it for that network.",
    "После нескольких минут плавной игры в следующий раз он поднимается примерно на пятую часть (до 100 Мбит/с или до начального, если тот выше). После сессии с потерями видео он опускается на четверть. Движение ползунка во время игры или совет «Оптимизировать соединение» задают его для этой сети.",
)

# ---- Settings: display ----
add("Picture", "Кадр")
add(
    "Fit shows the whole picture, with black bars where the screen is a different shape to 16:9. Zoom fills the screen and crops the overflow.",
    "«Вписать» показывает картинку целиком, с чёрными полосами там, где экран не 16:9. «Заполнить» растягивает на весь экран и обрезает лишнее.",
)
add("Fit", "Вписать")
add("Zoom to fill", "Заполнить экран")
add("Upscaling", "Масштабирование")
add("Bilinear", "Билинейное")
add("Sharp", "Резкое")
add("MetalFX Spatial", "MetalFX Spatial")
add("MetalFX 4K", "MetalFX 4K")
add(
    "MetalFX Spatial enlarges the picture to the screen's resolution. MetalFX 4K enlarges it to 3840×2160 and then scales it down to the screen, which can look smoother but uses more GPU and battery.",
    "MetalFX Spatial увеличивает картинку до разрешения экрана. MetalFX 4K сначала увеличивает её до 3840×2160, а затем уменьшает до экрана: так может быть плавнее, но расходует больше GPU и батареи.",
)
add("Smoothness", "Плавность")
add("120 Hz screen", "Экран 120 Гц")
add("120 Hz screen gets each frame on screen sooner, for a little more battery.", "Экран 120 Гц выводит каждый кадр раньше — ценой небольшого расхода батареи.")
add("Frame generation", "Генерация кадров")
add(
    "Frame generation makes an extra frame between each pair the PS5 sends, so 30 fps looks like 60 and 60 like 120, for half a frame of extra delay. 60 fps needs the 120 Hz screen. The FG button in the bottom-right corner of the stream turns it on and off.",
    "Генерация кадров вставляет дополнительный кадр между каждой парой от PS5: 30 кадров/с выглядят как 60, а 60 — как 120, ценой половины кадра задержки. Для 60 кадров/с нужен экран 120 Гц. Кнопка FG в правом нижнем углу трансляции включает и выключает её.",
)
add("Stats", "Статистика")
add("Simple", "Кратко")
add("Advanced", "Подробно")
add("Stats sit in the black bar above the picture. Simple shows the essentials, Advanced shows everything.", "Статистика выводится в чёрной полосе над картинкой. «Кратко» — главное, «Подробно» — всё.")

# ---- Settings: controller ----
add("Controller Test", "Проверка геймпада")
add("Hold Select + Start for a second during a stream to open the menu.", "Удерживайте Select + Start секунду во время игры, чтобы открыть меню.")
add("Vibration", "Вибрация")
add("Rumble", "Вибрация")
add("Controller vibration", "Сила вибрации геймпада")
add("Rumble updates", "Частота обновления вибрации")
add("Unlimited", "Без ограничений")
add("%lld per second", "%lld в секунду")
add("Rumble compatibility mode", "Режим совместимости вибрации")
add("Faint haptics cutoff", "Порог слабой отдачи")
add("Phone haptics", "Отдача телефона")
add(
    "Rumble turns all vibration on or off. Controller vibration sets how strongly a controller's motors play it. Phone haptics sets how strongly the phone itself vibrates, which it does with virtual controls or a controller that has no motors (like a Backbone).",
    "«Вибрация» включает и выключает её всю. «Сила вибрации геймпада» задаёт, насколько сильно её играют моторы геймпада. «Отдача телефона» — насколько сильно вибрирует сам телефон: это происходит с виртуальными кнопками или с геймпадом без моторов (как Backbone).",
)
add(
    "Rumble turns controller vibration on or off. Controller vibration sets how strongly the controller's motors play it.",
    "«Вибрация» включает и выключает вибрацию геймпада. «Сила вибрации геймпада» задаёт, насколько сильно её играют моторы.",
)
add(
    "Rumble updates limits how often vibration changes are sent to a wireless controller. They share its Bluetooth connection with your button presses, so too many can make the controls stop responding for a moment during heavy vibration. Lower it if that happens, raise it if vibration feels less detailed.",
    "«Частота обновления вибрации» ограничивает, как часто изменения вибрации отправляются беспроводному геймпаду. Они делят с нажатиями кнопок один канал Bluetooth, поэтому при частой вибрации управление может на миг перестать отвечать. Если так — уменьшите, если вибрация кажется грубой — увеличьте.",
)
add(
    "Rumble compatibility mode drives both grips together as one motor and keeps it running instead of stopping and starting it. Try it if your controls still freeze during vibration. Left and right rumble feel the same with it on.",
    "«Режим совместимости» управляет обоими моторчиками как одним и держит его включённым, а не запускает заново. Попробуйте, если управление всё ещё подмерзает при вибрации. С ним вибрация слева и справа ощущается одинаково.",
)
add(
    "Faint haptics cutoff ignores DualSense haptics quieter than this share of full strength, so faint textures don't become a constant buzz. Lower it if gentle effects, like a boat or car engine, don't vibrate at all. Raise it if the controller or phone buzzes when nothing is happening.",
    "«Порог слабой отдачи» отбрасывает отдачу DualSense тише указанной доли полной силы, чтобы слабые текстуры не превращались в постоянное жужжание. Уменьшите, если тихие эффекты (лодка, мотор машины) вообще не чувствуются. Увеличьте, если геймпад или телефон жужжит, когда ничего не происходит.",
)
add("Motion", "Движение")
add("%@ gyro for motion controls", "Гироскоп %@ для управления движением")
add("Gyro aiming", "Прицеливание гироскопом")
add(
    "Controllers with a gyro (DualSense, DualShock 4, GameSir G8+ in its iOS mode) send their own motion. The %@'s gyro covers virtual controls and controllers without motion sensors, like a Backbone.",
    "Геймпады с гироскопом (DualSense, DualShock 4, GameSir G8+ в режиме iOS) передают своё движение. Гироскоп %@ нужен для виртуальных кнопок и геймпадов без датчиков движения, вроде Backbone.",
)
add("Buttons", "Кнопки")
add("Select button is touchpad click", "Кнопка Select — нажатие тачпада")

# ---- Settings: gyro aim ----
add(
    "Turns the controller's motion (or the phone's, if the controller has none) into right stick movement, on top of the stick itself, and stops sending motion to the game.",
    "Превращает движение геймпада (или телефона, если у геймпада нет датчиков) в движение правого стика поверх самого стика и перестаёт отправлять движение в игру.",
)
add("Always", "Всегда")
add("While holding L2", "При удержании L2")
add("While holding R1", "При удержании R1")
add("Look left/right by", "Поворот влево/вправо")
add("Turn and tilt", "Поворот и наклон")
add("Turn", "Поворот")
add("Tilt", "Наклон")
add("Aiming", "Прицеливание")
add("Gyro sensitivity", "Чувствительность гироскопа")
add("Up/down speed", "Скорость вверх/вниз")
add("Invert gyro up/down", "Инвертировать верх/низ")
add(
    "Tilt like a steering wheel or turn left and right to look around (Look left/right by picks which), and tip the top towards or away from you to look up and down.",
    "Наклоняйте как руль или поворачивайте влево-вправо, чтобы осмотреться (что именно — выбирает «Поворот влево/вправо»), и наклоняйте верх от себя или к себе, чтобы смотреть вверх и вниз.",
)
add(
    "Up/down speed makes looking up and down faster than left and right, as most games turn slower vertically.",
    "«Скорость вверх/вниз» делает обзор по вертикали быстрее, чем по горизонтали: в большинстве игр вертикаль поворачивается медленнее.",
)
add("Match the game", "Под игру")
add("Game dead zone", "Мёртвая зона игры")
add("Dead zone per direction", "Мёртвая зона по осям")
add(
    "Game dead zone is how much stick movement the game ignores. Raise it until small, slow movements move the camera, and lower it if the camera creeps when you're nearly still.",
    "«Мёртвая зона игры» — сколько движения стика игра игнорирует. Увеличивайте, пока мелкие медленные движения не начнут двигать камеру, и уменьшайте, если камера ползёт, когда вы почти неподвижны.",
)
add(
    "Dead zone per direction pushes left/right and up/down past the dead zone separately, so the small part of a diagonal correction isn't lost. Try it if slight up/down adjustments get ignored while moving sideways, or the other way round.",
    "«Мёртвая зона по осям» проводит влево-вправо и вверх-вниз через мёртвую зону отдельно, чтобы не терялась малая часть диагональной поправки. Попробуйте, если мелкие вертикальные поправки теряются при движении вбок, или наоборот.",
)
add("Fine aim boost", "Усиление точного прицела")
add(
    "Undoes games slowing down small stick movements. Raise it if small corrections feel sluggish, lower it if they overshoot. 1 turns it off.",
    "Отменяет замедление мелких движений стика в игре. Увеличьте, если мелкие поправки вялые, уменьшите, если проскакивают. Значение 1 отключает.",
)

# ---- Settings: virtual controls ----
add("Show", "Показывать")
add("Auto", "Автоматически")
add("Always show", "Всегда")
add("Never show", "Никогда")
add("Auto shows virtual controls when no supported controller is connected.", "«Автоматически» показывает виртуальные кнопки, когда не подключён поддерживаемый геймпад.")
add("Size", "Размер")
add("Small", "Малый")
add("Medium", "Средний")
add("Large", "Большой")
add("Opacity", "Прозрачность")
add(
    "Sticks normally start wherever your thumb lands in the lower half. Fixed sticks stay in one spot on each side instead, and a touch near one moves it straight away.",
    "Обычно стик появляется там, куда попал палец в нижней половине. «Закреплённые стики» остаются на месте с каждой стороны, и касание рядом сразу двигает их.",
)
add("Virtual Controls", "Виртуальные кнопки")

# ---- Settings: audio ----
add("Microphone", "Микрофон")
add("%@ doesn't have access to the microphone. Turn it on in Settings › Apps › %@.", "У приложения «%@» нет доступа к микрофону. Включите его в «Настройки › Приложения › %@».")
add("Sends your voice to the PS5 for game and party chat. Tap the mic button in the bottom-left corner of the stream to mute it.", "Отправляет ваш голос на PS5 в игровой и групповой чат. Кнопка микрофона в левом нижнем углу трансляции выключает его.")
add(
    "On the phone's speaker, echo cancellation stops your party hearing the game. With AirPods or other Bluetooth headphones the phone's mic is used, unless you're on iOS 26 with AirPods that support high-quality recording.",
    "На динамике телефона эхоподавление не даёт собеседникам слышать игру. С AirPods или другими Bluetooth-наушниками используется микрофон телефона, кроме iOS 26 с AirPods, поддерживающими запись в высоком качестве.",
)
add("Keep playing in the background", "Продолжать в фоне")
add(
    "The game audio keeps playing when you switch to another app, and the stream stays connected for as long as you're away. The picture and controller pause, and the microphone is muted until you come back.",
    "Звук игры продолжает играть, когда вы уходите в другое приложение, и трансляция остаётся подключённой, пока вас нет. Картинка и геймпад встают на паузу, микрофон выключен до возвращения.",
)
add(
    "When it's off, or another app starts playing audio, iOS only gives Озвучка about 30 seconds before it disconnects. It reconnects when you come back.",
    "Если эта опция выключена или звук начинает играть другое приложение, iOS даёт «Озвучке» около 30 секунд до отключения. При возвращении она подключится снова.",
)

# ---- Settings: debug ----
add("Frame capture button", "Кнопка захвата кадров")
add(
    "Adds a button at the bottom left of the stream that saves the last couple of seconds of frames, real and generated, to %@ › Frame captures. Uses up to about 800 MB of memory while on.",
    "Добавляет в левый нижний угол трансляции кнопку, которая сохраняет последние пару секунд кадров — настоящих и сгенерированных — в «%@ › Захваты кадров». Пока включено, занимает до 800 МБ памяти.",
)

# ---- Settings: video ----
add("Resolution", "Разрешение")
add("Frame rate", "Частота кадров")
add("60 fps", "60 кадров/с")
add("30 fps", "30 кадров/с")
add("Starting bitrate", "Начальный битрейт")
add("Bitrate", "Битрейт")
add("Codec", "Кодек")
add("HDR", "HDR")
add("Video", "Видео")
add("Video for %@", "Видео для %@")
add(
    "PS5 Remote Play tops out at 1080p60. HDR needs H.265 and HDR turned on in the PS5's video output settings. Changing these reconnects the stream.",
    "Remote Play на PS5 ограничен 1080p60. Для HDR нужен H.265 и включённый HDR в настройках видеовыхода PS5. Изменение этих параметров переподключает трансляцию.",
)
add(
    "The PS5 may cap the bitrate below what you ask for, so watch the stats overlay. Above 100 Mbps needs a strong connection (ideally the PS5 on Ethernet and 5 GHz or 6 GHz Wi-Fi) or you may see stutter.",
    "PS5 может ограничить битрейт ниже запрошенного — следите за оверлеем статистики. Выше 100 Мбит/с нужно сильное соединение (лучше PS5 по кабелю и Wi-Fi 5 или 6 ГГц), иначе возможны рывки.",
)
add(
    "To give one console its own video and network settings, swipe left on it in the console list and tap Settings.",
    "Чтобы задать одной консоли свои настройки видео и сети, смахните её в списке влево и нажмите «Настройки».",
)
add("Network for %@", "Сеть для %@")
add("Smooth network hiccups", "Сглаживать сбои сети")
add(
    "For Wi-Fi that stutters. Waits a little longer for late video, keeps the picture moving (briefly smeared) instead of freezing when a frame is lost, and evens out uneven frames by holding one or two back. That adds up to about 17 ms per frame held, only while the network is acting up, and goes back to normal once it's calm. The stats overlay shows what it's doing. Changing this reconnects the stream.",
    "Для Wi-Fi с рывками. Дольше ждёт опоздавшее видео, не замораживает картинку при потере кадра (на миг размазывая её), а неровные кадры выравнивает, придерживая один-два. Это добавляет около 17 мс задержки за придержанный кадр, только пока сеть сбоит, и проходит, когда она успокаивается. Оверлей статистики показывает, что происходит. Изменение переподключает трансляцию.",
)
add("Takion v20 protocol", "Протокол Takion v20")
add(
    "Offers the PS5 the newer stream protocol that recent official apps use. The PS5 decides; if it doesn't answer, the stream stays on the usual protocol. There's no measured latency gain yet, so compare with it off. The stats overlay shows which one is in use. Changing this reconnects the stream.",
    "Предлагает PS5 более новый протокол трансляции, который используют свежие официальные приложения. Решает PS5: если она не отвечает, остаётся обычный протокол. Выигрыша в задержке пока не измерено, поэтому сравните с выключенным. Оверлей статистики показывает, какой используется. Изменение переподключает трансляцию.",
)

# ---- Console settings ----
add("IP address or hostname", "IP-адрес или имя хоста")
add("Remote address", "Удалённый адрес")
add(
    "For playing away from home without PSN. When %@ isn't found on the local network, the app uses this address instead, such as your home's public IP or a dynamic DNS name. Your router needs to forward TCP 9295 and UDP 9295, 9296, 9297 and 9302 to %@, which should have a reserved local IP. IPv4 only.",
    "Для игры вне дома без PSN. Если %@ не найдена в локальной сети, приложение использует этот адрес — например, ваш внешний IP или имя динамического DNS. Роутер должен пробрасывать TCP 9295 и UDP 9295, 9296, 9297 и 9302 на %@, у которой должен быть закреплён локальный IP. Только IPv4.",
)
add("Custom settings", "Свои настройки")
add(
    "Give %@ its own video and network settings, for example when it's on Ethernet and your other console is on Wi-Fi. Display and controller settings are always shared. While you play %@, changes to video and network settings in the stream menu are saved here.",
    "Задайте %@ свои настройки видео и сети, например если она подключена кабелем, а другая консоль — по Wi-Fi. Настройки изображения и геймпада общие всегда. Пока вы играете на %@, изменения видео и сети в меню трансляции сохраняются здесь.",
)

# ---- Help ----
add("Preparing diagnostics…", "Готовлю диагностику…")
add("Share diagnostics", "Поделиться диагностикой")
add("Report a problem on GitHub", "Сообщить о проблеме на GitHub")
add(
    "The report has your phone model, screen details, settings and the app's logs since it was opened. IP addresses, keys, account IDs and console names are removed. Share it before closing the app, so the logs still cover the problem.",
    "В отчёте — модель телефона, параметры экрана, настройки и логи приложения с момента запуска. IP-адреса, ключи, ID аккаунтов и имена консолей удалены. Поделитесь им до закрытия приложения, чтобы логи ещё охватывали проблему.",
)
add("Couldn't prepare diagnostics", "Не удалось подготовить диагностику")
add("Try sharing diagnostics again.", "Попробуйте поделиться диагностикой ещё раз.")

# ---- Stream view ----
add("Marketing Screenshot", "Рекламный скриншот")
add("Frame generation %@. Tap to turn it %@.", "Генерация кадров: %@. Коснитесь, чтобы включить %@.")
add("on", "вкл.")
add("off", "выкл.")
add("Tap here for frame generation", "Коснитесь здесь для генерации кадров")
add("Save the last few seconds of frames", "Сохранить последние секунды кадров")
add("Unmute microphone", "Включить микрофон")
add("Mute microphone", "Выключить микрофон")
add("Your %@ is getting hot. Switching to 30 fps in settings will help it cool down.", "Ваш %@ нагревается. Переключение на 30 кадров/с в настройках поможет ему остыть.")
add("Checking the connection… %lld s", "Проверяю соединение… %lld с")
add("Keep playing, ideally something busy", "Продолжайте играть, лучше в насыщенном сценарии")
add("Keep current", "Оставить как есть")
add("Check again", "Проверить снова")
add("Applying reconnects the stream.", "Применение переподключит трансляцию.")
add("Connecting to %@…", "Подключаюсь к %@…")
add("Putting %@ in rest mode…", "Перевожу %@ в режим отдыха…")
add("Incorrect PIN, try again", "Неверный PIN, попробуйте ещё раз")
add("Enter your Remote Play PIN", "Введите PIN Remote Play")
add("Connection lost. Reconnecting…", "Связь потеряна. Переподключаюсь…")
add("Attempt %lld of %lld", "Попытка %lld из %lld")
add("Reconnecting with new settings…", "Переподключаюсь с новыми настройками…")
add("%@ isn't ready yet. Attempt %lld", "%@ ещё не готова. Попытка %lld")
add("Disconnected", "Отключено")
add("Close", "Закрыть")
add("Reconnect", "Переподключиться")
add("No controller connected", "Геймпад не подключён")
add(
    "Turn on your controller or pair it in Settings › Bluetooth, and %@ connects as soon as it's found. You can also play with virtual controls or connect without controls.",
    "Включите геймпад или подключите его в «Настройки › Bluetooth», и %@ подключится, как только он найдётся. Можно играть виртуальными кнопками или подключиться без геймпада.",
)
add("Use virtual controls", "Виртуальные кнопки")
add("Connect without controls", "Без геймпада")
add("Turn your phone sideways", "Поверните телефон горизонтально")
add("%@ connects once you're in landscape.", "%@ подключится, когда вы повернёте телефон.")
add("Turn to landscape to keep playing.", "Поверните горизонтально, чтобы продолжить.")
add("Disconnect", "Отключиться")
add("Open your phone to play", "Раскройте телефон для игры")
add("%@ connects as soon as you unfold.", "%@ подключится, как только вы раскроете телефон.")
add("Play here anyway", "Всё равно играть здесь")
add("Paused", "Пауза")
add("Unfold to keep playing.", "Раскройте телефон, чтобы продолжить.")
add("Resume", "Продолжить")
add("Put console in rest mode", "Перевести консоль в режим отдыха")
add("Battery", "Батарея")
add("Temperature", "Температура")
add("Switch to 30 fps to cool down", "Перейти на 30 кадров/с для охлаждения")
add("iPad", "iPad")
add("Phone", "Телефон")
add("Stop the connection check", "Остановить проверку соединения")
add("Optimise connection", "Оптимизировать соединение")
add("Connection", "Соединение")
add(
    "Watches the next %lld seconds of the stream for lost video, then suggests a bitrate (and network smoothing) you can apply with one tap. Play something with plenty of movement while it checks, since the PS5 sends much less on menus and quiet scenes.",
    "Смотрит следующие %lld секунд трансляции на потери видео, затем предложит битрейт (и сглаживание сети), который можно применить одним касанием. Пока идёт проверка, играйте в сценарий с движением: на меню и спокойных сценах PS5 передаёт гораздо меньше.",
)
add("Озвучивать субтитры", "Озвучивать субтитры")
add("Настройки озвучки", "Настройки озвучки")
add("Читает субтитры из картинки с PS5 и говорит их по-русски. Камера не используется, звук игры на время реплики приглушается.", "Читает субтитры из картинки с PS5 и говорит их по-русски. Камера не используется, звук игры на время реплики приглушается.")
add("Virtual controls this session", "Виртуальные кнопки в этой сессии")
add("Use saved virtual controls setting", "Использовать сохранённую настройку")
add("Marketing screenshot mode", "Режим рекламного скриншота")
add("Save screenshot", "Сохранить скриншот")
add(
    "Screenshot mode keeps virtual controls and shortcuts visible while you frame the shot. Save screenshot saves a PNG to %@, then returns the controls to normal.",
    "Режим скриншота оставляет виртуальные кнопки и ярлыки на виду, пока вы выстраиваете кадр. «Сохранить скриншот» пишет PNG в «%@», затем возвращает кнопки в обычный вид.",
)
add("Type on your %@", "Ввод на %@")
add("Text", "Текст")
add("Send", "Отправить")
add("Saved %@ to %@.", "Сохранено %@ в %@.")
add("Couldn't save the screenshot. %@", "Не удалось сохранить скриншот. %@")

# ---- Dub page ----
add_ru("Озвучивать субтитры", "Dub subtitles")
add_ru("Читать с экрана игры", "Read from the game screen")
add_ru("Озвучка читает субтитры прямо из картинки, которую присылает PS5, и говорит их по-русски поверх игры. Камера не используется.", "Dub reads the subtitles straight off the picture the PS5 sends and speaks them in Russian over the game. No camera is used.")
add_ru("Распознавание", "Recognition")
add_ru("Где искать текст", "Where to look for text")
add_ru("Язык субтитров", "Subtitle language")
add_ru("Когда говорить", "When to speak")
add_ru("Нижняя полоса", "Bottom band")
add_ru("Нижняя треть", "Lower third")
add_ru("Нижняя треть без края", "Lower third, off the edge")
add_ru("Центр", "Centre")
add_ru("Весь экран", "Whole screen")
add_ru("Обычное место субтитров в играх — работает в большинстве", "Where games usually put subtitles — works in most of them")
add_ru("Если в игре две строки или подпись говорящего", "For two-line subtitles or a speaker's name")
add_ru("Если игра рисует свою полосу под субтитрами", "When the game draws its own bar under the subtitles")
add_ru("Если субтитры выше центра экрана", "When subtitles sit above the middle of the screen")
add_ru("Медленнее, но находит текст где угодно", "Slower, but finds text anywhere")
add_ru("Английский", "English")
add_ru("Русский", "Russian")
add_ru("Определять сам", "Detect automatically")
add_ru("Сразу", "Right away")
add_ru("С паузой", "With a pause")
add_ru("Быстрее, иногда начнёт строку, которую игра ещё дописывает", "Faster; may start a line the game is still writing")
add_ru("Ждёт, пока строка дорисуется целиком", "Waits until the line is complete")
add_ru("Лучший доступный", "Best available")
add_ru("Прослушать", "Listen")
add_ru("Привет! Это голос, которым я буду озвучивать игру.", "Hello! This is the voice I'll dub the game with.")
add_ru("Русские голоса не найдены. Добавьте голос в Настройки › Универсальный доступ › Устный контент › Голоса › Русский.", "No Russian voices found. Add one in Settings › Accessibility › Spoken Content › Voices › Russian.")
add_ru("Скорость речи", "Speaking rate")
add_ru("Громкость голоса", "Voice volume")
add_ru("Приглушать игру", "Duck the game")
add_ru("Приглушение опускает звук игры, пока говорит голос. Более качественные русские голоса скачиваются в настройках iOS.", "Ducking lowers the game audio while the voice talks. Better Russian voices are downloaded in iOS Settings.")
add_ru("Отладка", "Debug")
add_ru("Показывать распознанную строку", "Show the recognized line")
add_ru("Строка появится внизу экрана во время игры. Помогает понять, правильно ли выбрана область субтитров.", "The line appears at the bottom of the screen during play. It shows whether the subtitle area is set right.")
add_ru("Настройки озвучки", "Dub settings")
add_ru("Озвучка", "Dub")
add_ru("Включена", "On")
add_ru("Выключена", "Off")

# ---- Language ----
add("Language", "Язык")
add("Interface language", "Язык интерфейса")
add("The dubbing voice always speaks Russian; this only changes the app's own text.", "Голос озвучки всегда говорит по-русски; здесь меняется только текст приложения.")
add("Как в системе", "Как в системе")

# ---- Connection check ----
add("Couldn't check the connection", "Не удалось проверить соединение")
add("The stream wasn't running long enough. Try again while playing.", "Трансляция шла слишком мало. Попробуйте ещё раз во время игры.")
add("1 frame", "1 кадр")
add("%lld frames", "%lld кадров")
add(" Ping is high (%lld ms), so a 5 GHz network or the PS5 on Ethernet would help too.", " Пинг высокий (%lld мс), поэтому поможет сеть 5 ГГц или PS5 по кабелю.")
add("%@ of packets and %@ were lost in %lld seconds at %lld Mbps.", "%@ пакетов и %@ потеряно за %lld секунд при %lld Мбит/с.")
add(" Try %lld Mbps.", " Попробуйте %lld Мбит/с.")
add(" Try %lld Mbps with network smoothing on.", " Попробуйте %lld Мбит/с со сглаживанием сети.")
add(" The bitrate is already low, so try network smoothing, or move closer to the router.", " Битрейт уже низкий, поэтому попробуйте сглаживание сети или подойдите ближе к роутеру.")
add(" The bitrate is already low. Moving closer to the router, or the PS5 on Ethernet, should help.", " Битрейт уже низкий. Поможет близость к роутеру или PS5 по кабелю.")
add("Your connection is dropping video", "Соединение теряет видео")
add("Lost %@ in %lld seconds at %lld Mbps. That's a small hitch now and then.", "Потеряно %@ за %lld секунд при %lld Мбит/с. Это редкие мелкие сбои.")
add(" Network smoothing should ride these out.", " Сглаживание сети должно их сгладить.")
add(" Keep the current settings.", " Оставьте текущие настройки.")
add("Mostly smooth, a few hiccups", "В целом плавно, редкие сбои")
add("No loss, but not a full test", "Потерь нет, но проверка неполная")
add("Nothing was lost, but the PS5 only sent up to %lld of the %lld Mbps you asked for. That's normal on menus and quiet scenes. Check again during busy gameplay to see whether a higher bitrate would hold up.", "Потерь не было, но PS5 передавала лишь до %lld из запрошенных %lld Мбит/с. Это нормально в меню и спокойных сценах. Проверьте снова в насыщенном геймплее, выдержит ли больший битрейт.")
add("Clean connection", "Чистое соединение")
add("No loss at %lld Mbps. You could try %lld Mbps for a sharper picture in busy scenes, then check again.", "Потерь при %lld Мбит/с нет. Можно попробовать %lld Мбит/с для более чёткой картинки в насыщенных сценах, затем проверить снова.")
add("No loss at %lld Mbps. Your current settings are a good fit.", "Потерь при %lld Мбит/с нет. Текущие настройки хорошо подходят.")
add("Use %lld Mbps and smoothing", "Включить %lld Мбит/с и сглаживание")
add("Use %lld Mbps", "Включить %lld Мбит/с")
add("Turn on smoothing", "Включить сглаживание")
add("Apply", "Применить")

# ---- Controller test ----
add("Recentre", "Отцентрировать")
add("Pressed", "Нажато")
add("Touchpad", "Тачпад")
add("Left stick", "Левый стик")
add("Right stick", "Правый стик")
add("L2 / R2", "L2 / R2")
add("No controller", "Нет геймпада")
add("Buttons show as the PS5 sees them, mapped by position (the bottom face button is Cross). Select shows as Create, or Touchpad if Select button is touchpad click is on.", "Кнопки показаны так, как их видит PS5, по расположению (нижняя кнопка — Cross). Select показывается как Create или как Touchpad, если включено «Кнопка Select — нажатие тачпада».")
add("Touch the touchpad on screen to test touching the stream: drag to move a finger on it, tap to click it. Fingers on the controller's own touchpad show in orange.", "Коснитесь тачпада на экране, чтобы проверить касания в трансляции: проведите пальцем, чтобы двигать его, коснитесь — чтобы нажать. Пальцы на тачпаде самого геймпада показаны оранжевым.")
add("The controller turns as you turn yours. Hold it the way you normally do and tap Recentre to show that front-on; it's remembered for next time.", "Геймпад поворачивается вслед за вашим. Держите его как обычно и нажмите «Отцентрировать», чтобы показать его прямо; это запомнится.")
add("While this screen is open, the PS5 doesn't get anything from your controller, and the game's rumble and lights don't reach it.", "Пока этот экран открыт, PS5 не получает ничего от вашего геймпада, а вибрация и подсветка игры до него не доходят.")
add("Motion: %@", "Движение: %@")
add("Held still and flat, the gyro should read near zero and Accel Y about +1 g.", "Если держать неподвижно и ровно, гироскоп должен показывать около нуля, а ускорение по Y — примерно +1 g.")
add("This controller reports gravity on different axes from its gyro. Matched up by how it turns: %@.", "Этот геймпад передаёт гравитацию по другим осям, чем гироскоп. Оси сопоставлены по повороту: %@.")
add("Rumble left (heavy motor)", "Вибрация слева (сильный мотор)")
add("Rumble right (light motor)", "Вибрация справа (слабый мотор)")
add("Rumble both", "Вибрация с обеих сторон")
add("Haptics: low thud", "Отдача: низкий удар")
add("Haptics: high buzz", "Отдача: высокое жужжание")
add("Rumble and haptics: %@", "Вибрация и отдача: %@")
add("Haptics play the kind of signal a PS5 game sends a DualSense. Controllers without motors, like a Backbone, play everything on the phone.", "Отдача воспроизводит сигнал, который игра на PS5 посылает DualSense. Геймпады без моторов, вроде Backbone, играют всё на телефоне.")
add("Effect", "Эффект")
add("Resistance", "Сопротивление")
add("Weapon", "Курок")
add("Pull L2 or R2 to feel it. Resistance pushes back from a third of the way down, Weapon resists then gives way like a gun trigger, and Vibration buzzes. Without a DualSense, controllers with trigger motors (Xbox) or the phone play a click or buzz instead.", "Нажмите L2 или R2, чтобы почувствовать. «Сопротивление» давит с трети хода, «Курок» сопротивляется, а затем поддаётся, как спуск у пистолета, «Вибрация» жужжит. Без DualSense геймпады с моторами в курках (Xbox) или телефон дают щелчок или жужжание.")
add("Player", "Игрок")
add("Lightbar and player lights", "Подсветка и огни игрока")
add("Leaving this screen puts the lights back how they were.", "При выходе с этого экрана подсветка вернётся как была.")
add("This controller has no lightbar iOS can change.", "У этого геймпада нет подсветки, которой может управлять iOS.")
add("Phone gyro", "Гироскоп телефона")
add("Controller gyro", "Гироскоп геймпада")
add("Phone", "Телефон")

# ---- Runtime messages ----
add("Saving…", "Сохраняю…")
add("Saved %lld frames: %@ › Frame captures › %@", "Сохранено %lld кадров: %@ › Захваты кадров › %@")
add("Capture failed: %@", "Захват не удался: %@")
add("Sign-in didn't return a code. Try again.", "Вход не вернул код. Попробуйте ещё раз.")
add("PSN rejected the request: %@", "PSN отклонила запрос: %@")
add("Find it on the PS5 under Settings › System › System Software › Console Information.", "Найдите его на PS5 в «Настройки › Система › Сведения о системе › Информация о консоли».")
add("The PS5 needs to be on, or in rest mode with Remote Play enabled, and on the same Wi-Fi.", "PS5 должна быть включена или в режиме отдыха с включённым Remote Play и в той же Wi-Fi сети.")

add("H.265 (HEVC)", "H.265 (HEVC)")
add("H.264", "H.264")
add("Light", "Слабая")
add("Full", "Полная")
add("https://remoteplay.dl.playstation.net/…?code=…", "https://remoteplay.dl.playstation.net/…?code=…")
add("…", "…")
add("When it's off, or another app starts playing audio, iOS only gives %@ about 30 seconds before it disconnects. It reconnects when you come back.", "Если эта опция выключена или звук начинает играть другое приложение, iOS даёт «%@» около 30 секунд до отключения. При возвращении она подключится снова.")

# ---- Voices and speakers ----
add_ru("Различать говорящих", "Tell speakers apart")
add_ru("Говорящие", "Speakers")
add_ru("Если субтитр начинается с имени — «ДЖОН: Привет» или имя стоит строкой выше — озвучка даёт каждому персонажу свой голос: мужчине мужской, женщине женский. Один и тот же персонаж всегда говорит одним голосом, а двое мужчин в сцене звучат по-разному.", "When a subtitle starts with a name — \"JOHN: Hello\" or the name on the line above — each character gets a voice of their own: a man a male voice, a woman a female one. The same character always keeps the same voice, and two men in a scene don't sound alike.")
add_ru("Мужской голос", "Male voice")
add_ru("Женский голос", "Female voice")
add_ru("Подобрать сам", "Pick automatically")
add_ru("Мужских голосов в сцене: %lld", "Male voices in a scene: %lld")
add_ru("Женских голосов в сцене: %lld", "Female voices in a scene: %lld")
add_ru("Если имя не узнать", "When the name is unclear")
add_ru("Голоса по полу", "Voices by gender")
add_ru("Из одного голоса iOS можно сделать несколько: озвучка меняет его высоту. Скачанные голоса — «Улучшенный» и «Премиум» в настройках iOS — звучат заметно лучше, чем изменение высоты, и подставляются первыми.", "Several voices are made from the one iOS provides by changing its pitch. Voices you download — Enhanced and Premium in iOS Settings — sound much better than a pitch change and are used first.")
add_ru("Голос", "Voice")
add_ru("Голос рассказчика", "Narrator voice")
add_ru("Рассказчик говорит строки без имени. Приглушение опускает звук игры, пока говорит голос. Более качественные русские голоса скачиваются в настройках iOS.", "The narrator speaks lines with no name. Ducking lowers the game audio while the voice talks. Better Russian voices are downloaded in iOS Settings.")
add_ru("Привет! Так будет звучать этот голос в игре.", "Hello! This is how this voice will sound in the game.")
add_ru("Мужской", "Male")
add_ru("Женский", "Female")
add_ru("%@ — ниже", "%@ — lower")
add_ru("%@ — выше", "%@ — higher")
add_ru("%@ — мужской", "%@ — male")
add_ru("%@ — низкий мужской", "%@ — low male")
add_ru("%@ — женский", "%@ — female")
add_ru("%@ — высокий женский", "%@ — high female")
add_ru("Системный голос", "System voice")

# ---- Simplified PSN sign-in ----
add_ru("Вход в PSN", "Sign in to PSN")
add_ru("Отмена", "Cancel")
add_ru("Получаю ID аккаунта…", "Getting your account ID…")
add_ru("Не удалось получить ID аккаунта", "Couldn't get account ID")
add_ru("ОК", "OK")
add_ru("Войти через Safari", "Sign in with Safari")
add_ru("Вставить код", "Paste a code")
add_ru("Не получается войти здесь?", "Can't sign in here?")
add_ru("Ключи доступа и менеджеры паролей не работают в окне внутри приложения. Войдите в Safari и вставьте полученный адрес — или вставьте один код.", "Passkeys and password managers don't work in a window inside the app. Sign in with Safari and paste the address you end up on — or just paste the code.")
add_ru("Открыть Safari", "Open Safari")
add_ru("Вставить адрес", "Paste the address")
add_ru("Открыть вход в PSN в Safari", "Open PSN sign-in in Safari")
add_ru("Войдите как обычно. Вы попадёте на пустую страницу или страницу с ошибкой на remoteplay.dl.playstation.net — так и должно быть. Скопируйте весь адрес из строки браузера и вернитесь сюда.", "Sign in as usual. You'll end up on a blank or error page on remoteplay.dl.playstation.net — that's expected. Copy the whole address from the browser and come back here.")
add_ru("Адрес вида https://remoteplay…?code=…", "Address like https://remoteplay…?code=…")
add_ru("Продолжить", "Continue")
add_ru("Адрес после входа", "The address after signing in")
add_ru("Код из адреса работает один раз и живёт несколько минут, поэтому вставляйте его сразу. Можно вставить и один код без адреса.", "The code in the address works once and expires after a few minutes, so paste it straight away. A bare code works too.")
add_ru("Вход через Safari", "Sign in with Safari")
add_ru("Закрыть", "Close")
add_ru("Это не похоже на адрес после входа. Он должен начинаться с %@ и содержать code=…", "That doesn't look like the address after signing in. It should start with %@ and contain code=…")


def write(path, table):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write("/* Generated by scripts/make-strings.py */\n\n")
        for key in sorted(table):
            f.write('"%s" = "%s";\n\n' % (
                key.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n'),
                table[key].replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n'),
            ))

write("App/Resources/en.lproj/Localizable.strings", EN)
write("App/Resources/ru.lproj/Localizable.strings", RU)
print("en:", len(EN), "ru:", len(RU))
