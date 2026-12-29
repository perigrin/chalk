# T2 strings are UTF-8

Status: proposed (owner direction, 2026-12-22: "set the open pragma properly
... decide on the format for llvm strings in T2 and set up coercions to and
from that ... utf8 by default"). Not built.

## Why

T2's `%Str` is `{ i8*, i64 }`: bytes, one per character. Characters past 0xFF
cannot be held, so T2 refuses or stops wherever one could appear:

- a string constant past 0xFF (Printer `byte_length`);
- `chr` past 0xFF (a run-time stop);
- `utf8::decode`, `Encode`, a `:utf8` layer: not lowered;
- case changes, `chop`, `pack`, `unpack` where any constant goes past ASCII
  (`past_ascii`).

Self-hosting hit this at `Chalk::Sereal::Decoder`'s STR_UTF8
(`utf8::decode($s)`, t/bootstrap/ir/wire-reads-frees-what-it-checks.t).

## The format

Every `%Str` holds characters, encoded as UTF-8. The layout stays
`{ i8*, i64 }`; the `i64` is the byte length.

Perl's UTF-8 flag changes behaviour only where `unicode_strings` is off
(case changes, `\w` and the like on 0x80-0xFF). Chalk's code is
`use 5.42.0`, which turns it on. A program without `unicode_strings` keeps
today's refusals past ASCII.

### Byte strings (owner, 2026-12-22)

`pack`, `unpack` and `vec` force a coercion to a byte string: a buffer of
unencoded bytes, one byte per character, 0-0xFF. So T2 has two kinds:

| Kind | Holds | Made by |
|---|---|---|
| character string (the default) | UTF-8 | constants, `:utf8` and `:encoding(UTF-8)` reads, `chr`, `utf8::decode`, string ops |
| byte string | raw bytes | `pack`, `vec` (as an lvalue), `:raw` reads and reads with no layer, `utf8::encode` |

The coercions:

- **byte to character:** each byte becomes one character (0x80-0xFF
  encoded). This happens where a byte string meets a character string: `.`,
  `join`, `eq`, interpolation.
- **character to byte:** each character 0-0xFF becomes its byte. This
  happens where `unpack`, `vec` or a byte-handle `print` takes a character
  string. Past 0xFF it does what perl does: `vec` dies, `unpack` and `print`
  use the UTF-8 bytes (`print` with its "Wide character" warning).

A byte string's counting ops (`length`, `substr`, `index`, `ord`) are by
byte, which is by character for it. Only character strings walk UTF-8. The
Sereal decoder reads `:raw`, so its document is a byte string, and its
`ord`/`substr` on it stay byte ops. Only the STR_UTF8 item is decoded into a
character string.

`utf8::decode` is a kind change from byte to character: one scan to check the
bytes as UTF-8, then the tag set. The bytes are not rewritten, as in perl
(`sv_utf8_decode` sets SvUTF8 on the same buffer). It returns false and
changes nothing where the bytes are malformed.

On a string already tagged utf8, T2 does nothing and returns true: a null
op (owner, 2026-12-22: "This is where Chalk differs from Perl. We will trust
our flag to be correct."). This is a deliberate departure from perl, which
downgrades the string and decodes again. Past ASCII perl usually returns
false there, and sometimes double-decodes. All-ASCII strings agree with
perl.

`utf8::encode` sets the tag to bytes, its bytes unchanged.

Decided (owner, 2026-12-22): the kind is an encoding tag carried on the
string at run time.

Decided (owner, 2026-12-22: "We will leverage type checks to verify that
... the flag is only set by a coercion"):

- T2 has two string types, `Str` (bytes) and `UStr` (utf8): one LLVM
  layout, told apart by the tag.
- The tag is set only by a coercion node: `Str` to `UStr` (`utf8::decode`,
  a `:utf8` read, an upgrade where the kinds meet) and `UStr` to `Str`
  (`utf8::encode`; `pack`, `unpack` and `vec`; a byte-handle `print`).
- Every string op declares the type it takes. The checker inserts the
  coercion or refuses by name. An op not yet taught `UStr` takes `Str`
  only, so a utf8 string cannot reach it unnoticed. This is checked at
  compile time, with no run-time guard.
- A string read from a dynamic `%Slot` is of unknown kind. Only a coercion
  (which reads the run-time tag) makes it `Str` or `UStr`.

### Under `use bytes` (owner, 2026-12-28)

`use bytes` ignores the encoding flag: an op takes the string's buffer as it
is. In T1 the operand is converted, `Coerce` to `Bytes`, and the op itself is
the usual one. This is not the character-to-byte coercion above: `"\xe9"`
with the flag on is two bytes here, and nothing is ever too wide.

- T2 lowers the conversion with `t2_as_bytes`: the same buffer, tagged bytes.
- `length` is converted today. B::SoN refuses every other string op under
  `use bytes` by name.
- Two constants with equal characters, one flagged and one not, are two
  nodes: only `use bytes` can tell them apart.
- Where T2 has dropped a flag perl keeps (a constant hash key's), the
  conversion stops by name.

### How the check is made

LLVM's type checker makes it: `%UStr` is its own named type, with
`%Str`'s layout. A `%UStr` passed where a function takes `%Str` does not
verify, so the only crossings are the coercion functions:

- `t2_upgrade(%Str) -> %UStr`: each byte becomes one character.
- `t2_downgrade` (`%UStr`, or a utf8-tagged string out of a slot,
  `-> %Str`): each character 0-0xFF becomes its byte. A character past 0xFF
  is a stop, by name.

Every op not yet taught `%UStr` keeps taking `%Str`. A slot's string
reaches it through `t2_slot_str`, which downgrades. Under
`unicode_strings` that is perl's answer for every character up to 0xFF
(`length`, `ord`, `eq`, regex, `print` to a byte handle, hash keys). Past
0xFF it is a stop, never a wrong answer. Ops are then taught `%UStr` one at
a time.

There is one exception: file names, and the arguments of `system`, `qx`
and `exec`. There perl uses a flagged string's internal UTF-8 bytes, so
those ops stop on a utf8-tagged string rather than downgrade it.

The flag is set in exactly two places: `t2_str_utf8` and the coercion
functions. A test checks that nothing else sets it.

Was open: is the kind carried at run time (a bit in `%Str`) or known from the
type at compile time (`%Bytes` beside `%Str`, with a run-time bit where a
merge mixes them)?

## Ops that change

| Op | Now (bytes) | UTF-8 |
|---|---|---|
| `length`, `substr`, `index`, `rindex`, `reverse`, `sprintf` widths | by byte | by character: walk the lead bytes. An all-ASCII string (one check, cacheable) keeps the byte fast path. |
| `ord` | first byte | first character, decoded |
| `chr` | a byte, a stop past 0xFF | the character, encoded |
| `lc`, `uc`, `lcfirst`, `ucfirst`, `fc` | ASCII only | Unicode rules; past Latin-1, a table or a refusal by name |
| `eq`, `lt`, `cmp`, `sort` | bytes | bytes: UTF-8 byte order is code-point order |
| `.`, `x`, `join`, `split` on a literal | bytes | unchanged |
| regex | byte classes | `.` and classes match a character; positions (`pos`, `@-`) count characters |
| `pack`, `unpack`, `vec` | bytes | on byte strings: a character string is coerced first (see "Byte strings") |
| `utf8::decode` | not lowered | its characters, all 0-0xFF, read as UTF-8 bytes; false where they are not UTF-8 |
| `utf8::encode` | not lowered | the mirror |

## Coercions at the I/O edges

A handle's layer comes from `binmode`, from `open`'s mode (`<:raw`,
`<:encoding(UTF-8)`) and from the `open` pragma (`use open qw(:std ...)`).
Without one, perl's default is bytes.

| Where | Layer | Coercion |
|---|---|---|
| read, `readline`, `getc`, `read` | none or `:raw` | each byte one character: 0x80-0xFF encoded to two bytes |
| | `:utf8` or `:encoding(UTF-8)` | checked as UTF-8, kept as is |
| `print`, `say`, `printf`, `syswrite` | none or `:raw` | each character 0-0xFF its byte. Past 0xFF: perl's "Wide character" warning, then its UTF-8 bytes. |
| | `:utf8` or `:encoding(UTF-8)` | as is |
| `@ARGV`, `%ENV`, `qx`, `readdir` | (bytes) | as a read with no layer |
| `-e` and other file names, `open`'s path | (bytes) | each character 0-0xFF its byte; past 0xFF refused |

A layer T2 cannot place at compile time (a run-time `binmode` mode string, a
handle whose open it cannot see) is refused by name.

## The Sereal wire

The wire is binary, so it is read `:raw`: an `:encoding` layer would decode
its length prefixes and tags too. A STR_UTF8 item is UTF-8 text inside those
raw bytes, so the decoder still decodes that one item. Under this format
`utf8::decode` checks the bytes and calls them characters.

Chalk's own text I/O (sources, TAP, diagnostics) gets
`use open qw(:std :encoding(UTF-8))` where it reads or writes text.

## The switch is all at once

Today a character 0x80-0xFF is one byte. Under UTF-8 it is two. The moment
constants and reads are encoded as UTF-8, every op that still counts bytes
gives a silent wrong answer: `length("\xe9")` would be 2. So the encoding
cannot land on its own. It lands in one change together with every
byte-sensitive op:

- `length`, `substr`, `index`, `rindex`, `reverse`, `ord`, `chr`, `chop`;
- `sprintf` (widths, `%c`), `tr///`, regex (`.`, classes, `pos`, `@-`), and
  `split` on a pattern;
- `pack`, `unpack`, `vec`, `quotemeta`;
- `lc`, `uc` and the rest (or keep them refused past ASCII);
- every I/O edge.

An op not yet made character-aware is refused wherever a string may go past
ASCII (`past_ascii` widened to reads, `@ARGV`, `%ENV` and `qx`), never left
counting bytes.

## Order of work

Each step is TDD and compared against perl 5.44:

1. The format and the I/O edges: reads, `print`, and the `open` pragma and
   `binmode` for `:raw`, `:utf8` and `:encoding(UTF-8)`. Constants past 0xFF
   become legal.
2. Counting ops: `length`, `substr`, `index`, `ord`, `chr`, `reverse`.
3. `utf8::decode` and `utf8::encode`, which unblocks the 10th self-host file.
4. Regex by character.
5. Case changes by Unicode's rules; drop the `past_ascii` refusals they cover.

## Open questions

- A cached all-ASCII bit on `%Str` (a layout change) or a scan each time?
  Measure on the census first.
- Malformed UTF-8 from a `:utf8` read: perl keeps it, with a warning on use.
  T2 refuses it at the read until a test needs it.
