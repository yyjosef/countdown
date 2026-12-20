# Countdown

A small floating countdown for the Mac. It shows a title, the time left and the time it ends. The numbers turn orange at 15 minutes left and red at 5. When time is up it plays a sound three times.

It starts in the bottom right corner of the screen. Drag it anywhere and it stays there.

## Install

Paste this into Terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/yyjosef/countdown/main/install.sh | sh
```

This downloads the latest release, puts the app in `~/Applications/Countdown.app` and the `countdown` command in `~/.local/bin` (which needs to be on your `PATH`). It runs on macOS 13 or later, on Apple Silicon and Intel Macs. Run the same line again to update.

The app isn't signed with an Apple developer account. Installed this way it opens without a warning, because macOS only checks apps downloaded by a browser, Mail or AirDrop.

To remove it, quit Countdown and delete `~/Applications/Countdown.app` and `~/.local/bin/countdown`.

## Build from source

```sh
./build.sh
```

This builds the app into `~/Applications/Countdown.app` and links the `countdown` command into `~/.local/bin`. It needs Apple's command line developer tools (`xcode-select --install`).

To publish a new release, raise `CFBundleShortVersionString` in `Info.plist` and run `./release.sh` (needs `gh`).

## Use

Right-click the card:

- **Set Countdown…** changes the title and the time.
- **Keep on Top** turns floating above other windows on or off.
- **Quit Countdown**

## From the terminal

```sh
countdown 6pm                 # count down to 6:00 PM
countdown 5:45 p.m. Mincha    # count down to 5:45 PM, titled "Mincha"
countdown 17:45               # 24-hour time also works
countdown 5:45                # no am/pm: whichever 5:45 comes next
countdown 10m                 # count down 10 minutes (also 90s, 1h, 1h30m)
countdown                     # start Countdown with the saved time
countdown stop                # quit Countdown
```

A time and its title are saved, so Countdown keeps them the next time it starts. With no title, the title is "Countdown". A length like `10m` is not saved, and it shows the saved title.

The command restarts Countdown if it's already running. The saved settings are in `defaults read local.countdown`.

## License

MIT. See [LICENSE](LICENSE).
