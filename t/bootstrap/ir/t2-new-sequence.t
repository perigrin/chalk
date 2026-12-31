# ABOUTME: Chalk::Target::LLVM::Sequence: the LLVM nodes a family writes for one T1 node, in the order it
# ABOUTME: writes them, other pieces among them, with the string constants they need a number for.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Target::LLVM::Node;
use Chalk::Target::LLVM::Sequence;

sub ids (@nodes) { return [ map { refaddr $_ } @nodes ] }

my $other = Chalk::Target::LLVM::Sequence->new;
my $two   = $other->add( op => 'ConstStr', type => '%Str', attr => { value => 'x' } );
is refaddr( $other->string( $two, 'id', 'x' ) ), refaddr($two), 'string gives the node back';

my $sequence = Chalk::Target::LLVM::Sequence->new;
my $one      = $sequence->add( op => 'Const', type => 'i64', attr => { value => 1 } );
is $one->op, 'Const', 'add gives the node it made';
is refaddr( $sequence->take( $other->piece($two) ) ), refaddr($two), "take gives the piece's value";
my $three = $sequence->add( op => 'Const', type => 'i64', attr => { value => 3 } );
my $piece = $sequence->piece($three);
is_deeply ids( $piece->nodes->@* ), ids( $one, $two, $three ), 'the nodes in the order they were written';
is refaddr( $piece->result ), refaddr($three), 'its value';
is_deeply [ map { [ refaddr( $_->[0] ), $_->@[ 1 .. 3 ] ] } $piece->strings->@* ], [ [ refaddr($two), 'id', 'x', false ] ], "the taken piece's string";

# A GLOBAL: no two names have one symbol.
my $symbols = Chalk::Target::LLVM::Sequence->new;
is $symbols->global('a::b_c'), '@g_a_3A_3Ab__c', 'the symbol of $a::b_c';
is $symbols->global('a_b::c'), '@g_a__b_3A_3Ac', '... and of $a_b::c';
my $holder = Chalk::Target::LLVM::Sequence->new;
$holder->take( $symbols->piece );
is_deeply [ map { $_->[0] } $holder->piece->globals->@* ], [ 'a::b_c', 'a_b::c' ], "a taken piece's globals";

# A NODE WITH TWO NUMBERS: a message and a package's name.
my $deref = $sequence->add( op => 'SDeref', type => '%Slot', attr => { msg => 'm', pk => 'main', strict => 1 } );
$sequence->string( $deref, 'id', 'm' );
$sequence->string( $deref, 'pkid', 'main', true );
my $later = $sequence->piece;
is_deeply [ map { [ $_->@[ 1 .. 3 ] ] } $later->strings->@* ], [ [ 'id', 'x', false ], [ 'id', 'm', false ], [ 'pkid', 'main', true ] ], 'two strings of one node';
is $later->result, undef, 'a piece need have no value';
is scalar $piece->nodes->@*,   3, 'a piece already given does not change';
is scalar $piece->strings->@*, 1, '... nor its strings';
$deref->set_string_id( id => 4 );
$deref->set_string_id( pkid => 5 );
is_deeply [ $deref->attr->@{qw(id pkid)} ], [ 4, 5 ], 'each number to its attribute';

done_testing;
