# Countdown

A small floating countdown for the Mac. It shows a title, the time left and the time it ends. The numbers turn orange at 15 minutes left and red at 5. When time is up it plays a sound three times.

It starts in the bottom right corner of the screen. Drag it anywhere and it stays there.

## Install

```sh
./build.sh
```

This builds the app into `~/Applications/Countdown.app`. It needs Apple's command line developer tools (`xcode-select --install`).

## Use

Right-click the card:

- **Set Countdown…** changes the title and the time.
- **Keep on Top** turns floating above other windows on or off.
- **Quit Countdown**

## From the terminal

These work only when Countdown is not running. Quit it first.

```sh
open ~/Applications/Countdown.app                    # start
osascript -e 'quit app "Countdown"'                  # quit
open ~/Applications/Countdown.app --args --in 600    # count down 10 minutes (not saved)

# Saved title and time (counts down to that time every day)
defaults write local.countdown label "Mincha"
defaults write local.countdown hour -int 13
defaults write local.countdown minute -int 30
```
