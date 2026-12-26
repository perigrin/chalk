# ABOUTME: A node's stamp is a Chalk::MOP::Type, or undef: set_stamp takes nothing else,
# ABOUTME: and a node with no type can still be asked for it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::IR::NodeFactory;

my $node = Chalk::IR::NodeFactory->new->make( 'Constant', const_type => 'integer', value => 1 );
my $INT  = Chalk::MOP::Type->named('Int');

ok( !$node->stamp_is('Int'), 'no type: not an Int' );
ok( $node->is_untyped, 'no type: untyped' );
is( $node->stamp_name, '', 'no type: no name' );

eval { $node->set_stamp('Int') };
like( $@, qr/\Aa stamp is a Chalk::MOP::Type, not 'Int'/, "a type's name is no type" );
is( $node->stamp, undef, '... and nothing was set' );

$node->set_stamp($INT);
ok( $node->stamp == $INT, 'the one Int' );
ok( $node->stamp_is('Int') && $node->stamp_is(qw(Str Int)), 'is it one of these' );
ok( !$node->stamp_is('Num'), 'an Int is below Num, and is not the type Num' );
ok( !$node->is_untyped, 'typed' );

$node->set_stamp( Chalk::MOP::Type->named('Unknown') );
ok( $node->is_untyped, 'Unknown says nothing' );
$node->set_stamp(undef);
is( $node->stamp, undef, 'and the type can be taken away' );

done_testing;
