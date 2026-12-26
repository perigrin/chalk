# ABOUTME: The loader gives a node the type its wire names, whichever of the lattice's it is
# ABOUTME: (Unknown too), and refuses a wire naming a type there is not.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::Grammar::Perl::TypeLibrary;
use Chalk::IR::Loader;

sub loads_as ($stamp) {
    my ($graphs) = Chalk::IR::Loader->load( {
        version => 2, writer => 'chalk',
        methods => { 'main::probe' => {
            name  => 'main::probe', start => 0, returns => [2],
            nodes => [
                { id => 0, op => 'Start',    inputs => [] },
                { id => 1, op => 'Constant', inputs => [], fields => { const_type => 'integer', value => 1 }, stamp => $stamp },
                { id => 2, op => 'Return',   inputs => [ 0, 1 ] },
            ],
        } },
    } );
    my ($const) = grep { $_->operation eq 'Constant' } $graphs->{'main::probe'}->nodes->@*;
    return $const->stamp;
}

my @names = sort keys Chalk::Grammar::Perl::TypeLibrary::lattice_parents()->%*;
is( join( ' ', grep { loads_as($_) != Chalk::MOP::Type->named($_) } @names, 'Unknown', 'Maybe[Int]' ), '', 'each type is carried' );

for my $no (qw(Slot int Maybe[Scalar])) {
    ok( !eval { loads_as($no); 1 }, "$no: refused" );
    like( $@, qr/\AUnknown type: \Q$no\E$/m, '... by its name' );
}

done_testing;
