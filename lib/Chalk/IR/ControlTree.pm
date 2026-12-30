# ABOUTME: Chalk::IR::ControlTree: which points of a graph every way to another passes (dominators). A point is a
# ABOUTME: control node: Start, an If, Proj, Region, Loop, Exc, Return or Unwind, and every node on the control chain.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class', 'recursion';

class Chalk::IR::ControlTree {
    field %idom;
    field %depth;

    method is_point ($n) { return $n->is_pinned || $n->operation =~ /\A(?:Start|If|Proj|Region|Loop|Exc|Return|Unwind)\z/ ? 1 : 0 }

    # idom($point) -> the point every way to it passes last; undef for Start.
    method idom ($p) {
        my $k = refaddr($p);
        return $idom{$k} if exists $idom{$k};
        my $op = $p->operation;
        my $d;
        # (a way in that died, an Unwind, is never taken)
        if ( $op eq 'Region' ) {
            my @way = grep { blessed($_) } $p->inputs->@*;
            my @live = grep { $_->operation ne 'Unwind' } @way;
            $d = $d ? $self->_meet( $d, $_ ) : $_ for @live ? @live : @way;
        }
        elsif ( $op =~ /\A(?:Loop|Proj|Exc)\z/ ) { $d = $p->inputs->[0] }
        elsif ( $op ne 'Start' ) { $d = $p->control_in }
        return $idom{$k} = $d;
    }

    method depth ($p) {
        my @up;
        while ( $p && !defined $depth{ refaddr($p) } ) { push @up, $p; $p = $self->idom($p) }
        my $d = $p ? $depth{ refaddr($p) } : -1;
        $depth{ refaddr($_) } = ++$d for reverse @up;
        return $d;
    }

    # _meet($p, $q) -> the deepest point above (or at) both.
    method _meet ( $p, $q ) {
        while ( refaddr($p) != refaddr($q) ) {
            ( $p, $q ) = ( $q, $p ) if $self->depth($p) < $self->depth($q);
            $p = $self->idom($p) // return $q;
        }
        return $p;
    }

    method dominates ( $p, $q ) { return refaddr( $self->_meet( $p, $q ) ) == refaddr($p) ? 1 : 0 }
}

1;
