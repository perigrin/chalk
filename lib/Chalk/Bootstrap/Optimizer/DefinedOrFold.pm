# ABOUTME: Folds a DefinedOr whose LHS element read is statically decided.
# ABOUTME: The proof is the read's finished type, so the merge never reaches lowering.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Bootstrap::Optimizer::Pass;
use Chalk::IR::Graph;
use Chalk::MOP::Type;

# `$a[9] // 42` over an array of three elements is always 42: the read's type
# is Undef. `$a[1] // 42` is always the element: its type has no undef in it.
# The types are the flow analysis's (Chalk::IR::Analysis::Flow), which knows
# the stores into the array too. A read that may be undef is left alone.
#
# WHY FOLD RATHER THAN LOWER IT. An unfolded merge puts a %Slot arm and an i64
# arm into one phi, and LLVM has no union type: lowering must box one arm.
class Chalk::Bootstrap::Optimizer::DefinedOrFold
    :isa(Chalk::Bootstrap::Optimizer::Pass) {

    method name()  { return 'DefinedOrFold' }
    method scope() { return 'graph' }

    # run($graph, $factory) -> $graph
    #
    # $factory is accepted for signature parity with the other graph-scoped
    # passes (DCE takes one); this pass mints no nodes, so it goes unused. The
    # dead arm is left for DCE to sweep rather than unlinked here -- one pass,
    # one job.
    method run($graph, $factory = undef) {
        die "run() requires a Chalk::IR::Graph"
            unless defined $graph && blessed($graph) && $graph isa Chalk::IR::Graph;

        my @nodes = $graph->nodes->@*;
        for my $node (@nodes) {
            next unless blessed($node) && $node->can('inputs');
            my $inputs = $node->inputs or next;

            for my $i (0 .. $inputs->$#*) {
                my $dor = $inputs->[$i];
                next unless blessed($dor) && $dor->can('operation')
                         && $dor->operation eq 'DefinedOr';

                my $folded = $self->_fold($dor) // next;
                $dor->remove_consumer($node);
                $folded->add_consumer($node);
                $inputs->[$i] = $folded;
            }
        }

        return $graph;
    }

    # _fold($dor) -> the surviving arm, or undef when nothing is provable.
    method _fold($dor) {
        my ($lhs, $rhs) = ($dor->inputs // [])->@*;
        return undef unless blessed($lhs) && blessed($rhs) && $lhs->operation eq 'Subscript';
        my $type = $lhs->stamp // return undef;
        return $rhs if $type->is('Undef');
        # (None is a read that is never reached: nothing to decide)
        return undef if $type->is('None') || !$type->is_subtype( Chalk::MOP::Type->named('Scalar') );
        return Chalk::MOP::Type->named('Undef')->is_subtype($type) ? undef : $lhs;
    }
}
