<p align="center">
  <a href="https://github.com/rotaruandrei93/aux-addon-ClassicAPI-HearthDB/releases/latest"><img src="docs/images/header.jpg" alt="aux: buy low, sell high, skip the clicking. The auction house, rebuilt for World of Warcraft 1.12 and Turtle WoW" width="100%"></a>
</p>

<p align="center">
  <a href="https://github.com/rotaruandrei93/aux-addon-ClassicAPI-HearthDB/releases/latest"><img src="https://img.shields.io/github/v/release/rotaruandrei93/aux-addon-ClassicAPI-HearthDB?label=Download&style=for-the-badge&color=d4a017" alt="Download the latest version"></a>
  <img src="https://img.shields.io/badge/WoW-1.12.1%20%2F%20Turtle%20WoW-8b5a2b?style=for-the-badge" alt="For WoW 1.12.1 and Turtle WoW">
  <img src="https://img.shields.io/badge/Themes-Blizzard%20%7C%20Modern%20%7C%20pfUI%20%7C%20ForeverUI-2f6db5?style=for-the-badge" alt="Four themes: Blizzard, Modern, pfUI and ForeverUI">
</p>

<h3 align="center">Somebody just listed Felcloth at 41% of its usual price.<br>Would you have noticed?</h3>

<p align="center">
<b>aux</b> replaces the auction house window with one built for making gold.<br>
It reads every page for you, remembers what things are worth, and shows you which auctions are bargains.
</p>

<p align="center"><img src="docs/images/scan.gif" alt="A search running: the progress bar fills while bargains arrive" width="95%"></p>

---

## ⚡ In 10 seconds

- 🔍 **Search everything at once.** No more clicking *Next page*. aux scans all the pages and sorts them as one list.
- 💰 **Spot bargains by colour.** Every auction shows its price as a percentage of its usual value. Blue and green are cheap.
- 📦 **Sell a whole bag in a few clicks.** Pick a stack size and a count. aux builds the stacks and posts them.
- 🎒 **Right-click your bags.** Search for an item or put it up for sale straight from your bags.
- ✂️ **Undercut with one click.** Click a competitor's auction and aux sets your price just below it, by 1 copper or by any percentage you like.
- 🧠 **Prices that remember.** aux builds its own price history as you scan, and shows it in your tooltips.
- 🎨 **Four looks.** Classic Blizzard, clean Modern, pfUI or ForeverUI. Switch any time.

<p align="center"><a href="https://github.com/rotaruandrei93/aux-addon-ClassicAPI-HearthDB/releases/latest"><b>⬇️ Download aux</b></a></p>

---

## 🎨 One addon, four looks

Same features, same layout. aux picks the one that matches your UI by itself: ForeverUI, pfUI or Blizzard. Want another? Type `/aux theme` to switch, then `/reload`.

### Blizzard
*For the game's own UI. Red buttons, gold text: it looks like it came with the game.*

<p align="center"><img src="docs/images/theme-blizzard.png" alt="aux with the Blizzard theme" width="90%"></p>

### Modern
*Flat, dark and quiet. Nothing on screen but the numbers.*

<p align="center"><img src="docs/images/theme-modern.png" alt="aux with the Modern theme" width="90%"></p>

### pfUI
*Made for pfUI players. With pfUI installed, it uses your own colours, font and borders.*

<p align="center"><img src="docs/images/theme-pfui.png" alt="aux with the pfUI theme" width="90%"></p>

### ForeverUI
*Made for [ForeverUI](https://github.com/rotaruandrei93/ForeverUI-Turtle) players: its metal frame with the auctioneer's portrait, red buttons and golden tabs. It follows the Wildwood and Crypt themes of ForeverUI too. Needs ForeverUI installed.*

<p align="center"><img src="docs/images/theme-forever.png" alt="aux with the ForeverUI theme" width="90%"></p>

---

## 🔍 Find the deals

Type `trade goods/percent/80` and you only see trade goods at **80% of their usual price or less**. Click the **% Hist. Value** column to put the biggest bargains on top. Prefer clicking to typing? The **Filter Builder** writes the search for you.

- **Vendor deals:** tick the box and aux looks for auctions selling **for less than a vendor pays**, each time you open the auction house. You choose the least it has to earn you, like `5s` or `20%`. Buy, vendor, profit.
- **Real Time** mode keeps watching for new auctions while you wait.
- **Save** your best searches and run them again with one click.
- **Star items** you care about with Shift + Right-Click.
- **Alt + Click** a selected auction to buy it out or bid. No pop-up in the way.

Hunting for one item among hundreds of auctions? Turn on **Grouped** to get one line per item, then double-click to open it.

<p align="center"><img src="docs/images/grouped.png" alt="Grouped search results, with Felcloth opened to show its auctions" width="90%"></p>

---

## 📦 Post like a pro

Pick an item and you see **who you're up against**, at what price and in what stack size. Click one to undercut it, press **Post**, and aux splits your stacks and lists them all. It also remembers your settings for each item.

It even shows **what the vendor would pay**, so you can tell when an auction isn't worth the bother.

<p align="center"><img src="docs/images/post.png" alt="The Post tab: your bags on the left, prices and competing auctions on the right" width="90%"></p>

---

## 🧠 Know what it's worth, anywhere

<table>
  <tr>
    <td width="45%" align="center"><img src="docs/images/tooltip.png" alt="Item tooltip with vendor, auction and today's prices"><br><sub><b>In your tooltips:</b> the usual auction value, today's lowest price, vendor and disenchant values. Pick the ones you want.</sub></td>
    <td width="55%" align="center"><img src="docs/images/summary.png" alt="Purchase Summary listing items bought and gold spent"><br><sub><b>Purchase Summary:</b> what you bought and what it cost you, added up as you shop.</sub></td>
  </tr>
</table>

- Prices show up on **loot rolls, trades and mail** too, so you know what you're rolling on.
- Players running aux can **share the day's lowest prices** with each other over a chat channel. It's on by default; `/aux sharing` turns it off.

---

## 📥 Install in 3 steps

1. **Download** the latest `aux-addon-vX.Y.Z.zip` from the **[Releases page](https://github.com/rotaruandrei93/aux-addon-ClassicAPI-HearthDB/releases/latest)**. Pick the file named like that, *not* "Source code".
2. **Unzip** it into your `World of Warcraft\Interface\AddOns` folder.
   You should end up with `Interface\AddOns\aux-addon\aux-addon.toc`.
3. **Restart the game** and talk to an auctioneer. That's it!

> [!TIP]
> Nothing else is required. The usual prices fill in as you scan, so run a few searches on your first day and let aux learn your market.

> [!WARNING]
> The folder must be called exactly `aux-addon`, and you can only run one copy of aux at a time. Remove any older version first.

### Plays well with

All optional. aux uses them if you have them:

| Addon or mod | What you get |
|---|---|
| **[HearthDB](https://github.com/copypasteonly/HearthDB)** | Price history kept in a real database instead of a saved-variables file |
| **[ClassicAPI](https://github.com/brues-code/ClassicAPI)** | An options menu under Escape, and faster bag and item lookups |
| **DucielPerf 1.0.1+** | A faster item index |
| **[AuctionQueryThrottle](https://github.com/brues-code/AuctionQueryThrottle)** | Faster paging on servers that allow it |
| **pfUI** | The pfUI theme follows your own setup, and its price list tells aux what vendors pay |
| **[ForeverUI](https://github.com/rotaruandrei93/ForeverUI-Turtle)** | The ForeverUI theme draws aux with its art |
| **ShaguTweaks** | Vendor prices for items you haven't sold yet |

---

## 📖 The manual

Click a section to open it.

<details>
<summary><b>🖱️ Shortcuts</b></summary>

- **Double-click** a grouped auction row to expand / collapse it
- **Alt + Left-Click** selected row for Buyout / Cancel
- **Alt + Right-Click** selected row for Bid / Cancel
- **Right-Click** an item in your bags to search for it (Search and Bids tabs) or post it (Post and Auctions tabs)
- **Alt + Right-Click** an item in your bags to do the other of the two
- **Shift + Right-Click** an item in your bags to use it as normal
- **Right-Click** a row to search for that item
- **Shift + Right-Click** a search result to toggle its item favorite
- **Ctrl + Click** a row to preview supported items
- **Shift + Click** a row to copy its link to chat
- **Left-Click** a header to sort
- **Right-Click** a price header to switch unit / stack pricing
- **Tab** accepts search autocompletion

</details>

<details>
<summary><b>🔎 Search filters</b></summary>

Queries are separated by `;`, while individual filter parts use `/`.

Examples:

```text
felcloth/exact/stack/5
recipe/usable/not/libram
armor/cloth/50/intellect/stamina
```

The built-in **Filter Builder** can be used as a visual tutorial for more advanced filters and logical operators.

</details>

<details>
<summary><b>📝 All commands</b></summary>

| Command | Function |
|---|---|
| `/aux` | Show current settings |
| `/aux db stats` | Show how old the price history is |
| `/aux db preview [days]` | Preview old prices and duplicate items (default 90 days) |
| `/aux db apply` / `/aux db cancel` | Delete / discard the previewed records |
| `/aux db auto <days>` / `/aux db auto off` | Expire old prices at login (off by default) |
| `/aux db purge` | Delete all price history of this market (asks first) |
| `/aux hdb` / `/aux hdb clean` | HearthDB status / remove the old SavedVariables copy |
| `/aux purchase sidebar` | Dock Purchase Summary beside the window |
| `/aux scale <factor>` | Change UI scale |
| `/aux undercut` | Toggle automatic undercutting |
| `/aux undercut 5` | Undercut by 5% (0 to 50; 0 = by 1 copper per stack, the default). Each price has its own **Undercut** box on the Post tab |
| `/aux undercut start 10` / `/aux undercut buyout 5` | Undercut the starting price / the buyout price by its own percentage |
| `/aux ignore owner` | Toggle waiting for auction owner names |
| `/aux post bid` | Toggle bid-price listing in Post |
| `/aux post duration 6` | Set 6-hour default duration |
| `/aux post duration 24` | Set 24-hour default duration |
| `/aux post duration 72` | Set 72-hour default duration |
| `/aux bag click auto` | Right-clicking a bag item depends on the open tab (default) |
| `/aux bag click search` / `/aux bag click post` | Right-clicking a bag item always searches / always posts |
| `/aux post stack` | Toggle saved stack size per item |
| `/aux crafting cost` | Toggle crafting-cost information |
| `/aux sharing` | Toggle LFT price sharing |
| `/aux theme` | Switch between auto, blizzard, modern, pfui and forever, or name one: `/aux theme auto` |
| `/aux show hidden` | Toggle hidden Post items |
| `/aux purchase summary` | Toggle Purchase Summary |
| `/aux tooltip value` | Toggle historical Value |
| `/aux tooltip daily` | Toggle Today value |
| `/aux tooltip merchant buy` | Toggle vendor-buy value |
| `/aux tooltip merchant sell` | Toggle vendor-sell value |
| `/aux tooltip disenchant value` | Toggle disenchant value |
| `/aux tooltip disenchant distribution` | Toggle disenchant distribution |
| `/aux clear item cache` | Clear aux item cache |
| `/aux populate wdb` | Populate local item cache |

</details>

<details>
<summary><b>📊 How prices are calculated</b></summary>

aux stores market information using two separate values:

- **Today** — the lowest unit buyout known for the current day
- **Value** — the long-term historical reference calculated from daily values

The daily minimum can come from your own Auction House scans or from compatible `AuxData` messages received through **LFT** when sharing is enabled.

At daily rollover, the minimum becomes a historical data point. aux keeps up to **11 daily values** and calculates an **age-weighted median** to keep the result stable without allowing repeated same-day scans to dominate the history.

Old prices can be cleaned up with `/aux db`. **Deleted history cannot be restored**, and the market is shared by your characters on this account.

Enable both tooltip values with:

```text
/aux tooltip value
/aux tooltip daily
```

</details>

<details>
<summary><b>🔗 Price sharing</b></summary>

Price sharing is enabled by default.

Toggle it with:

```text
/aux sharing
```

Messages use the format:

```text
AuxData,<item_key>,<unit_buyout_price>
```

Only a lower daily minimum is stored. Searches of **15 pages or more are not broadcast** to reduce LFT channel traffic.

</details>

<details>
<summary><b>⚙️ Compatibility and notes</b></summary>

- World of Warcraft 1.12.1
- Turtle WoW-style Auction House behaviour
- Turtle WoW custom-item cache / autocompletion support
- Optional ShaguTweaks vendor-value fallback
- Optional AuctionQueryThrottle support for faster client-side paging on compatible servers
- Existing aux SavedVariables format preserved
- Existing LFT `AuxData` message format preserved

- aux follows the normal `CanSendAuctionQuery()` flow. AuctionQueryThrottle can remove the vanilla client-side 5-second floor on compatible servers, but **server-side throttles still apply**.
- `Today` is the **lowest price seen today**, not simply the most recently scanned listing.
- Turtle WoW deposit costs can differ from the locally displayed estimate.
- ChatThrottleLib is kept intact for safe chat-rate handling.

</details>

<details>
<summary><b>🚀 What's different under the hood</b></summary>

This fork keeps aux's original behaviour and focuses on targeted low-risk improvements:

- Bounded WDB item-cache scanning to avoid large synchronous warm-cache bursts.
- Merchant bag-value refresh changed from permanent polling to one-shot deferred updates.
- Reduced listener and scheduler bookkeeping overhead.
- Daily Auction House minimum cache to avoid repeated SavedVariables parsing.
- Reduced allocations in historical-value calculations.
- Search, Auctions and Bids validation throttled to **10 Hz** instead of every frame.
- Post-tab heavy UI work only runs when something actually changes.
- Autopricing reuses historical, vendor-charge and disenchant calculations.
- Reduced tooltip scans and temporary table creation.
- Auction-listing rendering stops once all visible rows are filled.
- Selection lookup returns immediately once the selected auction is found.
- LFT price-sharing handler rejects unrelated traffic earlier and reuses cached daily minimums.
- Disenchant tooltip calculations are skipped when both disenchant tooltip options are disabled.

aux keeps the native Auction House query flow and waits for `CanSendAuctionQuery()` before requesting the next page. Optional client-side tools such as **[AuctionQueryThrottle](https://github.com/brues-code/AuctionQueryThrottle)** can reduce the vanilla 5-second client-side query delay on compatible servers. **Server-side rate limits still apply.** Embedded **ChatThrottleLib** remains unchanged for safe LFT price sharing.

</details>

---

<h3 align="center">Your next bargain is already listed.</h3>

<p align="center">
  <a href="https://github.com/rotaruandrei93/aux-addon-ClassicAPI-HearthDB/releases/latest"><img src="https://img.shields.io/badge/Download%20aux-free-d4a017?style=for-the-badge" alt="Download aux for free"></a>
</p>

<p align="center"><sub>The pictures on this page are mockups drawn from the addon's own layout and colours; items, sellers and prices are made up. See the <a href="CHANGELOG.md">changelog</a> for what's new.</sub></p>

## 🙏 Credits

Original **aux** by **shirsig**.

Turtle WoW adaptation and previous maintenance from **Otari98/aux-addon** and its contributors.

Blizzard-like theme by **Oldmana**.

Performance-focused maintenance of this fork by **Dusk-92**.

ClassicAPI fork 1.0.2 - 1.0.7 (options menu, database maintenance, grouped results, favorites) by **Hapto** and its contributors, with ideas from prodigeomix, lioryx, Nelethor and jrc13245.
