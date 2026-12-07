<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>Bazaar</title>
  <desc>Valhalla: Bazaar, the app store, as a shopping bag with a download arrow, in the theme's colors, with a hard shadow.</desc>
  <defs>
    <linearGradient id="bag" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
    <path id="body" d="M130 186H382Q400 186 402 204L418 390Q420 418 392 418H120Q92 418 94 390L110 204Q112 186 130 186Z"/>
    <path id="arrow" d="M238 252H274Q282 252 282 260V316H310Q322 316 314 326L264 378Q256 386 248 378L198 326Q190 316 202 316H230V260Q230 252 238 252Z"/>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -262)">
  <!-- The handle, behind the bag -->
  <path d="M188 200V164Q188 106 256 106Q324 106 324 164V200" fill="none" stroke="{{ icon_shadow }}" stroke-width="26" stroke-linecap="round" transform="translate(0 8)"/>
  <path d="M188 200V164Q188 106 256 106Q324 106 324 164V200" fill="none" stroke="{{ icon_mark }}" stroke-width="26" stroke-linecap="round"/>
  <!-- The bag -->
  <use href="#body" fill="{{ icon_shadow }}" transform="translate(0 8)"/>
  <use href="#body" fill="url(#bag)"/>
  <!-- The folded rim, and where the handle goes in -->
  <path d="M130 186H382Q400 186 402 204L403 222H109L110 204Q112 186 130 186Z" fill="{{ icon_shadow }}" opacity=".28"/>
  <circle cx="188" cy="206" r="9" fill="{{ icon_mark }}"/>
  <circle cx="324" cy="206" r="9" fill="{{ icon_mark }}"/>
  <!-- Download arrow on a sheet of paper -->
  <use href="#arrow" fill="{{ icon_shadow }}" transform="translate(0 6)"/>
  <use href="#arrow" fill="{{ icon_paper }}"/>
  </g>
</svg>
