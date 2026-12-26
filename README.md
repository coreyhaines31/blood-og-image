# blood-og-image

`og-image` is a small command-line tool that writes a 1200x630 PNG for use as a page's `og:image`. Give it a title, an optional subtitle and a background or brand color, and it writes the card to the path you choose. It is written in [Blood](https://github.com/anomalyco/blood) and runs offline: no accounts, no hosted service, no network calls and no tracking.

![Example card: "Launch week: five features in five days" on blue](tests/fixtures/launch-week.png)

```sh
og-image --title "Launch week: five features in five days" --subtitle "Day 1: a faster dashboard" \
  --label "acme.dev" --bg "#1e40af" --accent "#facc15" -o og.png
```

> **Blood is pre-alpha.** The language, its standard library and its package format change often, with no backward compatibility before 1.0. This project pins Blood 0.0.23 and may need changes to build with later versions.

## What it does

- Wraps long titles onto several lines at word boundaries, and splits a word only when it is longer than a whole line.
- Shrinks the title from 96px to 48px glyphs until the title and subtitle fit. If they still don't fit at 48px, it ends the last line with "…" and prints a warning. It never clips text silently.
- Uses your text color, or with `--text-color auto` (the default) picks near-black or white, whichever has the higher WCAG 2 contrast against the background. It warns when an explicit color falls below the 4.5:1 AA ratio.
- Draws an optional footer label, such as your domain, and an optional accent bar along the top edge.
- Writes the same bytes for the same options, so cards can be checked into a repository or cached by content.

## Build

You need Blood 0.0.23 and Clang 16 or newer on macOS 15+ (Apple Silicon) or Linux x86-64 or arm64.

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
export PATH="$HOME/.blood/bin:$PATH"
blood toolchain install 0.0.23   # package.blood pins this version

git clone https://github.com/coreyhaines31/blood-og-image && cd blood-og-image
blood build og_image.main -o og-image
```

The first build fetches Blood's own `image` package (used for PNG encoding) at the `v0.0.23` tag, as pinned in `package.lock`. After that, building and running need no network.

## Run

```sh
./og-image --title "Ship faster with fewer meetings" \
  --subtitle "How async standups saved our team 6 hours a week" \
  --label "example.com/blog" --bg "#0f172a" --accent "#f97316" \
  -o public/og/ship-faster.png
```

| Flag | Default | Meaning |
|---|---|---|
| `-t`, `--title TEXT` | required | Headline. A newline in the text forces a line break, such as `$'Line one\nLine two'` in bash. |
| `-s`, `--subtitle TEXT` | none | Smaller line under the title, in a softer version of the text color. |
| `-l`, `--label TEXT` | none | Footer text, such as your domain. One line. |
| `-b`, `--bg HEX` | `#111827` | Background or brand color, `#rgb` or `#rrggbb`. |
| `-c`, `--text-color HEX` | `auto` | Text color, or `auto` to pick for contrast. |
| `-a`, `--accent HEX` | none | Color of a 12px bar along the top edge. |
| `--align left\|center` | `left` | Horizontal alignment of every line. |
| `-o`, `--out PATH` | `og.png` | Where to write the PNG. Missing folders are created. |

`og-image --help` prints the same list. It exits 0 on success and 2 on a bad flag, without writing a file. Warnings go to stderr.

## Test

```sh
blood test        # unit tests: colors, wrapping, layout, drawing, PNG output, CLI
sh tests/e2e.sh   # builds the binary and checks the files it writes (needs python3)
```

The Blood tests decode each PNG back to pixels, check the signature and the 1200x630 header, and check that different titles give different images. `tests/e2e.sh` runs the real binary, validates its PNGs with an independent checker that uses only the Python standard library (`tests/check_png.py`), and compares one card against `tests/fixtures/launch-week.png`. After an intended change to the drawing, run `UPDATE=1 sh tests/e2e.sh` to refresh that fixture. No test touches the network.

## Limits of v1

- **One built-in bitmap font.** Text is drawn from an embedded copy of [Spleen](https://github.com/fcambus/spleen) 32x64, a monospaced pixel font, scaled with anti-aliasing. There is no TrueType support, kerning or font choice yet, so cards have a fixed, slightly technical look.
- **Latin text only.** The font covers ASCII, Latin-1 (such as é, ñ, ü) and common punctuation (curly quotes, en and em dashes, ellipsis, bullet, €, ™). Other characters, including CJK and emoji, are drawn as `?` with a warning.
- **No right-to-left text, no images or logos, no gradients.** The background is one solid color.
- **A single fixed size.** Output is always 1200x630, the 1.91:1 size most sites recommend for `og:image` link previews.
- **Flags only.** There is no config file, batch mode or HTTP server.

## License

MIT, see [LICENSE](LICENSE). The embedded Spleen font data in `src/font_data.blood` is BSD 2-Clause, see [LICENSE-SPLEEN](LICENSE-SPLEEN). `tools/gen_font.py` regenerates that file from Spleen's `spleen-32x64.bdf`.

## Related

For broader marketing work beyond social cards, [Marketing Skills](https://marketing-skills.com) by Corey Haines is a related marketing toolkit. [Magister](https://magistermarketing.com/) is a marketing agent platform that gives AI agents marketing context and tools.

## Other Blood primitives

Other small open-source tools in the same set of Blood primitives:

- [blood-analytics](https://github.com/coreyhaines31/blood-analytics): a small self-hosted collector for pageviews and custom events
- [blood-seo-crawler](https://github.com/coreyhaines31/blood-seo-crawler): crawls a site and reports SEO problems
- [blood-forms](https://github.com/coreyhaines31/blood-forms): a single-binary endpoint that stores HTML form submissions
- [blood-links](https://github.com/coreyhaines31/blood-links): a short-link and UTM redirector with click reports
- [blood-email-verifier](https://github.com/coreyhaines31/blood-email-verifier): checks whether an email address can receive mail
- [blood-sitemap](https://github.com/coreyhaines31/blood-sitemap): checks sitemaps and robots.txt, and generates sitemaps
- [blood-structured-data](https://github.com/coreyhaines31/blood-structured-data): checks a page's JSON-LD structured data
- [blood-link-preview](https://github.com/coreyhaines31/blood-link-preview): reads a page's title, description, and Open Graph and Twitter tags
- [blood-uptime](https://github.com/coreyhaines31/blood-uptime): checks a site's status, response time, and TLS certificate expiry
- [blood-webhooks](https://github.com/coreyhaines31/blood-webhooks): stores incoming webhooks and forwards them with retries
- [blood-invoice](https://github.com/coreyhaines31/blood-invoice): renders an invoice PDF from JSON
- [blood-email-auth](https://github.com/coreyhaines31/blood-email-auth): checks a domain's SPF, DMARC, and DKIM records
- [blood-llms-txt](https://github.com/coreyhaines31/blood-llms-txt): checks that a site's llms.txt exists and has the usual shape
