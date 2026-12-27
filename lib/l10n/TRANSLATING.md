# Translating FriendsLocalizer

FriendsLocalizer is a phone app to find your friends in a crowd (festival,
concert, hike): a compass arrow points to a friend and shows the distance.
Positions are end-to-end encrypted.

## Files

- `app_fr.arb` — SOURCE. Every key has a `@key` entry with a `description`
  (context, length limits) and its placeholders. Read it first.
- `app_en.arb` — English, the fallback language. Use it as a second reference.
- `app_<code>.arb` — one file per language.

## Rules for a translation file

1. Valid JSON, UTF-8. First entry: `"@@locale": "<code>"`.
2. EXACTLY the same keys as `app_en.arb`, in the same order. No `@key`
   metadata entries (they live only in the French source).
3. Keep every placeholder unchanged: `{name}`, `{group}`, `{time}`, `{n}`,
   `{count}`. You may move it inside the sentence.
4. Plurals (`memberCount`, `friendsShown`) use ICU syntax:
   `{count, plural, one{...} other{...}}`. Use the plural categories your
   language really needs (e.g. Polish one/few/many/other, Arabic
   zero/one/two/few/many/other, Japanese/Chinese/Turkish just other). Always
   include `other`. Inside a branch, write the number as `{count}`.
5. Tone: friendly and informal, the app talks to ONE friend (French "tu",
   German "du", Spanish "tú"…). In languages where informal would be rude in an
   app, use the usual polite app register.
6. SHORT. These are button labels and one-line messages on a phone. Never
   longer than about 1.3x the English text. Limits given in descriptions
   (tutorial titles 28 characters, tutorial bodies 170) are hard limits.
7. Do not translate: FriendsLocalizer, QR, GPS, Bluetooth, Android.
8. "relay" (French "relais") is the server that forwards encrypted messages:
   use the usual technical word for a relay/relay server.
9. `stayFindable` is the NAME of a feature (stay locatable by friends even
   with the screen off). Pick a short natural name, and use exactly that same
   name, in your language's quotation marks, inside `tuto3Body`.
    `meetingPoint` is the NAME of another feature: a marker dropped for the
    group ("let's meet here") that the compass can point to. One or two words,
    reused as is in `tuto5Title` / `tuto5Body`.
10. `compassN/E/S/W`: the single letter or character your language prints on a
    compass (German N O S W, Japanese 北 東 南 西, Arabic ش ق ج غ…).
11. `distanceMeters` / `distanceKm`: keep `{n}` and use the unit symbol people
    read in your language (usually `m` and `km`).
12. Use the typographic conventions of the language (quotation marks,
    ellipsis `…`, spacing before punctuation).

## Check before finishing

    python3 - <<'EOF'
    import json, re, sys
    code = "xx"  # your language code
    en = json.load(open("app_en.arb")); t = json.load(open(f"app_{code}.arb"))
    assert list(t) == list(en), set(en) ^ set(t)
    for k in en:
        if k.startswith("@@"): continue
        ph = lambda s: sorted(set(re.findall(r"\{(\w+)[,}]", s)) - {"count"} | ({"count"} if "{count" in s else set()))
        assert ph(en[k]) == ph(t[k]), (k, en[k], t[k])
    print("ok")
    EOF

Only write your own `app_<code>.arb`. Do not run flutter or git, do not touch
any other file.
