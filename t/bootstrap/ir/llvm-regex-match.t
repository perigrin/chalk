# ABOUTME: G6 regex sub-compiler — RegexMatch lowers a literal pattern to a
# ABOUTME: runtime-free LLVM matcher (no libperl/perl-regex-engine), lli==perl.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM;

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;

# Wrap a value node into a PROGRAM: Start -> Print(Coerce(value->Str)) -> Return(undef).
# A compiled program has no type-tag channel; its observable contract is stdout
# plus exit status, so the value is observed by PRINTING it exactly as perl does.
sub program_ret {
    my ($f, $value) = @_;
    my $printable = $value;
    if ($value->stamp_name ne q{Str}) {
        $printable = $f->make(q{Coerce}, inputs => [$value],
            from_repr => $value->stamp_name, to_repr => q{Str});
        $printable->set_stamp( Chalk::MOP::Type->named('Str') );
    }
    my $start = $f->make_cfg(q{Start});
    my $print = $f->make(q{Print}, inputs => [$printable]);
    $print->set_control_in($start);
    my $undef = $f->make(q{Constant}, value => undef, const_type => q{undef});
    $undef->set_stamp( Chalk::MOP::Type->named('Undef') );
    my $ret = $f->make_cfg(q{Return}, inputs => [$undef]);
    $ret->set_control_in($print);
    return $ret;
}

# Lower a Return node, run lli, return (stdout, ll-text). Dies on lli error.
sub lli_run {
    my ($ret) = @_;
    my $ll = Chalk::Target::LLVM->lower($ret, program_mode => 1);
    require Chalk::Test::Temp;
    my ($fh, $f) = Chalk::Test::Temp->file('.ll');
    print $fh $ll;
    close $fh;
    my $out = `$LLI $f 2>&1`;
    my $exit = $? >> 8;
    die "lli failed (exit $exit): $out\n--- .ll ---\n$ll" if $exit;
    chomp $out;
    return ($out, $ll);
}

sub _mk { Chalk::IR::NodeFactory->new }

# Build RegexMatch($subject_str =~ /$pattern/) -> Boolean (matched?).
# The pattern is a compile-time literal attr (NOT a graph input) — that is what
# makes the match runtime-free.
sub match_node {
    my ($f, $subject, $pattern) = @_;
    my $subj = $f->make('Constant', value => $subject, const_type => 'string');
    $subj->set_stamp( Chalk::MOP::Type->named('Str') );
    my $m = $f->make('RegexMatch', pattern => $pattern, flags => '', inputs => [$subj]);
    $m->set_stamp( Chalk::MOP::Type->named('Boolean') );
    return $m;
}

# T0: literal substring match — "foobar" =~ /foo/ is true.
subtest 'T0 literal match: "foobar" =~ /foo/ => prints 1' => sub {
    my $f = _mk();
    my $m = match_node($f, 'foobar', 'foo');
    my $ret = program_ret($f, $m);

    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };

    is($out, '1', 'matched literal substring => prints 1');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
    ok($ll !~ /Perl_|(?<![A-Za-z0-9_])SV(?![A-Za-z0-9_])|sv_|libperl|\bAV\b|\bHV\b/,
        'matcher .ll is libperl-free');
};

# T0: literal non-match — "foobar" =~ /xyz/ is false.
subtest 'T0 literal non-match: "foobar" =~ /xyz/ => prints empty' => sub {
    my $f = _mk();
    my $m = match_node($f, 'foobar', 'xyz');
    my $ret = program_ret($f, $m);

    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };

    is($out, '', 'non-matching literal => prints empty (false)');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

# T0: match not at offset 0 — "xfoo" =~ /foo/ is true (slide loop finds it).
subtest 'T0 literal match mid-string: "xfoo" =~ /foo/ => prints 1' => sub {
    my $f = _mk();
    my $m = match_node($f, 'xfoo', 'foo');
    my $ret = program_ret($f, $m);

    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };

    is($out, '1', 'matched substring at non-zero offset => prints 1');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

# ---------------------------------------------------------------------------
# T1: anchors — ^ (start), $ (end), ^...$ (full string).
# ^ collapses the slide loop to offset 0 only; $ requires the match to end at
# the subject length.
# ---------------------------------------------------------------------------

subtest 'T1 ^anchor: "foobar" =~ /^foo/ => prints 1 (matches at start)' => sub {
    my $f = _mk();
    my $m = match_node($f, 'foobar', '^foo');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '1', '/^foo/ matches "foobar" at offset 0');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T1 ^anchor non-match: "xfoo" =~ /^foo/ => prints empty (not at start)' => sub {
    my $f = _mk();
    my $m = match_node($f, 'xfoo', '^foo');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '', '/^foo/ does NOT match "xfoo" (foo is not at offset 0)');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T1 $anchor: "foobar" =~ /bar$/ => prints 1 (matches at end)' => sub {
    my $f = _mk();
    my $m = match_node($f, 'foobar', 'bar$');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '1', '/bar$/ matches "foobar" at the end');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T1 $anchor non-match: "foobar" =~ /foo$/ => prints empty (not at end)' => sub {
    my $f = _mk();
    my $m = match_node($f, 'foobar', 'foo$');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '', '/foo$/ does NOT match "foobar" (foo is not at the end)');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T1 full-string ^...$: "foo" =~ /^foo$/ => prints 1' => sub {
    my $f = _mk();
    my $m = match_node($f, 'foo', '^foo$');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '1', '/^foo$/ matches exactly "foo"');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T1 full-string non-match: "foobar" =~ /^foo$/ => prints empty' => sub {
    my $f = _mk();
    my $m = match_node($f, 'foobar', '^foo$');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '', '/^foo$/ does NOT match "foobar"');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

# ---------------------------------------------------------------------------
# T2: character classes — [...], negated [^...], ranges, \d \w \s shorthands,
# and `.` (any char). Each class atom is a predicate over one subject byte.
# ---------------------------------------------------------------------------

subtest 'T2 class range: "a9z" =~ /[0-9]/ => prints 1' => sub {
    my $f = _mk();
    my $m = match_node($f, 'a9z', '[0-9]');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '1', '/[0-9]/ finds the digit in "a9z"');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T2 class range non-match: "abc" =~ /[0-9]/ => prints empty' => sub {
    my $f = _mk();
    my $m = match_node($f, 'abc', '[0-9]');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '', '/[0-9]/ does NOT match "abc"');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T2 multi-range class: "_x" =~ /^[A-Za-z_]/ => prints 1' => sub {
    my $f = _mk();
    my $m = match_node($f, '_x', '^[A-Za-z_]');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '1', '/^[A-Za-z_]/ matches "_x" (underscore in class)');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T2 multi-range class non-match: "9x" =~ /^[A-Za-z_]/ => prints empty' => sub {
    my $f = _mk();
    my $m = match_node($f, '9x', '^[A-Za-z_]');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '', '/^[A-Za-z_]/ does NOT match "9x"');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T2 negated class: "abc" =~ /[^0-9]/ => prints 1' => sub {
    my $f = _mk();
    my $m = match_node($f, 'abc', '[^0-9]');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '1', '/[^0-9]/ matches a non-digit in "abc"');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T2 negated class non-match: "123" =~ /[^0-9]/ => prints empty' => sub {
    my $f = _mk();
    my $m = match_node($f, '123', '[^0-9]');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '', '/[^0-9]/ does NOT match an all-digit subject');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T2 \\d shorthand: "x7" =~ /\\d/ => prints 1' => sub {
    my $f = _mk();
    my $m = match_node($f, 'x7', '\\d');
    my $ret = program_ret($f, $m);
    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '1', '/\\d/ finds the digit in "x7"');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T2 \\w shorthand: "--a" =~ /\\w/ => prints 1; "---" => prints empty' => sub {
    my $f = _mk();
    my $m1 = match_node($f, '--a', '\\w');
    my $r1 = program_ret($f, $m1);
    my ($o1, $l1) = eval { lli_run($r1) };
    ok(!$@, "lowering + lli succeeded (match)") or do { diag("error: $@"); return };
    is($o1, '1', '/\\w/ matches the word char in "--a"');
    like($l1, qr/^; chalk T2/m, "T2's: the pattern a graph of its own");

    my $f2 = _mk();
    my $m2 = match_node($f2, '---', '\\w');
    my $r2 = program_ret($f2, $m2);
    my ($o2, $l2) = eval { lli_run($r2) };
    ok(!$@, "lowering + lli succeeded (non-match)") or do { diag("error: $@"); return };
    is($o2, '', '/\\w/ does NOT match "---"');
    like($l2, qr/^; chalk T2/m, "T2's: the pattern a graph of its own");
};

subtest 'T2 dot: "ab" =~ /a.b/ vs "axb" — . matches any char' => sub {
    my $f = _mk();
    my $m = match_node($f, 'axb', 'a.b');
    my $ret = program_ret($f, $m);
    my ($out, $ll) = eval { lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '1', '/a.b/ matches "axb" (dot = any char)');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

subtest 'T2 escaped literal: "a.b" =~ /a\\.b/ => prints 1; "axb" => prints empty' => sub {
    my $f = _mk();
    my $m1 = match_node($f, 'a.b', 'a\\.b');
    my $r1 = program_ret($f, $m1);
    my ($o1, $l1) = eval { lli_run($r1) };
    ok(!$@, "lowering + lli succeeded (escaped dot match)") or do { diag("error: $@"); return };
    is($o1, '1', '/a\\.b/ matches literal "a.b"');
    like($l1, qr/^; chalk T2/m, "T2's: the pattern a graph of its own");

    my $f2 = _mk();
    my $m2 = match_node($f2, 'axb', 'a\\.b');
    my $r2 = program_ret($f2, $m2);
    my ($o2, $l2) = eval { lli_run($r2) };
    ok(!$@, "lowering + lli succeeded (escaped dot non-match)") or do { diag("error: $@"); return };
    is($o2, '', '/a\\.b/ does NOT match "axb" (escaped dot is literal)');
    like($l2, qr/^; chalk T2/m, "T2's: the pattern a graph of its own");
};

# ---------------------------------------------------------------------------
# T3: greedy quantifiers — * + ? {n,m}. The inner recognizer becomes
# position-threaded: a quantified atom greedily consumes then BACKS OFF if the
# continuation fails (real backtracking, not naive maximal-munch).
# ---------------------------------------------------------------------------

# Helper: run one match and compare to expectation.
# The printed value cannot distinguish Boolean from Int (both print "1"), so the
# generated IR is also checked for the Boolean string-face coercion — an Int
# result would stringify via Stringify[Int] instead.
sub try_match {
    my ($subject, $pattern, $want, $label) = @_;
    my $f = _mk();
    my $m = match_node($f, $subject, $pattern);
    my $ret = program_ret($f, $m);
    my ($out, $ll) = eval { lli_run($ret) };
    if ($@) { fail("$label: lowering/lli failed: $@"); return }
    is($out, $want, $label);
    like($ll, qr/^; chalk T2/m,
        "$label: match stringified through the BOOLEAN face, not Int");
}

subtest 'T3 star: /ab*c/ — zero, many, and broken-tail cases' => sub {
    try_match('ac',     'ab*c', '1', '"ac"    =~ /ab*c/ (zero b)');
    try_match('abbbc',  'ab*c', '1', '"abbbc" =~ /ab*c/ (many b)');
    try_match('abx',    'ab*c', '',  '"abx"   !~ /ab*c/ (broken tail)');
};

subtest 'T3 plus: /ab+c/ — requires at least one' => sub {
    try_match('ac',    'ab+c', '',  '"ac"   !~ /ab+c/ (plus needs >=1)');
    try_match('abc',   'ab+c', '1', '"abc"  =~ /ab+c/');
    try_match('abbc',  'ab+c', '1', '"abbc" =~ /ab+c/');
};

subtest 'T3 optional: /ab?c/ — zero or one' => sub {
    try_match('ac',    'ab?c', '1', '"ac"   =~ /ab?c/ (zero)');
    try_match('abc',   'ab?c', '1', '"abc"  =~ /ab?c/ (one)');
    try_match('abbc',  'ab?c', '',  '"abbc" !~ /ab?c/ (two is too many)');
};

subtest 'T3 backtracking keystone: /a*ab/ — greedy must back off' => sub {
    # Naive maximal-munch eats all the a's and then fails on 'ab'.
    # Correct greedy-with-backoff matches: a* takes "aa", then "ab" matches.
    try_match('aaab', 'a*ab', '1', '"aaab" =~ /a*ab/ (backoff required)');
    try_match('b',    'a*ab', '',  '"b"    !~ /a*ab/');
};

subtest 'T3 counted: /^a{2,3}$/ — bounded repetition' => sub {
    try_match('aa',    '^a{2,3}$', '1', '"aa"   =~ /^a{2,3}$/');
    try_match('aaa',   '^a{2,3}$', '1', '"aaa"  =~ /^a{2,3}$/');
    try_match('a',     '^a{2,3}$', '',  '"a"    !~ /^a{2,3}$/ (too few)');
    try_match('aaaa',  '^a{2,3}$', '',  '"aaaa" !~ /^a{2,3}$/ (too many)');
};

subtest 'T3 the dominant lib/ shape: /^[A-Za-z_][A-Za-z0-9_]*$/' => sub {
    my $pat = '^[A-Za-z_][A-Za-z0-9_]*$';
    try_match('foo_1', $pat, '1', '"foo_1" is a valid identifier');
    try_match('_',     $pat, '1', '"_" is a valid identifier');
    try_match('9bad',  $pat, '',  '"9bad" is NOT (leading digit)');
    try_match('',      $pat, '',  '"" is NOT (empty)');
    try_match('a-b',   $pat, '',  '"a-b" is NOT (dash)');
};

subtest 'T3 class quantifier: /\d+/ finds a digit run' => sub {
    try_match('x42',  '\\d+', '1', '"x42" =~ /\\d+/');
    try_match('xyz',  '\\d+', '',  '"xyz" !~ /\\d+/');
};

# ---------------------------------------------------------------------------
# T4 (match side): capture groups are transparent to MATCHING — /(foo)/
# matches exactly where /foo/ does; (?:...) likewise. The capture VALUES are
# consumed by s///$N (see llvm-regex-subst.t) and later by G7's $1.
# ---------------------------------------------------------------------------

# (Print(Coerce(match)) is B::SoN's `print $s =~ /(..)/`: LIST context, so a
# match with a group prints its group, as perl does -- not its truth.)
subtest 'T4 groups transparent to matching' => sub {
    try_match('xfoo',  '(foo)',      'foo', '"xfoo" =~ /(foo)/ (group does not change matching)');
    try_match('xyz',   '(foo)',      '',  '"xyz"  !~ /(foo)/');
    try_match('ab',    'a(b)',       'b', '"ab"   =~ /a(b)/');
    try_match('a1b',   'a(\\d)b',    '1', '"a1b"  =~ /a(\\d)b/ (class inside group)');
    try_match('aXXb',  'a(X+)b',     'XX', '"aXXb" =~ /a(X+)b/ (quantifier inside group)');
    try_match('ab',    'a(?:b)',     '1', '"ab"   =~ /a(?:b)/ (non-capturing transparent)');
};

# ---------------------------------------------------------------------------
# Escape semantics (review F1, LIVE): byte escapes \t \n \r \f \a \e \0 \xHH
# must match the CONTROL byte, not the literal letter; assertion/unknown
# alphanumeric escapes (\b \B \A \z \Z \G \p ...) must DIE GAP, never silently
# literalize. lib/ uses s/\t/, \bRETVAL\b, /\A-?\d+\z/, [^\x20-\x7E].
# ---------------------------------------------------------------------------

subtest 'escape: \\t matches a TAB byte, not letter t' => sub {
    try_match("a\tb", 'a\\tb', '1', '"a<TAB>b" =~ /a\\tb/ (escape = tab byte)');
    try_match('atb',  'a\\tb', '',  '"atb"    !~ /a\\tb/ (NOT the literal letter t)');
};

subtest 'escape: \\n matches a NEWLINE byte' => sub {
    try_match("a\nb", 'a\\nb', '1', 'newline byte matched by \\n');
    try_match('anb',  'a\\nb', '',  'literal n NOT matched by \\n');
};

subtest 'escape: \\x hex escape matches the encoded byte' => sub {
    try_match('axb', 'a\\x78b', '1', '\\x78 is letter x by byte value');
    try_match('aXb', 'a\\x78b', '',  '\\x78 does not match X');
};

subtest 'escape: \\t inside a character class' => sub {
    try_match("a\t", '[\\t]', '1', '[\\t] matches a tab');
    try_match('at',  '[\\t]', '',  '[\\t] does not match letter t');
};

subtest 'escape: assertion/unknown alphanumeric escapes die GAP' => sub {
    for my $pat ('a\\bb', '\\Afoo', 'foo\\z', '\\p{L}', 'a\\Bb') {
        my $f = _mk();
        my $m = match_node($f, 'abc', $pat);
        my $ret = $f->make_cfg('Return', inputs => [$m]);
        eval { Chalk::Target::LLVM->lower($ret) };
        like($@, qr/GAP/, "pattern '$pat' dies as a loud GAP (not silent literal)");
    }
};

# ---------------------------------------------------------------------------
# Anchor semantics (review F2/F7): perl's $ also matches BEFORE a final
# newline; an escaped backslash before a trailing $ does not demote the
# anchor (backslash-run parity, not single-char lookbehind).
# ---------------------------------------------------------------------------

subtest '$ anchor matches before a trailing newline (perl semantics)' => sub {
    try_match("foo\n",  'foo$',  '1', '"foo\\n" =~ /foo$/ ($ before final newline)');
    try_match("foo\nx", 'foo$',  '',  '"foo\\nx" !~ /foo$/ (newline not final)');
    try_match("\n",     '^$',    '1', '"\\n" =~ /^$/ (empty line)');
    try_match('x',      '^$',    '',  '"x" !~ /^$/');
};

subtest 'trailing \\\\$ keeps the anchor (escaped backslash, then $)' => sub {
    # Pattern chars: a \ \ $ — perl reads literal a, literal backslash, ANCHOR.
    try_match("a\\",  'a\\\\$', '1', '"a\\" =~ /a\\\\$/ (anchor after escaped backslash)');
    try_match('a\\b', 'a\\\\$', '',  '"a\\b" !~ /a\\\\$/ (backslash not at end)');
};

# ---------------------------------------------------------------------------
# Guard pack (review): unsupported constructs DIE GAP, never silently diverge.
# ---------------------------------------------------------------------------

subtest 'guards: flags and mid-pattern anchors die GAP' => sub {
    # Flags on the match side must not be silently ignored (/i would compile a
    # case-sensitive matcher).
    my $f = _mk();
    my $subj = $f->make('Constant', value => 'FOO', const_type => 'string');
    $subj->set_stamp( Chalk::MOP::Type->named('Str') );
    my $m = $f->make('RegexMatch', pattern => 'foo', flags => 'i', inputs => [$subj]);
    $m->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $ret = $f->make_cfg('Return', inputs => [$m]);
    eval { Chalk::Target::LLVM->lower($ret) };
    like($@, qr/GAP/, 'RegexMatch with /i flags dies GAP (not silently case-sensitive)');

    # Mid-pattern ^ and $ are assertions in perl (usually unmatchable), not
    # literal bytes.
    for my $pat ('a^b', 'a$b') {
        my $f2 = _mk();
        my $m2 = match_node($f2, 'a^b', $pat);
        my $r2 = $f2->make_cfg('Return', inputs => [$m2]);
        eval { Chalk::Target::LLVM->lower($r2) };
        like($@, qr/GAP/, "mid-pattern anchor in '$pat' dies GAP (not literal byte)");
    }
};

# ---------------------------------------------------------------------------
# qr// (R2 shape): a compiled-regex VALUE is a Constant(const_type='regex')
# with :Regex repr; applying it with =~ is the existing Match BinOp. The
# lowering statically resolves the rhs pattern (compile-time literal) and
# inlines the same matcher — no new node class, no fn-ptr ABI.
# ---------------------------------------------------------------------------

subtest 'qr//: Constant(regex) + Match — "foobar" =~ qr/foo/ => prints 1' => sub {
    my $f = _mk();
    my $subj = $f->make('Constant', value => 'foobar', const_type => 'string');
    $subj->set_stamp( Chalk::MOP::Type->named('Str') );
    my $qr = $f->make('Constant', value => 'foo', const_type => 'regex');
    $qr->set_stamp( Chalk::MOP::Type->named('Regex') );
    my $m = $f->make('Match', inputs => [$subj, $qr]);
    $m->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $ret = program_ret($f, $m);

    my ($out, $ll);
    eval { ($out, $ll) = lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '1', 'qr-value applied via Match matches');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
    ok($ll !~ /Perl_|(?<![A-Za-z0-9_])SV(?![A-Za-z0-9_])|sv_|libperl|\bAV\b|\bHV\b/,
        'qr matcher .ll is libperl-free');
};

subtest 'qr// non-match: "xyz" =~ qr/foo/ => prints empty' => sub {
    my $f = _mk();
    my $subj = $f->make('Constant', value => 'xyz', const_type => 'string');
    $subj->set_stamp( Chalk::MOP::Type->named('Str') );
    my $qr = $f->make('Constant', value => 'foo', const_type => 'regex');
    $qr->set_stamp( Chalk::MOP::Type->named('Regex') );
    my $m = $f->make('Match', inputs => [$subj, $qr]);
    $m->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $ret = program_ret($f, $m);

    my ($out, $ll) = eval { lli_run($ret) };
    ok(!$@, "lowering + lli succeeded") or do { diag("error: $@"); return };
    is($out, '', 'qr-value non-match is false');
    like($ll, qr/^; chalk T2/m, "T2's: the pattern a graph of its own (its truth printed 1 or empty, above)");
};

done_testing;
