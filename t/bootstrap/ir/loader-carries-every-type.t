# ABOUTME: The loader gives a node the very type its wire holds, whichever of the lattice's it is
# ABOUTME: (Unknown too), and refuses a wire that holds a name in its place.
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
is( join( ' ', grep { loads_as( Chalk::MOP::Type->named($_) ) != Chalk::MOP::Type->named($_) } @names, 'Unknown', 'Maybe[Int]' ), '', 'each type is carried' );

ok( !eval { loads_as('Int'); 1 }, 'a name is no type: refused' );

done_testing;
