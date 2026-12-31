# ABOUTME: Chalk::IR::Transform::Coercions: an operand that an operator needs as another type is converted by a node of
# ABOUTME: its own, and a conversion says what it converts from. It runs when each value has its type (Analysis::Flow).
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::Grammar::Perl::TypeLibrary ();
use Chalk::IR::Analysis::Calls;
use Chalk::IR::NodeFactory;
use Chalk::IR::Value;
use Chalk::MOP::Type;

class Chalk::IR::Transform::Coercions {
    # (what an operator needs of an operand is TypeLibrary's to say; print is a statement, in none of its tables)
    my %NEEDS = ( Print => 'Str' );

    # WHICH CONVERSIONS THERE ARE is a fact about perl, not about what a target can lower.
    # It is no question of subtypes: an Int is converted to a Str, and a Boolean is, that is none. Any one value has a
    # truth, and is read as text or as a number.
    my %TO = map { ( $_ => true ) } qw(Int Num Str Boolean);

    # exists_from($from, $to) -> does perl convert a value of the one type to the other?
    sub exists_from ( $class, $from, $to ) {
        my $type = Chalk::MOP::Type->named($from);
        return $TO{$to} && $from ne $to && !$type->is('None') && $type->is_subtype( Chalk::MOP::Type->named('Scalar') ) ? true : false;
    }

    # run(\%graphs, \@given) -> them. \@given: [ $call, $k, $type ], what a call converts for the sub that it runs.
    # B::SoN converts an operand whose type it knows; that of a call it cannot.
    # A value is converted to a type once, however many read it; but what may be an object by each that reads it, where
    # a class of the program does that itself: perl calls it each time.
    sub run ( $class, $graphs, $given = [] ) {
        my %given;
        for my $one ( $given->@* ) { push $given{ refaddr( $one->[0] ) }->@*, $one }
        my $calls = !!grep { my %of = $_->overloads; %of } map { my $mop = $_->mop; $mop ? $mop->classes : () } grep { defined } values $graphs->%*;
        for my $name ( sort keys $graphs->%* ) {
            my $graph = $graphs->{$name} // next;
            # (a node is named by its inputs' numbers, which are the graph's own: a factory for each)
            my $factory = Chalk::IR::NodeFactory->new;
            for my $node ( Chalk::IR::Analysis::Calls::_all_graph_nodes($graph) ) {
                my $inputs = $node->inputs // next;
                for my $i ( 0 .. $inputs->$#* ) { _convert( $factory, $node, $i, $calls ) if $inputs->[$i] isa Chalk::IR::Value }
                for my $one ( ( $given{ refaddr($node) } // [] )->@* ) {
                    my ( undef, $k, $to ) = $one->@*;
                    my $in  = $inputs->[$k];
                    my $new = $factory->make( 'Coerce', inputs => [$in], from_repr => $in->stamp->plain->name, to_repr => $to );
                    $new->set_stamp( Chalk::MOP::Type->named($to) );
                    _give( $node, $k, $in, $new );
                }
            }
        }
        return $graphs;
    }

    # _needed($op, $i) -> the type that its operand $i must have, or undef where any will do.
    sub _needed ( $op, $i ) {
        return $NEEDS{$op} // Chalk::Grammar::Perl::TypeLibrary::operand_repr_for_ir_op( $op, $i );
    }

    sub _may_be_object ($type) {
        my $object = Chalk::MOP::Type->named('BlessedRef');
        return $object->is_subtype($type) || $type->is_subtype($object);
    }

    # _convert($factory, $node, $i, $calls): its operand $i is of the type needed there, or is converted to it from what it is.
    sub _convert ( $factory, $node, $i, $calls ) {
        my $in     = $node->inputs->[$i];
        my $op     = $node->operation;
        my $needed = _needed( $op, $i ) // ( $node isa Chalk::IR::Node::BinOp ? Chalk::Grammar::Perl::TypeLibrary::reads_as( $node->op_str, 'infix' ) : undef );
        my $is_one = $in->operation eq 'Coerce';
        # (one to bytes is work of its own, whatever it is given)
        return if $is_one && $in->to_bytes;
        my $of   = $is_one ? $in->inputs->[0] : $in;
        my $to   = $is_one ? $in->to_repr : $needed;
        return if !defined $to;
        my $type = $of isa Chalk::IR::Node ? $of->stamp : undef;
        return if !$type || $type->is('Unknown');
        my $from = $type->plain->name;
        my $each = $calls && _may_be_object($type);
        if ($is_one) {
            # (it converts nothing; but where nothing is asked for it is the program's own copy: `f("$x")` passes no $x)
            return defined $needed ? _give( $node, $i, $in, $of ) : undef if $type->is($to) || $to eq 'Num' && $type->is('Int');
            return if $in->from_repr eq $from && !( $each && $in->consumers->@* > 1 );
        }
        else {
            # (a Print's handle is where it prints, not what)
            return if !$i && $op eq 'Print' && $node->has_filehandle;
            return if $type->is($needed) || $needed eq 'Num' && $type->is('Int') || Chalk::Grammar::Perl::TypeLibrary::accepts_operand_repr( $op, $from );
            # AN ARRAY OR A HASH IS CONVERTED TO NOTHING: one where a single value is needed is the target's to report.
            return if !__PACKAGE__->exists_from( $from, $needed );
        }
        my $make = $each ? 'make_unique' : 'make';
        my $new  = $factory->$make( 'Coerce', inputs => [$of], from_repr => $from, to_repr => $to );
        $new->set_stamp( Chalk::MOP::Type->named($to) );
        return _give( $node, $i, $in, $new );
    }

    # _give($node, $i, $was, $now): $node reads $now as its operand $i, no more $was.
    sub _give ( $node, $i, $was, $now ) {
        $node->inputs->[$i] = $now;
        $now->add_consumer($node);
        return if $was->operation ne 'Coerce' || grep { blessed($_) && refaddr($_) == refaddr($was) } $node->inputs->@*;
        $was->remove_consumer($node);
        # (one that nothing reads any more reads nothing itself)
        $was->inputs->[0]->remove_consumer($was) if !$was->consumers->@*;
        return;
    }
}
