# Changelog

All notable changes to this fork are documented here.

## [1.10.0] - 2026-12-31

### Fixes
- The ForeverUI theme works with current versions of ForeverUI. Two pictures it used are gone from them, which made aux fall back to the blizzard theme. A missing picture no longer switches the theme off.

### Changed
- More of ForeverUI in the theme: the auctioneer's portrait in the metal frame, stone behind the window, the auction house's own page buttons, item plate and empty slots, bronze separators, its cast bar, and one font throughout.
- The theme follows the theme chosen in ForeverUI (Wildwood, Crypt).

## [1.9.0] - 2026-12-30

### Changed
- aux picks its theme by itself: the ForeverUI theme with ForeverUI, the pfUI theme with pfUI, the blizzard theme otherwise. With both, ForeverUI wins. This is the new default, `/aux theme auto`.
- Existing setups move to `auto` once, except those on the modern theme. A theme you pick afterwards stays.

## [1.8.0] - 2026-12-30

### Added
- A fourth theme, `forever`, for players of [ForeverUI](https://github.com/rotaruandrei93/ForeverUI-Turtle): its metal window frame, red buttons, golden tabs, search boxes, column heads, scroll bars and cast bar. Type `/aux theme forever`, then `/reload`. It uses the art of the installed ForeverUI; without it, aux shows the blizzard theme.
- aux tells you about the theme at login when it finds ForeverUI.

## [1.7.2] - 2026-12-29

### Fixes
- Post tab: the Undercut boxes are hidden while no item is selected, like the price boxes.

## [1.7.1] - 2026-12-29

### Changed
- Search tab: the minimum box of Vendor deals sits right next to its label.

## [1.7.0] - 2026-12-29

### Added
- Vendor deals: a box for how much cheaper than the vendor price an auction must be, as profit per auction (`5s`, `1g 20s`) or as a percentage (`20%`). The default is 1 silver.
- `vendor-percent/<number>` search filter: buyouts of at most that percentage of the vendor price.

## [1.6.0] - 2026-12-29

### Added
- Search tab: a **Vendor deals** checkbox. While it is on, aux searches the whole auction house for buyouts below what a vendor pays, right away and each time you open the auction house. It only lists them and never buys by itself, not even with Auto Buy filters.
- Vendor prices also come from pfUI's price list, for items aux has not seen at a vendor. Used by the vendor filters and the vendor price in tooltips.

### Fixes
- `vendor-profit` and `bid-vendor-profit` counted the full vendor price for every charge of items with charges, which could show auctions as profitable that were not.

## [1.5.0] - 2026-12-29

### Added
- Post tab: separate **Undercut** boxes for the starting price and the buyout price, next to each price. A percentage set before applies to both until you change one.
- `/aux undercut start <percent>` and `/aux undercut buyout <percent>`. `/aux undercut <percent>` sets both, and so does the options menu.

### Changed
- When you click an auction, the starting price is never set above the buyout, which would block posting.

## [1.4.1] - 2026-12-29

### Added
- Post tab: an **Undercut** box next to the prices sets the undercut percentage. The price follows as you type.

## [1.4.0] - 2026-12-29

### Added
- `/aux undercut <percent>` (0 to 50, decimals allowed), also in the options menu, sets how far below the selected auction your price goes. The default, 0, undercuts by 1 copper per stack as before.

### Fixes
- Undercutting a 1 copper auction no longer produces a price of 0.

## [1.3.0] - 2026-12-29

### Added
- Right-click an item in your bags to search for it or put it up for posting from any aux tab; aux switches to the right tab. **Alt + Right-Click** does the other of the two.
- `/aux bag click auto | search | post`, also in the options menu, sets what a plain right-click does. The default, `auto`, searches on the Search and Bids tabs and posts on the Post and Auctions tabs.
- Items that cannot be auctioned say so instead of doing nothing.

### Changed
- Alt + Right-Click no longer uses the item while the aux window is open. Shift + Right-Click still does.

## [1.2.0] - 2026-12-29

Merges the features of aux-addon-ClassicAPI 1.0.2 - 1.0.7 into this version. HearthDB storage, the pfui theme and the Auctions / Bids loading fixes are kept.

### Fixes
- pfui theme: the progress bar's bright edge and the "scanning" highlight stopped about 6% short of the right side at UI scales other than 1. They now follow the real edge of the bar.
- The scanning highlight slides out of the bar instead of being squeezed against its edge, and always starts from the left.
- The bar fills quickly once a scan is complete, no longer jumps backwards between the queries of a multi-part search, and stays empty when nothing is being scanned.
- The money frame border is bundled with the addon (from aux-addon), so it no longer depends on a client texture.

### Added
- Search Results: **Grouped** button that combines matching auctions; double-click a group to see its auctions.
- Item favorites (Shift-right-click a result, then Saved Searches > Item Favs) and **Clear Log** for recent searches.
- Purchase Summary: scrollable, follows the latest purchase, optional sidebar (`/aux purchase sidebar`).
- Post: auction versus vendor proceeds per stack.
- Price tooltips on loot rolls, trades, outgoing mail and buyback; Shift shows stack totals in the bank.
- `/aux db` price history maintenance: statistics, cleanup preview, optional expiration, purge. Works with both HearthDB and SavedVariables.
- ClassicAPI AddOns menu with Aux and Price History panels, including the pfui theme and HearthDB status.
- The window is dragged as an outline.

### Performance
- Optional ClassicAPI bag reads and DucielPerf / ClassicAPI item index.
- Fewer allocations while scanning; prices are still recorded past the 2,000 row display limit.
- Listings are released when the auction house closes.

## [1.1.0] - 2026-10-30

### HearthDB price history
- If `HearthDB.dll` is installed, price history is stored in `CustomData/aux-history.db` (SQLite) instead of SavedVariables. Reads are cached, writes are batched and sent to HearthDB's background thread, and flushed on closing the AH and on logout.
- Existing SavedVariables history is copied over automatically in small steps; `/aux hdb` shows the status, `/aux hdb clean` removes the old copy afterwards.
- Without HearthDB nothing changes (SavedVariables as before). If a database write fails, data falls back to SavedVariables.

### Fixes
- pfui theme: item icons in the Post tab (inventory list and item slot) could be invisible. The icon border is now drawn on its own frame instead of through pfUI's HandleIcon.
- Auctions / Bids tab no longer stays on "loading" when you have many auctions: owner/bidder page requests now time out, are retried (2s/4s back-off) and finally abort with a "click Refresh" message.
- Servers that send the whole owner list at once are handled: all auctions are read (previously only the first 50) with no duplicate page requests.

### Themes
- New `pfui` theme: `/aux theme pfui`. Uses pfUI's colors, font and class color when pfUI is installed (pfUI defaults otherwise). `/aux theme` now cycles blizzard > modern > pfui.
- pfui theme now calls pfUI's own skin functions (CreateBackdrop, CreateBackdropShadow, SkinButton, SkinScrollbar, SkinArrowButton, HandleIcon) when pfUI is loaded, so the window, buttons, search fields, tabs, scrollbars, dropdown arrows and icons use exactly the same backdrop, border, shadow and hover colors as pfUI's Blizzard skin. Without pfUI it falls back to the previous look.

## [1.0.1] - 2026-09-06

Tooltip readability update preserving the existing aux pricing model and Auction House workflow.

### Tooltips

- Replaced colored decimal-style AUX money strings with Blizzard gold, silver and copper coin icons.
- Money values now use white tooltip text and right-aligned Auctionator-style positioning.
- Renamed the visible `Value:` tooltip label to `Auction:` while keeping the existing internal `settings.value` and historical pricing logic unchanged.
- Added dynamic tooltip width handling for large prices and reset the minimum width when the tooltip closes.
- Preserved integer copper display for fractional internal disenchant expectations.

### Compatibility & validation

- No changes to SavedVariables, price history, LFT `AuxData` sharing, Auction House throttling or posting behaviour.
- No new `OnUpdate` handler or permanent polling was introduced.
- Validated in-game on WoW 1.12.1 / Turtle WoW, including different price sizes and native tooltip money display.

## [1.0.0] - 2026-09-05

First formal release of the performance-focused `aux-addon-ClassicAPI` fork for World of Warcraft 1.12.1 / Turtle WoW.

### Performance

- Reworked listener bookkeeping to avoid repeated full listener scans and unregister unused events earlier.
- Thread scheduler now stops its `OnUpdate` handler when no live work remains.
- Bounded WDB item-cache scanning to avoid large synchronous warm-cache bursts.
- Replaced permanent merchant polling with one-shot deferred inventory refreshes.
- Added a daily-minimum price cache to avoid repeated SavedVariables history parsing.
- Reduced temporary allocations in historical-value calculations while preserving the existing weighted-median behaviour.
- Throttled Search, Auctions and Bids selection validation to 10 Hz instead of every frame.
- Post-tab heavy UI work now runs only when its state actually changes.
- Autopricing reuses historical-value, charge and disenchant calculations instead of repeating them.
- Reduced tooltip string work and temporary table creation.
- Auction listing rendering stops once all visible rows are filled.
- Selection lookup returns immediately after the selected auction is found.
- LFT price-sharing handling rejects unrelated traffic earlier and reuses cached daily minimums.
- Disenchant tooltip calculations are skipped when both disenchant tooltip options are disabled.

### History & LFT sharing

- Preserved the existing daily-minimum history format and SavedVariables schema.
- `Today` remains the lowest known unit buyout for the current day.
- `Value` remains the long-term historical reference based on up to 11 daily values and an age-weighted median.
- Compatible `AuxData,<item_key>,<unit_buyout_price>` messages received through LFT can update the current daily minimum.
- Searches of 15 pages or more are not broadcast through LFT to reduce channel traffic.
- Embedded ChatThrottleLib behaviour is intentionally unchanged.

### Auction House behaviour

- Auction House server request throttling and query delays are intentionally unchanged.
- Bid, Buyout and Cancel actions retain synchronous validation before execution.
- Existing posting formulas, undercut rules and pricing thresholds are preserved.
- Existing auction grouping, sorting and expand/collapse behaviour is preserved.

### Tooltips & item handling

- Preserved normal tooltip text, colors, requirements and durability checks.
- Durability scanning is only performed where strict auctionability checks require it.
- Optional disenchant value and distribution output remains unchanged when enabled.

### Documentation

- Reworked the README in a compact ShaguTweaks-style format.
- Added documentation for `Value` vs `Today`, LFT price sharing, commands, shortcuts and performance changes.
- Corrected documented posting durations to 6 / 24 / 72 hours.
- Clarified that the repository currently has no hard ClassicAPI dependency and that ShaguTweaks remains optional.

### Validation

The performance changes were tested incrementally in-game on WoW 1.12.1 / Turtle WoW, including Auction House search, Real Time mode, Bid, Buyout, Cancel, Post, merchant updates, tooltips, history and LFT sharing paths.
