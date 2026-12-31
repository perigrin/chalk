# ABOUTME: Variables through the LLVM builder that is being written: package scalars stored and read, a
# ABOUTME: `my` changed in one arm, and those of a later part refused by name; against perl's output.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::CodeGen::Harness::LLI;
use Chalk::Test::NewPath;

my $path = Chalk::Test::NewPath->new;
plan skip_all => 'perl5-son not found at ' . $path->son . ' (set PERL5_SON_LIB)' unless -f $path->son . '/B/SoN.pm';
plan skip_all => 'no lli' unless Chalk::CodeGen::Harness::LLI->lli;

for my $source (
    q{our $x = 5; my $was = $x; $x = "six"; print $was, $x; $x = $x . "!"; print $was, $x, "\n";},
    q{our $x = 1; $x = $x + 1; $x = $x + 1; print $x; $x += 2; print $x++, $x, "\n";},
    q{our $s = "a"; $s .= "b"; my $t = $s; $s .= $s; print $s, $t, length $s, "\n";},
    q{no warnings; our $u; print "[", $u, "]", defined $u ? "set" : "undef"; $u = 1; print $u, "\n";},
    # A read kept from before a store in an arm.
    q{our $x = "old"; my $c = 1; my $was = $x; if ($c) { $x = "new" } print $was, $x, "\n";},
    q{our $x = "old"; my $c = 0; my $was = $x; if ($c) { $x = "new"; print "in" } else { print $x } print $was, $x, "\n";},
    q{our $x = 3; our $c = 1; if ($c) { $x = $x + 1; $c = 0 } else { $x = 0.5 } print $x, $c ? "t" : "f", $x > 3 ? $x : 1, "\n";},
    q{our $x = 0; our $y = "y"; $x ||= $y; $y &&= "z"; our $z //= 4; print $x, $y, $z, "\n";},
    q{our ( $x, $y ) = ( 1, 2 ); ( $x, $y ) = ( $y, $x ); print $x, $y, "\n";},
    # Stores that read what they store to.
    q{our $x = 1; $x += 1; $x += 2; $x .= "a"; $x .= $x; print $x; $x = $x; print $x, "\n";},
    q{our $x = 1; my $c = 1; if ($c) { $x += 1; $x += 1 } $x += 1; print $x, "\n";},
    # Names: two packages', and two that differ in where the `_` is.
    q{our $x = 1; package A; our $x = 2; package main; print $x, $A::x, $main::x; $A::x = 7; print $A::x, $x, "\n";},
    q{$a::b_c = 1; $a_b::c = 2; print $a::b_c, $a_b::c, "\n";},
    q{our $x; my $y = $x = 5; $x = 6; print $y, $x, "\n";},
    q{our $x = 1; our $y = 2; my $t = $x; $x = $y; $y = $t; print $x, $y, $x + $y, $x . $y, "\n";},
    q{our $x = "5"; our $y = $x + 1; $x = 0.5; print $x + $y, $x < $y ? "less" : "more", !$x, -$x, $x == 0.5, "\n";},
    # A `my` that B::SoN made plain values.
    q{my $x = 1; my $c = 1; if ($c) { $x = "a" } print $x; $x = $x . $x; print $x, "\n";},
) {
    my ( $want, $got ) = ( $path->perl($source), eval { $path->run($source) } );
    is $got->{out},  $want->{out},  "stdout: $source" or diag $@ || $got->{err};
    is $got->{exit}, $want->{exit}, '... and exit status';
}

for my $case (
    [ 'my $x = 1; my $r = \$x; $$r = 2; print $x;',      qr/the operation \w+/,         'a `my` kept in memory' ],
    [ 'our @a; our $n = 1; $a[0] = 1; print $a[0];',     qr/the operation \w+/,         'an array' ],
    [ 'our $x = 1; { local $x = 2; print $x } print $x;', qr/`local`/,                 '`local`' ],
    [ 'our $y = 1; *x = \$y; our $x; print $x;',         qr/the operation \w+|a glob/,  'a glob' ],
    [ '$_ = 5; print $_;',                               qr/the special variable \$_/,  '$_' ],
    [ 'print $@;',                                       qr/the special variable \$@/,  '$@' ],
    [ '$, = "-"; print 1, 2;',                           qr/the special variable \$,/,  '$,' ],
    [ '$\\ = "-"; print 1, 2;',                          qr/the special variable \$\\/, '$\\' ],
    [ 'print $0;',                                       qr/the special variable \$0/,  '$0' ],
    [ 'print $!;',                                       qr/the special variable \$!/,  '$!' ],
) {
    my ( $source, $why, $what ) = @$case;
    like dies { $path->text($source) }, qr/\AT2: out of its slices \((?:$why)/, "$what is refused by name: $source";
}

done_testing;
