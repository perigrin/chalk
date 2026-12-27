# ABOUTME: A list handed to a call or stored whole: a method's own arity checked, subs that call each other giving one value in
# ABOUTME: list context, items handed to a sub that writes its argument, `@r = f( \@r )->@*`, `\@rest`, a merge nothing reads.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

while ( my $src = <DATA> ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.t');
    print $fh "use v5.42; use experimental 'class'; $src"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $src =~ s/\n//r or diag( $r->{why} // '' );
}
done_testing;
__DATA__
class S { method g ($p, $q) { "$p$q" } method f ($r) { $self->g(@$r) } } print S->new->f([1, 2]), "\n";
class S { method g ($p, $q) { "$p$q" } method f ($r) { my $e = eval { $self->g(@$r); 1 } ? "ok" : $@; $e } } print S->new->f([1, 2]), S->new->f([1]), S->new->f([1, 2, 3]);
class S { method g ($p, $q = 5) { "$p$q" } method f ($r) { my $e = eval { $self->g(@$r) } // $@; $e } } print S->new->f([1, 2]), S->new->f([1]), S->new->f([]), S->new->f([1, 2, 3]);
class S { method g ($p, $q) { "$p$q" } method f ($r) { $self->g(1, @$r) } } class T { method g ($p) { "T$p" } } print S->new->f([2]), T->new->g(3), "\n";
sub g ($n) { return $n ? f( [ $n - 1 ] ) : "z" } sub f ($p) { return g($p->[0]) } print f([3]), "\n";
sub g ($n, @r) { return "@r" if $n < 1; my $l = [ $n - 1, "x" ]; return f($l) } sub f ($p) { return g(@$p) } print f([3, "a"]), "\n";
sub g ($n, $r) { return "$r" if $n < 1; return f( $n - 1, "x" ) } sub f ($p, $q) { return g($p, $q) } print f(3, "a"), "\n";
sub g ($n, $r) { return "$r" if $n < 1; return f( [ $n - 1, "x" ] ) } sub f ($p) { my ($c, $d) = @$p; return g($c, $d) } print f([3, "a"]), "\n";
sub a1 ($n) { return b1($n) } sub b1 ($n) { return $n if $n < 1; my $v = a1( $n - 1 ); return $v + 5 } my @l = a1(3); print "@l", scalar( a1(2) ), "\n";
sub a1 ($n) { return b1($n) } sub b1 ($n) { my $v = $n < 1 ? 9 : a1( $n - 1 ); $v + 5 } my @l = ( a1(3), 1 ); print "@l", scalar( a1(2) ), "\n";
class S { method a1 ($n) { return $self->b1($n) } method b1 ($n) { return "z$n" if $n < 1; return $self->a1( $n - 1 ) } } my @l = S->new->a1(3); print "@l", scalar( S->new->b1(2) ), "\n";
sub g ($n, @r) { return "@r" if $n < 1; return f( [ $n - 1, "x" ] ) } sub f ($p) { return g(@$p) } print f([3, "a"]), "\n";
sub w { $_[0] .= "w" } my $o = ""; sub f (@w) { my @y = grep { $_ } @w; my @l = grep { $_ ne "x" } @y; w($_) for @l ? @l : @y; "@l|@y;" } print f("a", "x", "b"), f("x"), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my @l = grep { $_ ne "x" } @y; w($_) for @l > 1 ? ( grep { $_ ne "b" } @y ) : @l; "@l|@y;" } print f("a", "x", "b"), f("b"), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my @l = map { "$_-" } @y; my @m = grep { $_ ne "x" } @y; for ( @l > 1 ? @l : @m ) { w($_); print } "@l|@m|@y;" } print f("a", "x", "b"), f("b"), "\n";
sub w { $_[0] .= "w" } my %h = ( a => 1 ); my @o; for ( keys %h ) { w($_); push @o, $_ } print "@o|", join( ",", keys %h ), "\n";
sub w { $_[0] .= "w" } my %h = ( a => 1 ); my @o; for ( keys %h, "k$h{a}" ) { w($_); push @o, $_ } print "@o|", join( ",", keys %h ), "\n";
sub w { $_[0] .= "w" } my %h = ( a => 1 ); w( keys %h ); w( values %h ); print %h, "\n";
sub pk ($st, $k = 0) { $st->{c}[ $st->{i} + $k ] } sub gap ($st, $w) { die "GAP $w\n" } sub esc ($st) { $st->{i}++; return 7 } sub f ($st) { my @r; while (1) { my $c = pk($st) // die "end\n"; last if $c eq "]"; if ( $c eq "[" ) { $st->{i}++; next } my $lo; if ( $c eq "b" ) { $st->{i}++; my $e = pk($st) // die "bb\n"; if ( $e =~ /\A[dws]\z/ ) { push @r, [ 0, 0 ]; $st->{i}++; next } $lo = esc($st) } else { $lo = ord $c; $st->{i}++ } if ( ( pk($st) // "" ) eq "-" ) { $st->{i}++; my $h = pk($st); push @r, [ $lo, ord $h ]; $st->{i}++; next } push @r, [ $lo, $lo ] } return join ",", map { "@$_" } @r } print f( { i => 0, c => [ "a", "[", "b", "d", "b", "x", "c", "-", "e", "]" ] } ), "\n";
sub g ($r) { [ reverse @$r ] } sub f ($s) { my @r = (1, 2); @r = +( g( \@r ) )->@*; return { r => \@r } } print f(1)->{r}->@*, "\n";
sub g ($r) { [ reverse @$r ] } sub f ($s) { my @r = (1, 2); if ($s) { @r = +( g( \@r ) )->@*; } return "@r" } print f(1), f(0), "\n";
sub g ($r) { $r } sub f ($s) { my @r = (1, 2); @r = ( 0, g( \@r )->@*, $s ); return "@r" } print f(5), "\n";
sub g ($r) { +{ %$r, z => 1 } } sub f ($s) { my %r = ( a => 1 ); %r = ( g( \%r )->%*, b => $s ); return join ",", map { "$_$r{$_}" } sort keys %r } print f(5), "\n";
sub g ($r) { $r->[0] } sub f ($s) { my @r = ( [ 3, 4 ], 2 ); my $q = [ 5 ]; @$q = g( \@r )->@*; $r[0][0] = 7; return "@$q" } print f(5), "\n";
class C { field $n :param; method go { "@$n" } } sub f ($b, @n) { C->new( n => \@n )->go } print f( 4, 5, 6 ), "\n";
sub g ($r) { push @$r, 9; $r->[0] .= "g" } sub f ($b, @n) { g( \@n ); "@n$b" } my @c = ( 1, 2, 3 ); print f(@c), "@c", f( 7, 8 ), "\n";
sub f ($b, @n) { [ $b, \@n ] } my @k = map { f( $_, $_ * 2, $_ * 3 ) } 1 .. 3; push $k[0][1]->@*, "x"; print join( "|", map { "$_->[0]:$_->[1]->@*" } @k ), "\n";
sub g ($r) { shift @$r } sub f (@n) { my $s = ""; while (@n) { $s .= g( \@n ) . "," } $s } print f( 1, 2, 3 ), "\n";
sub g ($r, $x) { $x ? [ @$r ] : $r } sub f (@n) { my $r = g( \@n, 0 ); $r->[0] = "z"; my $q = g( \@n, 1 ); $q->[1] = "y"; "@n|@$q" } print f( 1, 2, 3 ), f("q"), "\n";
sub g ($r) { sub { push @$r, "c"; "@$r" } } sub f (@n) { my $c = g( \@n ); $c->(); push @n, "p"; $c->() . "/@n" } print f( 1, 2 ), f(3), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my $c = @y > 2; my @l = (5); w($_) for ( grep { $_ ne "x" } @y ), @l; "@l;" } print f("a", "x", "b"), f(1), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my $c = @y > 2; my @l = (5); for my $e ( ( grep { $_ ne "x" } @y ), @l ) { w($e) } "@l;" } print f("a", "x", "b"), f(1), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my $c = @y > 2; my @l = (5); for my $e ( $c ? ( grep { $_ ne "x" } @y ) : @l ) { $e .= "z" } "@l;" } print f("a", "x", "b"), f(1), "\n";
sub w { $_[0] .= "w" } my @s; for ( map { w($_); $_ } split /,/, "a,b" ) { push @s, $_ } print "@s\n";
sub u { join "|", @_ } sub mk ($c, $n, @r) { "$c$n@r" } print u( map { /\AObject (.+)\z/ ? mk( "o", split / /, $1 ) : mk( "n", $_ ) } split /\|/, "Object A B|Int" ), "\n";
my %h = ( a => 1, b => 2 ); my @g = sort map { $_ += 5; $_ } values %h; print "@g|$h{a}$h{b}\n";
my %h = ( a => 3, b => 4 ); my ($x) = grep { defined } map { $_ > 3 ? $_ : undef } values %h; print "$x\n"; $_->[0]++ for grep { ref } values %{ $h{l} = { q => [1] } }; print $h{l}{q}[0], "\n";
sub w { $_[0] .= "w" } my $u = "a"; w($u); my %h = (b => 1, a => 2); w(sort keys %h); w(split /,/, "a,b"); sub j { $_[0] .= "!"; "@_" } print j(sort keys %h), j(reverse split /,/, "a,b"), join(",", sort keys %h), "\n";
