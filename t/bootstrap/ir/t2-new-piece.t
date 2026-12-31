# ABOUTME: Chalk::Target::LLVM::Piece: what a lowering returns -- its LLVM nodes in order, the one that
# ABOUTME: is its value, and the string constants it needs a number for -- and how two are joined.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Target::LLVM::Node;
use Chalk::Target::LLVM::Piece;

sub const ($value) { Chalk::Target::LLVM::Node::_n( op => 'Const', type => 'i64', attr => { value => $value } ) }

my ( $a1, $a2 ) = ( const(1), const(2) );
my $one  = Chalk::Target::LLVM::Piece->new( nodes => [$a1], result => $a1 );
my $two  = Chalk::Target::LLVM::Piece->new( nodes => [$a2], result => $a2, strings => [ [ $a2, 'x', false ] ] );
my $both = $one->then($two);
is_deeply [ map { refaddr $_ } $both->nodes->@* ], [ refaddr $a1, refaddr $a2 ], 'nodes in order';
is refaddr( $both->result ), refaddr($a2), "the second's result";
is scalar $both->strings->@*, 1, 'strings kept';
is scalar $one->nodes->@*, 1, 'the first is not changed';
is scalar Chalk::Target::LLVM::Piece->new( result => $a1 )->nodes->@*, 0, 'a value already made: no nodes';

done_testing;
