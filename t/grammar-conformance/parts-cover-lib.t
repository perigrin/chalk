# ABOUTME: The grammar-conformance parts split lib/'s .pm files so that every file is in
# ABOUTME: exactly one part, and the parts are near equal in bytes (they run in parallel).
use 5.42.0;
use lib 't/lib';
use Test::Chalk;
use Chalk::Test::ConformanceParts qw(lib_pm_files part_files);

my @all = lib_pm_files();
ok( scalar(@all) > 100, 'lib/ has its .pm files (' . scalar(@all) . ')' );

my $PARTS = 4;
my ( %seen, @bytes );
for my $part ( 1 .. $PARTS ) {
    my @mine = part_files( $part, $PARTS );
    $seen{$_}++ for @mine;
    my $b = 0;
    $b += -s $_ for @mine;
    push @bytes, $b;
}
is_deeply( [ sort keys %seen ], [ sort @all ], 'every file is in a part' );
is( scalar( grep { $_ != 1 } values %seen ), 0, 'and in one part only' );
my ( $min, $max ) = ( sort { $a <=> $b } @bytes )[ 0, -1 ];
ok( $max <= $min * 1.1, "the parts are near equal in bytes (@bytes)" );

done_testing();
