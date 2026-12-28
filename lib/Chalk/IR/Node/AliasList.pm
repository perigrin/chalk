# ABOUTME: An array's element scalars, taken where it stands (B::SoN): the list a map or grep walks.
# ABOUTME: Its elements are the array's own cells, so a store through one is seen; a shift moves none.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::IR::Value;
class Chalk::IR::Node::AliasList :isa(Chalk::IR::Value) {
    method operation() { 'AliasList' }

    # is_of_new_scalars -> true for a list of scalars its call made, which no
    # other holds: keys', split's, what a sub returned (perl copies it), or those sorted
    # or reversed (sort and reverse hand on their operands' own), what splice took
    # out of an array other than @_ (its elements are the caller's); a list written
    # out of such.
    method is_of_new_scalars() { return _makes_its_scalars( $self->inputs->[0] ) }
    sub _makes_its_scalars ($c) {
        return 0 unless blessed($c);
        return $c->inputs->@* && !grep( { !_makes_its_scalars($_) } $c->inputs->@* ) ? 1 : 0
            if $c->operation =~ /\A(?:AliasList|ArrayLiteral)\z/ && !( $c->can('symbol') && defined $c->symbol );
        return 0 unless $c->operation eq 'Call';
        # (an `:lvalue` sub hands on its own)
        return 1 if $c->is_sub_call && !( $c->can('target') && blessed( $c->target ) && $c->target->can('lvalue') && $c->target->lvalue );
        return 1 if ( $c->lists_a_hash // '' ) eq 'keys' || $c->splits_a_string;
        return 1 if $c->is_builtin && ( $c->builtin_kind // '' ) eq 'spliced' && blessed( $c->inputs->[0] ) && $c->inputs->[0]->operation ne 'ArgsSource';
        return 0 unless $c->reorders_list;
        my @of = grep { blessed($_) && $_->operation ne 'AnonSub' } $c->inputs->@*;   # (a sort's block, no item)
        return @of && !grep( { !_makes_its_scalars($_) } @of ) ? 1 : 0;
    }
}
