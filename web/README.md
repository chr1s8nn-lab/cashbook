# Cashbook web version, for iPhone home screen

This folder is Cashbook as an installable web app. It is the same interface
as the Android app, with a manifest and a service worker, so it opens full
screen and works offline after the first load. Data is saved in the browser
storage on that phone only. Nothing is sent to a server.

## Add it on iPhone

1. Open the Cashbook web address in Safari. It must be served over HTTPS,
   for example from GitHub Pages. Opening the file from Files will not work
   as an installed app.
2. Tap Share, then Add to Home Screen, then Add.
3. Open Cashbook from the home screen icon. It runs full screen and offline.

On Android Chrome, use Install app from the browser menu instead, or simply
install the APK from the releases page.

## Hosting

Any static HTTPS host works. With GitHub Pages, publish this repository and
the web version is at the `web/` path of the Pages address. Keep `index.html`,
`manifest.webmanifest`, `sw.js` and `icons/` together.

## Updating

`index.html` here is a copy of `../assets/index.html` with the manifest links
and service worker registration added. When the interface changes, refresh
this copy and bump the cache version in `sw.js`, so phones pick up the update.
