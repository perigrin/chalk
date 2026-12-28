# ABOUTME: What was read of a variable before a list assign to it is its value then: a swap, a copy kept past the
# ABOUTME: assign, in a loop's body where the list is made at run time.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; no warnings; our \$n = 0 + ( \$ENV{T2_N} // 120 );\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}\nperl: $r->{perl}{out}";
}

my $L = 'my @l = map { "$_$_" } "a", "b"; my @m = map { "$_$_" } "c", "d"; for my $i (1 .. 3) { ';
same 'a swap'             => $L . 'my ( $u, $v ) = @l; ( $u, $v ) = ( $v, $u ); print "$u $v\n" }';
same 'a swap of a map'    => $L . 'my ( $u, $v ) = map { "$_$i" } "a", "b"; ( $u, $v ) = ( $v, $u ); print "$u $v\n" }';
same 'a copy kept'        => $L . 'my ( $u, $v ) = @l; my $k = $u; ( $u, $v ) = @m; print "$k $u $v\n" }';
same 'three in a row'     => $L . 'my ( $u, $v ) = @l; ( $u, $v ) = ( $v, "k$i" ); ( $u, $v ) = ( $v, $u ); print "$u $v\n" }';
same 'two copies'         => $L . 'my ( $u, $v ) = @l; my $k = $u; ( $u, $v ) = @m; my $j = $u; ( $u, $v ) = ( $k, $j ); print "$k $j $u $v\n" }';
same 'a swap in an arm'   => $L . 'my ( $u, $v ) = @l; ( $u, $v ) = ( $v, $u ) if $i > 1; print "$u $v\n" }';
same 'an assign in each arm' => $L . 'my ( $u, $v ) = @l; if ( $i > 1 ) { my $k = $u; ( $u, $v ) = @m; print "$k $u\n" } else { ( $u, $v ) = ( $v, $u ) } print "$u $v\n" }';
same 'one assign in each' => $L . 'my ( $u, $v ); if ( $i > 1 ) { ( $u, $v ) = @l; print "$u\n" } else { ( $u, $v ) = @m; print "$v\n" } }';
same 'read after'         => $L . 'my ( $u, $v ) = @l; print "$u\n"; ( $u, $v ) = @m; print "$u $v\n" }';
done_testing;
