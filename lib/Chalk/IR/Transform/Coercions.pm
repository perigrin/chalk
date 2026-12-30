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
    # It is no question of subtypes: an Int is converted to a Str, and a Boolean is, that is none. What may be one of
    # several kinds has a truth, and as text or a number is read by what it holds as the program runs.
    my %COERCIBLE = (
        Int     => { Num => 1, Str => 1, Boolean => 1 },
        Num     => { Int => 1, Str => 1, Boolean => 1 },
        Str     => { Num => 1, Int => 1, Boolean => 1 },
        Boolean => { Int => 1, Num => 1, Str => 1 },
        Undef   => { Int => 1, Num => 1, Str => 1, Boolean => 1 },
        Scalar  => { Boolean => 1 },
    );

    # exists_from($from, $to) -> does perl convert a value of the one type to the other?
    sub exists_from ( $class, $from, $to ) { return $COERCIBLE{$from} && $COERCIBLE{$from}{$to} ? true : false }

    # run(\%graphs) -> them. B::SoN converts an operand whose type it knows; that of a call it cannot.
    sub run ( $class, $graphs ) {
        for my $name ( sort keys $graphs->%* ) {
            my $graph = $graphs->{$name} // next;
            # (a node is named by its inputs' numbers, which are the graph's own: a factory for each)
            my $factory = Chalk::IR::NodeFactory->new;
            for my $node ( Chalk::IR::Analysis::Calls::_all_graph_nodes($graph) ) {
                my $inputs = $node->inputs // next;
                for my $i ( 0 .. $inputs->$#* ) { _convert( $factory, $node, $i ) if $inputs->[$i] isa Chalk::IR::Value }
            }
        }
        return $graphs;
    }

    # _needed($op, $i) -> the type that its operand $i must have, or undef where any will do.
    sub _needed ( $op, $i ) {
        return $NEEDS{$op} // Chalk::Grammar::Perl::TypeLibrary::operand_repr_for_ir_op( $op, $i );
    }

    # _convert($factory, $node, $i): its operand $i is of the type needed there, or is converted to it from what it is.
    sub _convert ( $factory, $node, $i ) {
        my $in     = $node->inputs->[$i];
        my $op     = $node->operation;
        my $needed = _needed( $op, $i );
        my $is_one = $in->operation eq 'Coerce';
        # (one to bytes is work of its own, whatever it is given)
        return if $is_one && $in->to_bytes;
        my $of   = $is_one ? $in->inputs->[0] : $in;
        my $to   = $is_one ? $in->to_repr : $needed;
        return if !defined $to;
        my $type = $of isa Chalk::IR::Node ? $of->stamp : undef;
        return if !$type || $type->is('Unknown');
        my $from = $type->plain->name;
        if ($is_one) {
            # (it converts nothing, or to a wider type that nothing here asks for)
            my $does_nothing = $type->is($to) || !defined $needed && $type->is_subtype( Chalk::MOP::Type->named($to) );
            return _give( $node, $i, $in, $of ) if $does_nothing;
            return if $in->from_repr eq $from;
        }
        else {
            # (a Print's handle is where it prints, not what)
            return if !$i && $op eq 'Print' && $node->has_filehandle;
            return if $type->is($needed) || Chalk::Grammar::Perl::TypeLibrary::accepts_operand_repr( $op, $from );
            # AN ARRAY OR A HASH IS CONVERTED TO NOTHING: one where a single value is needed is the target's to report.
            return if !__PACKAGE__->exists_from( $from, $needed );
        }
        my $new = $factory->make( 'Coerce', inputs => [$of], from_repr => $from, to_repr => $to, ( $is_one ? ( wire_from => $in->wire_from // $in->from_repr ) : () ) );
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
