# ABOUTME: A graph's list of its nodes is kept until an edge moves or a member comes or goes: asked again after
# ABOUTME: each way an edge moves, it is the list as the edges then are, and a caller's change to it is its own.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::Graph;
use Chalk::IR::Node;
use Chalk::IR::NodeFactory;

my $factory = Chalk::IR::NodeFactory->new;
my $int = sub ($v) { $factory->make( 'Constant', const_type => 'integer', value => "$v" ) };
my $graph = Chalk::IR::Graph->new;
my $add = $factory->make( 'Add', inputs => [ $int->(1), $int->(2) ] );
$graph->merge($add);
my $values = sub { join ' ', sort map { $_->operation eq 'Constant' ? $_->value : $_->operation } $graph->nodes->@* };

is( $values->(), '1 2 Add', 'the nodes a graph reaches' );
is( $values->(), '1 2 Add', 'asked twice' );

my $list = $graph->nodes;
push $list->@*, $int->(99);
is( $values->(), '1 2 Add', "a caller's push on the list it was given is not the graph's" );

$graph->merge( $int->(3) );
is( $values->(), '1 2 3 Add', 'a node merged' );
$graph->unmerge( $int->(3) );
is( $values->(), '1 2 Add', 'and taken out' );

$add->set_mem_in( $int->(4) );
is( $values->(), '1 2 4 Add', 'a memory edge set' );
$add->set_mem_in(undef);
is( $values->(), '1 2 Add', 'and cleared' );

my $five = $int->(5);
is( $values->(), '1 2 Add', 'a node made and not joined to it' );
$add->inputs->[1] = $five;
$five->add_consumer($add);
is( $values->(), '1 5 Add', 'an input stored straight into its place, its new reader noted' );

done_testing;
