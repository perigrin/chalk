# ABOUTME: A reference to a value just made (`\"a$x"`, `${\ f() }`), a foreach over a written-out list whose item is
# ABOUTME: handed to a call beside scalar references, quotemeta, and a `?:` of lists returned: all as perl gives them.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.t');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    <<~'P',
    use v5.42; sub f ($x) { my $r = \"a$x"; return ref($r) . $r->$* } print f(1), f(2), "\n";
    P
    <<~'P',
    use v5.42; sub g ($x) { $x . "!" } sub f ($x) { return "v(${\ g($x)})" } print f(1), f(2), "\n";
    P
    <<~'P',
    use v5.42; sub f ($x) { my $is; $is = \"$@" unless eval { die "no $x\n" if $x > 1; $is = $x + 5; 1 }; return $is } for my $i ( 1, 2 ) { my $v = f($i); print ref $v ? "ref " . $v->$* : "$v\n" }
    P
    <<~'P',
    use v5.42; my @k; for my $i ( 1 .. 3 ) { push @k, \( $i * 2 ) } $k[0]->$* = 9; print join( ",", map { $_->$* } @k ), "\n";
    P
    <<~'P',
    use v5.42; sub f ($x) { \"a$x" } for my $i (1, 2) { my $v = f($i); print $v->$*, "\n" }
    P
    <<~'P',
    use v5.42; sub f ($x) { \"a$x" } my ($p, $q) = (1, 2); for my $i ($p, $q) { my $v = f($i); $i .= "z"; print $v->$*, "\n" } print "$p $q\n"
    P
    <<~'P',
    use v5.42; sub f { $_[0] .= "w"; \"a$_[0]" } my ($p, $q) = (1, 2); for my $i ($p, $q) { my $v = f($i); print $v->$*, "\n" } print "$p $q\n"
    P
    <<~'P',
    use v5.42; sub f ($x) { \"a$x" } my %h = (a => 1); for my $i (map { $_ . "m" } keys %h) { my $v = f($i); print $v->$*, "\n" }
    P
    <<~'P',
    use v5.42; my ($p, $q) = (1, 2); sub h { $p .= "h"; $q .= "h" } for my $i ($p, $q, 7) { print $i; h(); print $i; $q = 5; print "$i\n" }
    P
    <<~'P',
    use v5.42; my ($p, $q) = (1, 2); my $r = \$q; sub g ($x) { $r->$* .= "g"; $x } for my $i ($p, $q) { my $o = $i; my $z = g($i); print "$o $z $i\n" }
    P
    <<~'P',
    use v5.42; our $g = 3; my $h = { a => 1 }; sub w { $g++; $h->{a}++ } for my $i ($g, $h->{a}, 9) { my $b = $i; w(); print "$b$i\n" }
    P
    <<~'P',
    use v5.42; sub f { $_[0] = "s" } my ($p, $q) = (1, 2); for my $i ($p, $q) { f($i); print $i } print "$p$q\n"
    P
    <<~'P',
    use v5.42; sub f ($x) { \"a$x" } for my $i (1, undef, "z") { my $v = f($i // "u"); print $v->$*, defined $i ? $i : "-", "\n" }
    P
    <<~'P',
    use v5.42; sub f ($x) { my @l = ($x, 2); return $x ? ( $x, \@l ) : () } my ($p, $l) = f(3); print $p, "@$l"; my @n = f(0); print scalar(@n), "\n";
    P
    <<~'P',
    use v5.42; sub f ($x) { my @l = ($x, 2); return $x ? ( $x, \@l ) : () } my $s = f(3); print "@$s"; my $u = f(0); print defined $u ? "d" : "u", "\n";
    P
    <<~'P',
    use v5.42; sub f ($x) { return $x ? ( $x, $x + 1 ) : () } my $s = f(3); my @l = f(3); print "$s@l\n";
    P
    <<~'P',
    use v5.42; my @w = ("a.b", "x"); print join( "|", map { quotemeta } @w ), "\n";
    P
    <<~'P',
    use v5.42; my $x = "a.b*\n_c-"; print quotemeta($x), "|", quotemeta(""), "\n"; sub f ($s) { $s =~ /(b)(c)?/ ? ( $1, "$1!" ) : () } print scalar( f("abc") ), f("ab"), defined f("z") ? 1 : 0, "\n";
    P
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r }

done_testing;
