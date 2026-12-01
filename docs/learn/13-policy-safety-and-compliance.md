# Policy, safety and compliance

What Roblox expects from a creator, what can get a game removed, and what applies to a physics-demolition game. Written 2026-12-01. This is a reading aid, not legal advice. Roblox's help-centre pages (Community Standards article, Terms of Use) blocked automated reading, so the Community Standards are summarised from the about.roblox.com copy and Creator Hub pages only. The Terms of Use were **not read**.

## What is mandatory for every public game

| Duty | Rule | Source |
|---|---|---|
| Content ratings | "All public games are required to have an accurately completed Content Ratings Questionnaire." Update it when new content changes your answers | Safety page |
| Accuracy | Repeated wrong answers can lead to moderation of the game and account | Safety, Content maturity |
| Text filtering | Filter all user-generated text other players can see with `TextService:FilterStringAsync()` | Safety, Text filtering |
| Enforcement | If reports or automatic detection show missing filtering, "the system removes the game until you add filtering" | Text filtering |
| Honest metadata | No misleading titles or thumbnails, no reward bait | Discovery FAQ |
| Data deletion | Act on Roblox's daily right-to-be-forgotten messages | RTBF page |

Without a rating at all, Roblox restricts playability "for all players" (Content maturity page). Inaccurate ratings, or Restricted content without a Restricted label, are subject to moderation. Updates that change answers need resubmission. Appeals go through the game's Issues and appeals page.

## Text and chat filtering

- Roblox filters its own in-experience text chat automatically. **You** must filter anything else that other players see: TextBox entry, custom keypads, randomly generated words, and stored text such as pet or crew names read back from a data store.
- Flow: filter on the server with `FilterStringAsync(text, userId)`, then show with `GetNonChatStringForBroadcastAsync()` for everyone. `FilterStringAsync` yields; the older `FilterAndTranslateStringAsync` is deprecated.
- Chat belongs in `TextChatService`. Unfiltered player chat text may be moderated.
- **Topple Crew today:** crews, names or free text are not in the design docs read for this page. Whether any player text is shown is **unverified**; check before adding crew names or a message wall. The existing friend-invite prompt uses Roblox's own UI.
- Age checks: Roblox now requires an age check before any chat works; verified users sit in six age groups (under 9, 9 to 12, 13 to 15, 16 to 17, 18 to 20, 21+) and chat mostly with adjacent groups; under 9s need parental consent. Source is a search summary of Roblox announcements, Jan to Feb 2026, **unverified in detail**.

## Child safety

- Community Standards ban any exploitation of minors, sexual or romantic content, personal-information sharing and off-platform steering. Swearing in any form, including filter evasion, is banned.
- For games open to under-18s: avoid settings that "primarily take place in private spaces" (bedrooms, bathrooms, closets); limit beds; restrict clubs and bars to over 18 (Safety page). Not relevant to a demolition site.
- Tools: `BanAsync`, `Kick`, `IsVerified`. The **Safety dashboard** (Creator Dashboard, Safety, Overview) shows abuse reports per 1,000 play hours and warns when you rise above the 90th-percentile benchmark. Add it to the weekly check.
- Moderators who can read in-game chat for a group must be 18 or older (Groups page).
- Social links are visible only to users verified 16 or older. You may say "links on our game's page" but not paste URLs, invite codes or emails in game text (Social links page).

## Data privacy and under-13s

- Roblox's guidance: keep only the user ID and username; do not store other personal data such as birth dates or photos. Delete personal data once there is no valid reason to hold it. Use the automatic data-store deletion templates, or a webhook for custom data. Only act on requests that come from Roblox.
- Topple Crew stores streaks, best stars and rounds played under the user ID through ProfileStore ([../daily-contract.md](../daily-contract.md)). That fits the guidance, but **confirm the RTBF deletion template covers the ProfileStore keys** (unverified; see [04](04-data-saving-and-live-ops.md)).
- Roblox applies stronger privacy defaults to under-13 accounts and disables personalised ads for them (Roblox privacy policy summary, Oct 2025, search result only). The RTBF page and Safety page say nothing specific about creator duties for under-13 data. Creator-side COPPA-style duties are **unverified**. Topple Crew is 16+, which keeps exposure low.
- Notifications reach only opted-in users aged 13 or over; ads personalisation limits apply (Notifications, Ads Manager pages).
- Use `PolicyService:GetPolicyInfoForPlayerAsync()` (server, in `pcall`) to adapt by age, region and platform: ads allowed, paid random items, and the China-policy flag.

## What can get a game taken down

| Cause | Evidence |
|---|---|
| No text filtering | Removed until fixed (Text filtering) |
| Wrong or missing content rating | Moderation; restricted for all if absent |
| Restricted content without Restricted label | Moderation |
| Reward-bait or misleading metadata | Reduced exposure (Discovery FAQ), and a Community Standards matter |
| Cheating and unfair advantage, phishing, spam, off-platform payment steering | Community Standards |
| Simulated or real gambling | Banned |
| Inflating ad impressions or teleports | Robux deducted or reclaimed, game or account suspended (Immersive ads) |
| Bots or alts to farm Creator Rewards | Forfeit, removal, termination |
| Real-world sensitive events (mass violence, disasters) recreated, mocked or used for profit | Community Standards |
| Regulator request in a country | Game hidden and unplayable there only; no appeal route on the page |

Penalties generally escalate to "further action against the game or account" for repeated issues.

## Age-based rules in short

- Label decides audience (table in [10](10-discovery-and-recommendation.md)). Violence answers cover the target, setting (fantasy or realistic), art style, reactions, frequency and camera.
- Sensitive-issue games are 16+ and not discoverable unless players are age-verified. Cross-experience content and unplayable gambling need 13+. Free-form creation and media sharing need 16+.
- Kids and Select need extra steps (page 10).
- Experience guidelines are used to recommend games on Home and Charts by user age group and regional policy (search result).

## Destruction, explosions and Topple Crew

- **Allowed in principle:** weapons, combat and destruction are fine; what is banned is "realistic or real-world depictions of extreme gore, graphic violence, or death" and real-world bomb-making instructions (Community Standards).
- Per [../games/topple-crew.md](../games/topple-crew.md), Topple Crew uses soft pastel blocks, "charges" and an orange glow, and I found no people inside the buildings in the design. That is fantasy, flat-art demolition with no victims. My reading is that it fits Minimal or Mild, but **the label comes from the questionnaire, not from me**. Answer honestly, using the most extreme thing a player can see.
- Keep it that way on purpose. Rules for future content: no people or avatars in buildings, no blood or injury effects, no real landmarks, **no recreation of real tragedies** (a toppled "twin tower" or a named real collapse would breach the real-world events rule), no real-brand buildings, and no explosive instructions in text.
- Real-world look-alikes: the "protected building" is a cafe; keep it generic.
- Any new violence-adjacent feature (ragdolls, characters hit by debris) means re-reading the violence questions and resubmitting if the answers change.

## Checklist before any listing or feature change

1. Does it add player-typed text? Add `FilterStringAsync`.
2. Does it add purchases? Read [11](11-monetization-and-economy.md); no random paid items.
3. Does it add violence, characters, or realism? Redo the questionnaire.
4. Does it store new personal data? Prefer user ID only; check deletion.
5. Check the Creator Dashboard banner and Safety dashboard weekly.

## Sources

- https://create.roblox.com/docs/safety
- https://create.roblox.com/docs/production/promotion/content-maturity
- https://about.roblox.com/community-standards
- https://create.roblox.com/docs/production/publishing/RTBF-and-creators
- https://create.roblox.com/docs/production/promotion/regional-content-availability
- https://create.roblox.com/docs/production/monetization/paid-random-items
- https://create.roblox.com/docs/production/monetization/immersive-ads
- https://create.roblox.com/docs/production/promotion/experience-notifications
- https://create.roblox.com/docs/production/promotion/social-media-links
- https://create.roblox.com/docs/projects/groups
- https://create.roblox.com/docs/discovery-faq
- Search summaries only (not opened): text filtering page, PolicyService reference, Roblox age-check announcements, Roblox privacy policy
- Not readable: Roblox help-centre Community Standards and Terms of Use (blocked)

Checked: 2026-12-01
