# ABOUTME: `( $want, $start ) = ( $2, $x ); $start->find($want)` hands find both new values (T2): a variable of a
# ABOUTME: list assignment that a call is handed as its place is stored there, its target naming a version or not.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

my $class = 'class P { field $n :param; field $up :param = undef; method up { $up } method find ($w) { return "$n/$w" } } my $p = P->new( n => "a" ); my $q = P->new( n => "b", up => $p );' . "\n";
for my $case (
    [ "in an arm, then a method on it", <<'P' ],
sub f ( $o, $w0 ) { my ( $want, $start ) = ( $w0, $o ); my $m; if ( $want =~ /\A(.+)::S::(\w+)\z/ ) { my $x = $o; ( $want, $start ) = ( $2, $x ? $x->up : undef ); $m = $start->find($want) if $start } else { $start = $o ? $o->up : undef } for ( my $c = $start; $c && !$m; $c = $c->up ) { $m = $c->find($want) } return $m // "none" }
print f( $q, "X::S::go" ), " ", f( $q, "k" ), " ", f( $p, "X::S::go" ), "\n";
P
    [ "after the arms join", <<'P' ],
sub f ( $o, $c ) { my ( $w, $s ) = ( "k", $o ); if ($c) { ( $w, $s ) = ( "l", $o->up ) } return $s->find($w) }
print f( $q, 0 ), " ", f( $q, 1 ), "\n";
P
    [ "in a loop", <<'P' ],
sub f ($o) { my ( $w, $s ) = ( 0, $o ); my $r = ""; while ($s) { $r .= $s->find($w); ( $w, $s ) = ( $w + 1, $s->up ) } return $r }
print f($q), "\n";
P
    [ "a sub that writes its argument", <<'P' ],
sub w { $_[0] .= "!"; return "<$_[0]>" }
sub f ( $o, $c ) { my ( $w, $s ) = ( "k", $o ); if ( $w =~ /(k)/ ) { ( $w, $s ) = ( "l$1", $c ? "y" : "z" ); return w($s) . $s . w($w) . $w if $s } return $w }
print f( 1, 0 ), " ", f( 2, 1 ), "\n";
P
    [ "swapped, then handed", <<'P' ],
sub g { return join ",", @_ }
sub f ( $x, $y, $c ) { my ( $l, $m ) = ( $x, $y ); if ( $x =~ /(\d)/ ) { ( $l, $m ) = ( $m, $l ) if $c; return g( $l, $m ) } return g( $m, $l ) }
print f( 1, 2, 0 ), " ", f( 1, 2, 1 ), " ", f( "a", "b", 1 ), "\n";
P
    [ "one arm by a list, one by a scalar assignment", <<'P' ],
sub g { return join ",", map { $_ // "u" } @_ }
sub f ($c) { my ( $w, $s ) = ( "k", 5 ); if ($c) { ( $w, $s ) = ( "l", 6 ) } else { $s = 7 } my $r = g( $s, $w ); $s = 8; return $r . g( $s, $w ) }
print f(0), " ", f(1), "\n";
P
) {
    my ( $name, $src ) = $case->@*;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class';\n$class$src"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', "perl's answer, $name" ) or diag( $r->{why} // '' );
}
done_testing;
