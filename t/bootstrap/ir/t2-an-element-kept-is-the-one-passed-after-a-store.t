# ABOUTME: `my $old = $r->[0]; $r->[0] = $new; $old->m` calls m on the old value (T2): an element or a field read
# ABOUTME: before a store to it is passed as the value it read, not as its place, which holds the new one by then.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

for my $case (
    [ "an element of a field's array, then a method", <<'P' ],
class N { field $n :param; field $in :reader = []; method hi { return $n } method him ($x) { return "$n$x" } }
my ( $a1, $b1 ) = map { N->new( n => $_ ) } "a", "b"; my $h = N->new( n => "h" ); push $h->in->@*, $a1; sub st ( $n, $i, $to ) { my $old = $n->in->[$i]; $n->in->[$i] = $to; return $old->hi } print st( $h, 0, $b1 ), "\n";
P
    [ "an element, then a method with an argument", <<'P' ],
class N { field $n :param; field $in :reader = []; method hi { return $n } method him ($x) { return "$n$x" } }
my ( $a1, $b1 ) = map { N->new( n => $_ ) } "a", "b"; my $l = [$a1]; sub st ( $l, $i, $to ) { my $old = $l->[$i]; $l->[$i] = $to; return $old->him(1) } print st( $l, 0, $b1 ), "\n";
P
    [ "a hash's element, then a method", <<'P' ],
class N { field $n :param; field $in :reader = []; method hi { return $n } method him ($x) { return "$n$x" } }
sub st ( $h, $i, $to ) { my $old = $h->{$i}; $h->{$i} = $to; return $old->hi } my ( $a1, $b1 ) = map { N->new( n => $_ ) } "a", "b"; print st( { k => $a1 }, "k", $b1 ), "\n";
P
    [ "a field, then a method", <<'P' ],
class N { field $n :param; field $f = undef; method hi { return $n } method him ($x) { return "$n$x" } method sw ($t) { my $old = $f; $f = $t; return $old ? $old->hi : "none" } }
my ( $a1, $b1 ) = map { N->new( n => $_ ) } "a", "b"; my $h = N->new( n => "h" ); print $h->sw($a1), $h->sw($b1), $h->sw(undef), $h->sw(undef), "\n";
P
    [ "an element, then a sub", <<'P' ],
class N { field $n :param; field $in :reader = []; method hi { return $n } method him ($x) { return "$n$x" } }
sub g ($x) { return "g$x" } sub st ( $l, $i, $to ) { my $old = $l->[$i]; $l->[$i] = $to; return g($old) } print st( [3], 0, 4 ), "\n";
P
    [ "an element, then a sub that writes its argument", <<'P' ],
class N { field $n :param; field $in :reader = []; method hi { return $n } method him ($x) { return "$n$x" } }
sub g { $_[0]++; return "g$_[0]" } sub st ( $l, $i, $to ) { my $old = $l->[$i]; $l->[$i] = $to; my $r = g($old); return "$r $old $l->[0]" } print st( [3], 0, 8 ), "\n";
P
    [ "an element passed as itself beside one kept", <<'P' ],
class N { field $n :param; field $f = undef; method hi { return $n } method him ($x) { return "$n$x" } method sw ($t) { my $old = $f; $f = $t; return $old ? $old->hi : "none" } }
sub w { $_[0] .= "!"; return "g$_[0]" } my @a = ( "p", "q" ); sub v ($r) { my $o = $r->[0]; $r->[0] = "z"; print w( $r->[1] ), w($o), "@$r $o\n" } v( \@a ); print "@a\n";
P
    [ "an element, then a call through a code value", <<'P' ],
class N { field $n :param; field $f = undef; method hi { return $n } method him ($x) { return "$n$x" } method sw ($t) { my $old = $f; $f = $t; return $old ? $old->hi : "none" } }
sub w { return "g" . join ",", @_ } sub v ($r) { my $o = $r->[0]; $r->[0] = "z"; my $m = "w"; my $c = \&w; print $c->( $o, $r->[1] ), main->can("w")->($o), "\n" } v( [ "p", "q" ] );
P
) {
    my ( $name, $src ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh qq{use v5.42; use experimental "class"; no warnings;\n$src}; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
