# UALL: Extra Quest Texts

**UALL: Extra Quest Texts** is an unofficial add-on for UALL. It adds Ukrainian quest texts and NPC speech that UALL does not have yet.

**The added translations are made by AI.** They follow UALL's terminology, but mistakes are possible.

### What it does

- Adds missing quest objectives, objective tracker lines, progress and turn-in texts, NPC speech and conversations, books and letters.
- UALL's own translation always comes first. When UALL adds its own text, you will see UALL's version after a game restart.
- Checks every part of a quest separately, so one quest can use both UALL's texts and these.
- Some of UALL's translations do not show up because the game's punctuation differs slightly. This addon takes those lines from your installed UALL and shows them. They are UALL's work, and no UALL texts are copied into this addon.
- Leaves the original English where neither addon has a translation.

### Current state

Missing quest texts are covered for Legion, Dragonflight, The War Within and Midnight, and objective tracker lines for all expansions. NPC speech is mostly covered from The Burning Crusade to Midnight, and some books are translated. Older content is still being translated and will come in updates, so you will still meet English lines there.

UALL is required. This addon does not replace it and does not change its files. It is not affiliated with the authors of UALL or with Blizzard Entertainment.

---

## Українською

**UALL: Extra Quest Texts** — неофіційне доповнення до UALL. Воно додає українські тексти квестів і репліки NPC, яких в UALL ще немає.

**Додані переклади зроблено ШІ.** Вони спираються на термінологію UALL, але помилки можливі.

- Додає відсутні цілі квестів, рядки цілей у трекері, тексти прогресу й здачі, репліки та розмови NPC, книжки й листи.
- Переклад самого UALL завжди має перевагу. Коли UALL додасть свій текст, після перезапуску гри показуватиметься він.
- Перевіряє кожну частину квесту окремо, тож в одному квесті можуть бути тексти і UALL, і звідси.
- Деякі переклади UALL не показуються, бо пунктуація в грі трохи відрізняється. Доповнення бере ці рядки з установленого у вас UALL і показує їх. Це робота авторів UALL, і в саме доповнення їхні тексти не скопійовано.
- Якщо перекладу немає ніде, лишається англійський оригінал.

**Поточний стан.** Відсутні тексти квестів перекладено для Legion, Dragonflight, The War Within і Midnight, а рядки цілей у трекері — для всіх доповнень. Репліки NPC здебільшого перекладено від The Burning Crusade до Midnight, а також частину книжок. Старіший вміст ще в роботі й з'явиться в оновленнях, тож там траплятиметься англійська.

Потрібен встановлений UALL: доповнення його не замінює і не змінює його файлів. Воно не пов'язане з авторами UALL чи Blizzard Entertainment.

Помітили помилку? Напишіть у коментарях назву квесту або ім'я NPC і саму фразу.

## Repository

The addon is in the repository root. `source/` holds the Ukrainian translations the Lua tables are built from: `id|text`, where the id is the quest or broadcast text id. Player replies are only in `Gossip.lua`.
