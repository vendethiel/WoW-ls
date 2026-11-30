# Sugary WoW-ls

Experimental project to toy with a few Perl projects, such as:
- `Zydeco`
- `assign::0`
- `Syntax::Keyword::Gather` (through `use syntax gather`)
- `results`
- `Syntax::Keyword::Junction`
- `Syntax::Keyword::Assert`
- `Sub::HandlesVia`
- `MooseX::App`
- `Exporter::Almighty`

## Setup

Needs Nix with flakes. `direnv allow` (or `nix develop`) gives a shell with Perl and `cpanm`;
its hook installs the `cpanfile` dependencies into `local/` whenever `cpanfile` changes.

## Usage

Run from the repo root. Characters live in `chars.yml` in the current directory, which must exist:

    touch chars.yml
    perl main.pl add Vendethiel mage 80
    perl main.pl perk add Vendethiel mountwotlk
    perl main.pl ls
    perl main.pl check

Commands: `ls`, `check`, `add`, `rename`, `level`, `reclass`, `perk add`, `perk rm`.

Tests: `prove t/`

## Notes

To investigate:
- `Types::Algebraic`
/
- `Syntax::Operator::Divides`
Operator %% like Raku.
- `Future::AsyncAwait`
`async`/`await`, need to make sure it's compatible at all with `Zydeco`.
- `Syntax::Keyword::Dynamically`
`local` but also for lexicals and for sub rvalue returns
- `Syntax::Operator::Eqr` & `Syntax::Operator::Equ`
like `eq` but can also proc a regex, useful for `match` etc.
- `Syntax::Operator::Identical`
Cutesy `≡` operator, probably a bad idea.
- `Syntax::Infix::Smartmatch`
Raku-style `~~`, hopefully done right.
- `Operator::Util`
Raku-style meta-operators:
`reduce reducewith zip zipwith cross crosswith hyper hyperwith applyop reverseop`
No syntax, sadly.
- `Object::Util`
Provides functions such as:
`->$_try`, `->$_call_if_object`, `->$dump`, `->$_tap` (like `Object::Tap`).
Also these, though they shouldn't be necessary with Zydeco:
`->$_clone`, `->$_extend`, `->$_with_traits`.
- `List::Maker`
Raku-style `...` range + Raku-style `<>`.
Might conflict with other modules?
- `Perl6::Rules`
Raku-style grammars.
- `PerlX::Maybe`
`maybe key => $value` drops the pair when the value is undef; considered for `char_from_data`.

Discarded:
- `Perl6::Controls`
(no `gather`+`take`, broke postfix `for`/`while` etc)
- `Syntax::Keyword::Match`
(replaced by `Switch::Right`)
- `Switch::Right`
(only dispatched `main.pl`'s command outcome; replaced by `results`' `match`)
- `Quantum::Superpositions`
(replaced by `Syntax::Keyword::Junction`; to be revisited if something heavier than it is needed)
- `List::Keywords`
(its `first my $x { ... }` form is a syntax error inside Zydeco methods, whose parser doesn't know it; the plain block form is just `List::Util`)
- `Syntax::Operator::In` / `Syntax::Operator::Elem`
(`$x in:eq @list` / `$x elem @list` work in plain Perl, but are a syntax error inside Zydeco methods for the same reason)

Some modules from `Defaults::Modern` also might be interesting to take a look at.
