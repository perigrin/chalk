# ABOUTME: Chalk::Target::LLVM::Choices: T2's first pass. A `?:`, `&&`, `||` or `//` with an arm perl may not run is a value
# ABOUTME: on the wire (Perl, a target too, has them); LLVM has only branches, so T2 makes it one before it builds.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM::Schedule;

# A choice whose arms are only values (`$c ? 1 : $d`) stays one: made whole, it
# is a select. One needs a branch where an arm WORKS: reads through a
# reference, which may die, or rests on what B::SoN made on one way of a
# branch (a call, a store). There B::SoN's branch is the choice's own.
class Chalk::Target::LLVM::Choices {
    field $nodes :param;
    # which calls take their arguments' variables, not only their values
    field $takes_aliases :param = sub ($call) { 0 };
    field $factory = Chalk::IR::NodeFactory->new;
    field $s;

    # branched() -> the graph's nodes, each choice that works a branch. The
    # graph itself is changed. One at a time: each moves where others stand.
    method branched () {
        my @at = @$nodes;
        while (1) {
            $s = Chalk::Target::LLVM::Schedule->new( nodes => \@at );
            my ( $c, @new );
            for my $n ( grep { $_->_is_choice && !$_->is_pinned && $s->uses($_) && !$self->_names_a_variable($_) } @at ) {
                @new = $self->_to_branch($n) or next;
                $c = $n;
                last;
            }
            return @at unless $c;
            @at = ( ( grep { refaddr($_) != refaddr($c) } @at ), @new );
        }
    }

    # _names_a_variable($value) -> true where a use of it is of the variable it
    # picks (a store's target, a reference, an alias), which a merge, a value,
    # is not. Such a choice stays one.
    method _names_a_variable ($v) {
        for ( $s->uses($v) ) {
            my ( $u, $i ) = @$_;
            my $op = $u->operation;
            return 1 if $op eq 'Ref' || $op eq 'Lvalue' || $op eq 'Assign' && $i == 0;
            # (a grep hands on its items, a map copies)
            return 1 if $op eq 'ListAppend' && ( $u->collector // '' ) eq 'grep';
            if ( $op eq 'Call' ) { return 1 if $u->is_sub_call && $takes_aliases->($u); next }
            # (an element of the list it is in, as a loop's item is)
            return 1 if $op eq 'Subscript' && $i == 0 && $v->operation eq 'ArrayLiteral' && $self->_names_a_variable($u);
            if ( $op eq 'AliasList' ) {
                return 1 if $self->_names_a_variable($u) || grep { $_->[0]->operation ne 'Call' } $s->uses($u);
                next;
            }
            return 1 if ( $u->_is_choice || $op eq 'ArrayLiteral' && ( $u->stamp // '' ) ne 'ArrayRef' ) && $self->_names_a_variable($u);   # static type
        }
        return 0;
    }

    # _to_branch($choice) -> the nodes made for it; () where it is a value.
    method _to_branch ($c) {
        my $at  = $s->place($c) // return ();
        my @arm = $c->operation eq 'TernaryExpr' ? ( 1, 2 ) : (1);
        for my $i (@arm) {
            my ($way) = map { $s->way_to( $_, $at ) // () } $self->_made_in($c->inputs->[$i]);
            return $self->_merge( $c, $i, @$way ) if $way;
        }
        return $s->arm_works($c) ? $self->_split( $c, $at ) : ();
    }

    # _made_in($value) -> the points and merges $value rests on. Of a choice in
    # it, only its test: what its arms rest on is that choice's branch, and
    # once it is a merge, $value rests on the merge.
    method _made_in ($v) {
        my ( @p, %seen );
        my @todo = grep { blessed($_) } $v;
        while ( my $x = shift @todo ) {
            next if $seen{ refaddr($x) }++;
            if    ( $s->is_point($x) )         { push @p, $x }
            elsif ( $x->operation eq 'Phi' )   { push @p, $x->region }
            elsif ( $x->_is_choice )           { push @todo, $x->inputs->[0] }
            else                               { push @todo, grep { blessed($_) } $x->inputs->@*, $x->memory_operand }
        }
        return @p;
    }

    # _values($choice) -> its value where its test is true, and where false.
    method _values ($c) {
        my @in = $c->inputs->@*;
        return $c->operation eq 'TernaryExpr' ? @in[ 1, 2 ] : $c->operation eq 'And' ? @in[ 1, 0 ] : @in[ 0, 1 ];
    }

    # _merge($choice, $i, $proj, $region) -> the choice as a phi at $region,
    # its input $i brought by the ways through $proj, the other by the rest.
    method _merge ( $c, $i, $proj, $region ) {
        my $other = $c->operation eq 'TernaryExpr' ? 3 - $i : 0;
        my @in = map { $c->inputs->[ $s->dominates( $proj, $_ ) ? $i : $other ] } $region->inputs->@*;
        return $self->_phi( $c, $region, @in );
    }

    # _split($choice, $at) -> a branch after point $at, and the choice its merge.
    method _split ( $c, $at ) {
        my ( $yes, $no ) = $self->_values($c);
        my $test = $c->inputs->[0];
        my @new;
        push @new, $test = $factory->make( 'Defined', inputs => [$test] ) if $c->operation eq 'DefinedOr';
        my @after = $at->operation eq 'If' ? $at : grep { $self->_follows( $_, $at ) } $at->consumers->@*;
        my $from  = $at->operation eq 'If' ? $at->control_in : $at;
        my $if    = $factory->make_cfg( 'If', inputs => [ $from, $test ] );
        my @way   = map { $factory->make_cfg( 'Proj', inputs => [$if], index => $_ ) } 0, 1;
        my $r     = $factory->make_cfg( 'Region', inputs => [@way] );
        $if->set_region($r);
        $self->_go_through( $_, $from, $r ) for @after;
        return ( @new, $if, @way, $r, $self->_phi( $c, $r, $yes, $no ) );
    }

    # _follows($node, $point) -> true where $node is next on the control chain.
    method _follows ( $n, $p ) {
        return 0 if !blessed($n) || $n->operation =~ /\A(?:Exc|Proj|Phi)\z/ || !$s->is_point($n);
        return ( grep { blessed($_) && refaddr($_) == refaddr($p) } $n->operation =~ /\A(?:Region|Loop)\z/ ? $n->inputs->@* : $n->control_in ) ? 1 : 0;
    }

    method _go_through ( $n, $from, $to ) {
        return $n->set_control_in($to) unless $n->operation =~ /\A(?:Region|Loop)\z/;
        $self->_store_input( $n, $_, $to ) for grep { blessed( $n->inputs->[$_] ) && refaddr( $n->inputs->[$_] ) == refaddr($from) } 0 .. $n->inputs->$#*;
    }

    method _phi ( $c, $region, @in ) {
        my $phi = $factory->make( 'Phi', region => $region, values => [@in] );
        $phi->set_stamp( $c->stamp );
        $self->_store_input( $_->[0], $_->[1], $phi ) for $s->uses($c);
        $_->remove_consumer($c) for grep { blessed($_) } $c->inputs->@*;
        return $phi;
    }

    method _store_input ( $n, $i, $to ) {
        my $old = $n->inputs->[$i];
        $n->inputs->[$i] = $to;
        $to->add_consumer($n);
        $old->remove_consumer($n) unless grep { blessed($_) && refaddr($_) == refaddr($old) } $n->inputs->@*;
    }
}
