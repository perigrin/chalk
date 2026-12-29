# ABOUTME: Chalk::IR::Analysis::Ranges gives each integer value the interval it is in, on its own: it
# ABOUTME: loads no type inference, and type inference has no part of it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::Analysis::Ranges;
use Chalk::IR::NodeFactory;
use Chalk::MOP::Type;

ok( Chalk::IR::Analysis::Ranges->isa('Chalk::IR::Analysis'), 'an analysis' );
ok( !$INC{'Chalk/IR/Analysis/Types.pm'}, 'it loads no type inference' );
is_deeply( Chalk::IR::Analysis::Ranges->run( {} ), {}, 'it runs on no graphs' );

my $f    = Chalk::IR::NodeFactory->new;
my $int  = Chalk::MOP::Type->named('Int');
my $node = sub ( $kind, %with ) { my $n = $f->make( $kind, %with ); $n->set_stamp($int); $n };
my $c    = sub ($v) { $node->( 'Constant', value => $v, const_type => 'integer' ) };
my $sum  = $node->( 'Add', inputs => [ $c->(40), $c->(2) ] );
my $big  = $node->( 'Add', inputs => [ $c->('9223372036854775807'), $c->(1) ] );
my $pair = $node->( 'Add', inputs => [ $sum, $big ] );
my $ret  = $f->make( 'Return', inputs => [ $pair, $f->make('Start') ] );
Chalk::IR::Analysis::Ranges::integer_intervals($ret);
is_deeply( [ Chalk::IR::Analysis::Ranges::int_interval($sum) ], [ 42, 42 ], '40 + 2 is 42' );
ok( Chalk::IR::Analysis::Ranges::int_is_iv($sum), '... which an IV holds' );
ok( !Chalk::IR::Analysis::Ranges::int_is_iv($big), 'one past the largest IV is not proven one' );
ok( Chalk::IR::Analysis::Ranges::decimal_is_iv('-9223372036854775808'), 'the smallest IV, by its digits' );
ok( !Chalk::IR::Analysis::Ranges::decimal_is_iv('9223372036854775808'),  'and one past the largest' );

require Chalk::IR::Analysis::Types;
is( join( ' ', grep { Chalk::IR::Analysis::Types->can($_) } qw(integer_intervals int_interval int_is_iv int_within decimal_is_iv) ),
    '', 'type inference has none of it' );

done_testing;
