# ABOUTME: `$x // f()` in a list is $x, or every item f returns: assigned, among other items, and as a method's arguments (T2).
# ABOUTME: Each program is run by perl and by T2, and its output compared.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

my $CLASS = q~class T { sub two ( $c, $n ) { return $n ? ( 7, 8 ) : () } } class N { field $s :reader = undef; field @g; method set_s ($v) { $s = $v; return } method set (@x) { @g = @x; return } method g { return @g } ~;
for my $case (
    [ 'assigned',          'sub h ($c, $n) { my @l = $c // two($n); return "@l" }' ],
    [ 'a list assigned later', 'sub h ($c, $n) { my @l; @l = $c // two($n); return "@l" }' ],
    [ 'among other items', 'sub h ($c, $n) { my @l = ( 1, $c // two($n), 2 ); return "@l" }' ],
    [ 'a call\'s arguments', 'sub j (@x) { return "@x" } sub h ($c, $n) { return j( $c // two($n) ) }' ],
    [ 'joined',            'sub h ($c, $n) { return join "-", $c // two($n), "e" }' ],
    [ 'an array of it returned', 'sub k ($c, $n) { my @l = $c // two($n); return ( 1, @l ) } sub h ($c, $n) { my @k = k( $c, $n ); return "@k" }' ],
    [ 'one scalar', 'sub h ($c, $n) { my $x = $c // two($n); return $x // "u" }' ],
    [ 'a chain',           'sub h ($c, $n) { my @l = $c // undef // two($n); return "@l" }' ],
) {
    my ( $name, $sub ) = @$case;
    my ( $fh, $file ) = Chalk::Test::Temp->file('.pl');
    print $fh 'use v5.42; sub two ($n) { return $n ? ( 7, 8 ) : () } ', $sub, ' print join( "|", h( 5, 1 ), h( undef, 1 ), h( undef, 0 ) ), "\n";', "\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($file);
    is $r->{verdict}, 'SAME', $name or diag $r->{why};
}
my ( $fh, $file ) = Chalk::Test::Temp->file('.pl');
print $fh 'use v5.42; use experimental "class"; ', $CLASS, ' method h ($c, $n) { my $p = N->new; $p->set( $c->s // T->two($n) ); return $p } }',
    ' my $a1 = N->new; my $b1 = N->new; $b1->set_s( 5 ); print "[", join( ",", $a1->h( $_, 1 )->g ), "|", join( ",", $a1->h( $_, 0 )->g ), "]\n" for $a1, $b1;', "\n";
close $fh;
my $r = Chalk::CodeGen::Harness::TapDiff->compare($file);
is $r->{verdict}, 'SAME', 'a method\'s arguments, of two methods' or diag $r->{why};
done_testing;
