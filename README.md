# cliamp-plugin-album-art

Shows the playing track's album art in a pane beside
[cliamp](https://github.com/bjarneo/cliamp)'s visualizer. In kitty and Ghostty
the cover is drawn as an image with the kitty graphics protocol; in other
terminals it's drawn in colored half blocks.

![The album art pane beside cliamp's visualizer, in kitty](assets/screenshot.png)

It works with every source that gives cliamp a cover: art embedded in local
files, and covers from streaming providers. The pane is empty while a track has
no cover.

## Install

```sh
cliamp plugins install lararosekelley/cliamp-plugin-album-art
```

cliamp shows the plugin's hash and permissions and asks you to approve them;
`--yes` approves without asking. It runs a plugin only while its contents match
what you approved, so a copy you edit by hand needs
`cliamp plugins trust album-art` again. Tested with cliamp 2.4.1.

## Configure

All settings are optional, in `~/.config/cliamp/config.toml`:

```toml
[plugins.album-art]
mode = "auto"        # "auto", "image" (kitty graphics protocol), or "blocks"
position = "before"  # the pane's side of the visualizer: "before" or "after"
weight = 1           # the pane's share of the band, against the visualizer's
```

`auto` draws an image in kitty (`TERM=xterm-kitty`, or `KITTY_WINDOW_ID` set)
and Ghostty (`TERM=xterm-ghostty`), and blocks elsewhere. Use `image` for
another terminal that supports the kitty graphics protocol's Unicode
placeholders.

The plugin is also a visualizer mode named `album-art`, so `v` can show the
cover in the main visualizer band too.

## Permissions

It declares two of cliamp's plugin permissions:

- `image`, to draw the cover. cliamp reads the cover itself, from a `file://`
  or `data:` URL.
- `layout`, to add its pane beside the visualizer.

It makes no network requests and writes no files.

## License

MIT
