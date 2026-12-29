# ABOUTME: perl keeps a match's groups in one place however deep the calls are: a call (or a DESTROY) that runs the
# ABOUTME: same match again changes $1 and $& for its caller; one whose match fails does not.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n"; close $fh;
    my $r = eval { Chalk::CodeGen::Harness::TapDiff->compare($pl) } // { verdict => 'DIED', why => $@ };
    is( $r->{verdict}, 'SAME', $name ) or diag( ( $r->{why} // '' ) . "\nT2:   " . ( $r->{llvm}{out} // '' ) . "\nperl: " . ( $r->{perl}{out} // '' ) );
}

same 'read before the call and after it' => <<'P';
sub f ($s, $n) { if ($s =~ /(\w+)/) { my $a = $1; f("in$n", $n - 1) if $n; return "$a/$1" } "none" }
say f("top", 0); say f("top", 1); say f("top", 2);
P
same 'the whole match and a length, each depth' => <<'P';
sub f ($s, $n) { $s =~ /(\w+)/ or return; my $before = "<$1>"; f("in$n", $n - 1) if $n; say "$before $1 $& ", length $1; }
f("topmost", 1); f("a b", 3);
P
same 'a closure calling itself, a group that took no part' => <<'P';
my $f; $f = sub ($s, $n) { if ($s =~ /^(\d+)(x)?/) { my $x = $1 + 1; $f->("7x", 0) if $n; return join ",", $x, $1, $2 // "undef" } "no" };
say $f->("12", 1); say $f->("12x", 0);
P
same 'in a while loop of a /g match' => <<'P';
sub f ($s, $n) { my @r; while ($s =~ /(\w)/g) { my $c = $1; f("xy", 0) if $n; push @r, "$c$1" } join " ", @r }
say f("abc", 1);
P
same 'a match that fails changes nothing' => <<'P';
sub a1 ($s, $n) { $s =~ /(\d+)/ or return "fail"; a1("nodigits", 0) if $n; $1 }
say a1("12", 1);
P
same 'more than one group' => <<'P';
sub a2 ($s, $n) { $s =~ /(\w)(x)?/ or return; a2("bx", 0) if $n; join ',', $1, $2 // 'u', $& }
say a2("a", 1); say a2("ax", 0);
P
same 'the call in the arm of an && test, the capture after it' => <<'P';
sub a3 ($s, $n) { if ($s =~ /(\w+)/ && $n) { a3("in", 0) } $1 }
say a3("top", 1); say a3("top", 0);
P
same 'a DESTROY an undef runs' => <<'P';
package D { sub new { bless {}, shift } sub DESTROY { main::a4("zz", 0) } }
sub a4 ($s, $n) { $s =~ /(\w+)/; if ($n) { my $t = D->new; undef $t } $1 }
say a4("top", 1);
P
same 'a DESTROY the end of a block runs' => <<'P';
package D { sub new { bless {}, shift } sub DESTROY { main::a5("zz", 0) } }
sub a5 ($s, $n) { $s =~ /(\w+)/; if ($n) { my $t = D->new; 1 } my $r = $1; $r }
say a5("top", 1);
P
same 'the call in a sort block' => <<'P';
sub a6 ($s, $n) { $s =~ /(\w+)/; my @l = $n ? sort { a6("s$a", 0); $a <=> $b } 2, 1 : (); "$1 @l" }
say a6("top", 1);
P
same 'a call in a bare block' => <<'P';
sub a7 ($s, $n) { $s =~ /(\w+)/; { local $_ = 1; a7("blk", 0) if $n; } $1 }
say a7("top", 1);
P
same 'operands before the call, read when their op runs' => <<'P';
sub b1 ($s, $n) { $s =~ /(\w+)/; return $1 . b1("in", 0) . $1 if $n; "" }
sub b2 ($s, $n) { $s =~ /(\w+)/; return join ',', $1, b2("in", 0), $1 if $n; "" }
say b1("top", 1); say b2("top", 1);
P
same 'a call in an eval that dies' => <<'P';
sub b3 ($s, $n) { $s =~ /(\w+)/; my $r = $1; eval { b3("ev", 0); die } if $n; "$r$1" }
say b3("top", 1);
P
same 'through another sub, in a loop' => <<'P';
sub g ($s, $n) { return f($s, $n) }
sub f ($s, $n) { my $out = ''; for my $w (split / /, $s) { if ($w =~ /^(\w)(\w*)$/) { $out .= "[$1"; g("zq", 0) if $n; $out .= "$2]"; } } $out }
say f("ab cd", 1); say f("ab cd", 0);
P
same 'a method that walks its children' => <<'P';
use feature 'class'; no warnings 'experimental::class';
class N { field $kids :param = []; field $name :param; method show { my $r = ''; if ($name =~ /(\w)(\w*)/) { $r = $1; $r .= $_->show for @$kids; $r .= "$2;" } $r } }
say N->new(name => 'top', kids => [ N->new(name => 'kid'), N->new(name => 'son') ])->show;
P
same 'two calls, print between' => <<'P';
sub f ($s, $n) { if ($s =~ /(\w+)/) { print "$1 "; f($n, $n - 1) if $n; print "$1 "; f("x$n", 0) if $n; print "$1;" } }
f("top", 2); say "";
P
same 'read at one depth, used after the next call' => <<'P';
sub f ($s, $n) { $s =~ /(\w+)/ or return ''; f("a$n", 0) if $n; my $x = $1; f("b$n", 0) if $n; my $y = $1; "$x $y $1" }
say f("top", 1); say f("top", 0);
P
same 'a sub called in a list and as one value' => <<'P';
sub g { return @_ ? (1, 2, 3) : () }
sub f ($s, $n) { $s =~ /(\w+)/; my @l = $n ? f("in", $n - 1) : (); my $c = $n > 1 ? f("one", 0) : 0; print "$1;"; return g($1) }
my @x = f("top", 2); my $y = f("low", 1); say "@x $y";
P
same 'its capture kept to the next pass of a loop' => <<'P';
sub f ($s, $n) { my $p = '-'; my $r = ''; for my $i (1 .. 3) { "$s$i" =~ /(\w+)/; $r .= "$p,"; f("in$i", 0) if $n; $p = $1 } "$r$p" }
say f("t", 1); say f("t", 0);
P
same 'a subject changed after its match' => <<'P';
sub f ($s, $n) { if ($s =~ /(\w+)/) { $s = "gone"; f("in", 0) if $n; $s .= "x"; return "$1$s" } '' }
say f("top", 1); say f("top", 0);
P
same 'a string past ASCII' => <<'P';
sub f ($s, $n) { if ($s =~ /(.)$/) { f("na\x{ef}v\x{e9}\x{263a}", 0) if $n; return ord($1) . length $1 } '' }
say f("top", 1);
P
same 'a match in the arm of an if of three tests' => <<'P';
sub k ($t, $n) { if (length $t && $n < 5 && $t =~ /^([a-z])(.*)/) { my $r = $n ? k("zy", 0) : ""; return $r . "[$2]" if $1 eq "z"; return "$r$1-$2" } "none" } say k("abc", 1); say k("zabc", 0); say k("", 0); say k("1", 1);
P
same 'the same, read before the call and after it' => <<'P';
sub k ($t, $n) { if (length $t && $t =~ /^([a-z])/) { return "a$1" if $1 eq "a"; k("zz", 0) if $n; return "b$1" } "none" } say k("abc", 1); say k("bc", 1); say k("9", 1);
P
same 'a match in a ?: of an &&, a capture given to the call' => <<'P';
sub k ($t, $n) { my $r = $t && $t =~ /(\w)(\w)/ ? k2($1, $n) . $2 : "no"; $r } sub k2 ($c, $n) { $n ? k("xy", $n - 1) . $c : $c } say k("ab", 2); say k("ab", 0); say k("", 1);
P
same 'a match in the arm of an if, its capture copied' => <<'P';
sub k ($t, $n) { if ($t && $t =~ /(\w+)/) { my $x = $1; k("in", 0) if $n; return $x } "none" } say k("abcd", 2);
P
same 'a match in each arm of a ?:' => <<'P';
sub k ($t, $n) { my $r = $t =~ /(x)/ ? "x$1" : $t =~ /(a)/ ? "a$1" : "o"; k("in", 0) if $n; $r } say k("a,b", 2);
P
same 'captures as a hash key and an argument' => <<'P';
sub k ($t, $n) { if ($t && $t =~ /(\w+)/) { my @l = ($1, k("in", 0), $1) if 0; } my %h; if ($t =~ /^(\w)(\w*)$/) { $h{$1} = $n ? k($2, $n - 1) : $2; return join '|', map { "$_=$h{$_}" } sort keys %h } "none" }
say k("abcd", 2);
P
same 'the whole match alone, no groups' => <<'P';
sub k ($t, $n) { $t =~ /\w+/ or return ""; my $a = $&; k("in", 0) if $n; "$a$&" } say k("top", 1); say k("top", 0);
P
same 'a pattern given as a qr' => <<'P';
sub k ($t, $n, $re) { $t =~ $re or return ""; my $a = $1; k("in", 0, $re) if $n; "$a$1" } say k("top", 1, qr/(\w+)/); say k("top", 0, qr/(o)/);
P
same 'two anonymous subs: each has its own groups' => <<'P';
my ($f, $g); $f = sub ($t, $n) { $t =~ /(\w+)/ or return ""; $f->("in", 0) if $n; $g->("gg", 0) if $n; $1 }; $g = sub ($t, $n) { $t =~ /(\w+)/ or return ""; $g->("in", 0) if $n; $f->("ff", 0) if $n; $1 }; say $f->("a", 1), $g->("b", 1), $f->("c", 0), $g->("d", 0);
P
same 'two subs of one name in two packages' => <<'P';
package A { sub k ($t, $n) { $t =~ /(\w+)/ or return ""; B::k("bb", $n - 1) if $n; $1 } } package B { sub k ($t, $n) { $t =~ /(\w+)/ or return ""; A::k("aa", $n - 1) if $n; $1 } } say A::k("x", 0), A::k("x", 1), A::k("x", 2), B::k("y", 3);
P
same 'a group that took no part in the last match' => <<'P';
sub k ($t, $n) { if ($t =~ /(\w)(\d)?/) { k("z9", 0) if $n; return defined $2 ? "d$2" : "u" } } say k("a", 1); say k("a", 0); say k("a5", 0);
P

# A CHOICE OF THE CAPTURE past the `&&` its match ran in: made after the call,
# not where the match's branch met.
same 'a capture in one arm of a choice' => <<'P';
sub g ($x) { return $x }
sub f ( $s, $d ) {
    if ( $d < 3 && $s =~ /\A([dH])(.*)/ ) {
        my $r = g( f( 'dx', $d + 1 ) );
        return $r . ( $d ? $2 : 1 );
    }
    return "leaf$d";
}
say f( $_, 0 ) for 'H*', 'H12', 'H', 'd5', 'q';
P
same 'its length in one arm' => <<'P';
sub g ($x) { return $x }
sub f ( $s, $d ) {
    if ( $d < 3 && $s =~ /\A([dH])(.*)/ ) {
        my $r = g( f( 'dx', $d + 1 ) );
        return $r . ( $d ? length $2 : 1 );
    }
    return "leaf$d";
}
say f( $_, 0 ) for 'H*', 'H12', 'H', 'd5', 'q';
P
same 'a capture tested and picked' => <<'P';
sub g ($x) { return $x }
sub f ( $s, $d ) {
    if ( $d < 3 && $s =~ /\A([dH])(.*)/ ) {
        my $r = g( f( 'dx', $d + 1 ) );
        return $r . ( $2 eq '*' ? -1 : length $2 ? $2 : 1 );
    }
    return "leaf$d";
}
say f( $_, 0 ) for 'H*', 'H12', 'H', 'd5', 'q';
P
same 'a capture with a default' => <<'P';
sub g ($x) { return $x }
sub f ( $s, $d ) {
    if ( $d < 3 && $s =~ /\A([dH])(.*)/ ) {
        my $r = g( f( 'dx', $d + 1 ) );
        return $r . ( $1 // 'none' );
    }
    return "leaf$d";
}
say f( $_, 0 ) for 'H*', 'H12', 'H', 'd5', 'q';
P
same 'a capture on the right of an and' => <<'P';
sub g ($x) { return $x }
sub f ( $s, $d ) {
    if ( $d < 3 && $s =~ /\A([dH])(.*)/ ) {
        my $r = g( f( 'dx', $d + 1 ) );
        return $r . ( $d && $2 );
    }
    return "leaf$d";
}
say f( $_, 0 ) for 'H*', 'H12', 'H', 'd5', 'q';
P
done_testing;
