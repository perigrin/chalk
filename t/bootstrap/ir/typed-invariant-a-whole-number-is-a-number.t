# ABOUTME: An Int is a Num with nothing converted: an operator on numbers takes one as it is. No other type is another
# ABOUTME: that way: an Int is no Str without a conversion, and what a fraction goes into is no Int.
use 5.42.0;
use lib 't/lib';
use Test::More;
use Chalk::IR::Graph::TypedInvariant ();
use Chalk::IR::Loader;
use Chalk::IR::NodeFactory;
use Chalk::MOP::Type;
use Chalk::Test::FlowCase qw(wire_of);

sub wrong ($nodes) { return map { $_->{message} } Chalk::IR::Graph::TypedInvariant->check_nodes($nodes)->{violations}->@* }

for my $program ( 'my $x = 3; my $y = 4; print $x / $y;', 'my $x = 3; print $x + 4;', 'my $i = 0; ++$i; print $i;' ) {
    my $graphs = Chalk::IR::Loader->load( wire_of($program) );
    is_deeply [ wrong( [ $graphs->{'main::__PROGRAM__'}->nodes->@* ] ) ], [], $program;
}

# of($op, $type, @operands) -> the operator, of that type, on constants of these.
sub of ( $op, $type, @operands ) {
    my $factory = Chalk::IR::NodeFactory->new;
    my $n       = 0;
    my @in      = map { my $c = $factory->make( 'Constant', const_type => 'string', value => $n++ ); $c->set_stamp( Chalk::MOP::Type->named($_) ); $c } @operands;
    my $node    = $factory->make( $op, inputs => \@in );
    $node->set_stamp( Chalk::MOP::Type->named($type) );
    return [ @in, $node ];
}
is_deeply [ wrong( of( 'Add', 'Num', 'Int', 'Num' ) ) ], [], 'a whole number and a fraction';
is scalar( wrong( of( 'Add',    'Int', 'Int', 'Num' ) ) ), 1, 'a sum with a fraction is no Int';
is scalar( wrong( of( 'Concat', 'Str', 'Int', 'Str' ) ) ), 1, 'an Int is no text';
is scalar( wrong( of( 'Divide', 'Num', 'Str', 'Num' ) ) ), 1, 'text is no number';
done_testing;
