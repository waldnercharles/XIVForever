# Notice

XIV Forever is a free, unofficial fan project. Square Enix and Blizzard
Entertainment don't make, endorse or sponsor it. FINAL FANTASY is a
registered trademark of Square Enix Holdings Co., Ltd. World of Warcraft is
a registered trademark of Blizzard Entertainment, Inc.

The MIT License in `LICENSE` covers this repository's code. XIV Forever's
fonts, sounds and art are a separate addon, XIV Forever Media, kept in its
own repository. They belong to Square Enix and the fonts' foundries, and
that addon's `NOTICE.md` credits each.

The pictures in `docs` show World of Warcraft and Final Fantasy XIV art,
© Blizzard Entertainment and © SQUARE ENIX. The MIT License doesn't cover
them.

## Libraries

`XIVForever/Libs` holds LibStub, CallbackHandler-1.0 and
LibSharedMedia-3.0, each under the license in its own folder.

## Music importer

`tools/music_import.py` decrypts FFXIV's music with a key table from
vgmstream (https://github.com/vgmstream/vgmstream), Copyright (c) 2008-2025
Adam Gashlin, Fastelbja, Ronny Elfert, bnnm, Christopher Snowhill,
NicknineTheEagle, bxaimc, Thealexbarney, CyberBotX, EdnessP, et al, used
under its license:

> Permission to use, copy, modify, and distribute this software for any
> purpose with or without fee is hereby granted, provided that the above
> copyright notice and this permission notice appear in all copies.
>
> THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
> WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
> MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
> ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
> WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
> ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
> OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.

The importer downloads attached to GitHub releases (built by
`tools/music_bundle.py`) also hold FFmpeg (https://ffmpeg.org), an LGPL
build from https://github.com/BtbN/FFmpeg-Builds with its license and source
link in `files/licenses/FFmpeg.txt`, and the Windows download holds the
Python embeddable package (https://www.python.org) under the PSF License in
`files/python/LICENSE.txt`.
