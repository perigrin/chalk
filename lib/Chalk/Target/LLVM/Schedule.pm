# ABOUTME: Chalk::Target::LLVM::Schedule: where each floating node of one graph may stand (global code motion),
# ABOUTME: on the control tree its pinned nodes make. In shadow: it checks T2's order and lowers nothing yet.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class', 'recursion';

# A POINT is a control node: Start, an If, Proj, Region, Loop, Exc, Return or
# Unwind, and every node on the control chain. "At a point" is just after it.
# A floating node stands between its EARLY point, the deepest its operands
# reach, and its LATE one, the deepest above all its uses. A READ stands
# further where its memory version is the current one: up from its late point to
# the first where it is. That is the anti-dependence rule (a read before the
# stores that follow its version) said exactly, since every version is pinned
# or a phi.
class Chalk::Target::LLVM::Schedule {
    field $nodes :param;
    field %uses;       # refaddr -> [user, input index] of each value use
    field %mem_phi;    # refaddr of a Region or Loop -> its memory phi
    field %idom;
    field %depth;
    field %version;
    field %joins;      # refaddr of an If -> the Regions its ways meet at
    field %early;
    field %late;
    field %problem;    # refaddr -> [node, why]

    ADJUST {
        # THE WAY A DIE TAKES (an Exc of what may die, the restores after it, an
        # Unwind) is reached from no Return: a graph's component leaves it out.
        my %have = map { ( refaddr($_) => 1 ) } @$nodes;
        $nodes = [@$nodes];
        my @todo = @$nodes;
        while ( my $n = shift @todo ) {
            my $on = $n->operation eq 'Exc' || $n->operation eq 'Unwind' || !$have{ refaddr($n) };
            $have{ refaddr($n) } //= push @$nodes, $n;
            push @todo, grep { blessed($_) && !$have{ refaddr($_) } && ( $_->operation eq 'Exc' || $on && $self->is_point($_) ) } $n->consumers->@* if $self->is_point($n);
            push @todo, grep { blessed($_) && !$have{ refaddr($_) } } $n->inputs->@*, $n->memory_operand if $on;
        }
        for my $n (@$nodes) {
            if ( $n->operation eq 'Phi' && $n->memory ) { $mem_phi{ refaddr( $n->region ) } = $n; next }
            my $in = $n->inputs;
            if ( $n->operation eq 'Region' && ( my $d = $self->idom($n) ) ) { push $joins{ refaddr($d) }->@*, $n }
            for my $i ( $self->_first_value($n) .. $in->$#* ) { push $uses{ refaddr( $in->[$i] ) }->@*, [ $n, $i ] if blessed( $in->[$i] ) }
        }
    }

    # uses($n) -> [user, input index] of each use of $n's value.
    method uses ($n) { return ( $uses{ refaddr($n) } // [] )->@* }

    # _first_value($n) -> the index of $n's first input that is a value: past
    # the control ones of a merge, a branch or a projection.
    method _first_value ($n) {
        return $n->operation =~ /\A(?:Region|Loop)\z/ ? scalar $n->inputs->@* : $n->operation =~ /\A(?:If|Proj|Exc)\z/ ? 1 : 0;
    }

    method is_point ($n) { return $n->is_pinned || $n->operation =~ /\A(?:Start|If|Proj|Region|Loop|Exc|Return|Unwind)\z/ ? 1 : 0 }

    # idom($point) -> the point every way to it passes last; undef for Start.
    method idom ($p) {
        my $k = refaddr($p);
        return $idom{$k} if exists $idom{$k};
        my $op = $p->operation;
        my $d;
        if ( $op eq 'Region' ) { $d = $d ? $self->_meet( $d, $_ ) : $_ for grep { blessed($_) } $p->inputs->@* }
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

    # version($point) -> the memory version current just after it; undef for
    # the function's starting memory.
    method version ($p) {
        my @up;
        my $v;
        while ($p) {
            my $k = refaddr($p);
            if ( exists $version{$k} ) { $v = $version{$k}; last }
            push @up, $k;
            $v = $mem_phi{$k} // ( $p->is_pinned && $p->is_memory_version ? $p : undef );
            last if $v;
            $p = $self->idom($p);
        }
        $version{$_} = $v for @up;
        return $v;
    }

    # early($n) -> the deepest point an operand of $n, or its version, is at.
    # A CHOICE'S ARM MADE ON ONE WAY OF A BRANCH (`$x // g()`: B::SoN makes the
    # call there, and the choice a value too) is known, where the choice is used
    # past the branch, from where its ways meet.
    method early ($n) {
        return $n if $self->is_point($n);
        return $n->region if $n->operation eq 'Phi';
        my $k = refaddr($n);
        return $early{$k} if exists $early{$k};
        my $at = $self->place($n);
        my @in = ( $n->inputs->@*, $n->memory_operand );
        my $e;
        for my $i ( grep { blessed( $in[$_] ) } 0 .. $#in ) {
            my $p = $self->early( $in[$i] ) // next;
            $p = $self->_met( $p, $at ) if $i && $at && $n->_is_choice;
            my $m = $e ? $self->_meet( $e, $p ) : $p;
            if ( $e && refaddr($m) != refaddr($e) && refaddr($m) != refaddr($p) ) {
                $problem{$k} //= [ $n, 'its operands are on no one path' ];
                next;
            }
            $e = $p if !$e || refaddr($m) == refaddr($e);
        }
        return $early{$k} = $e;
    }

    # _met($p, $at) -> $p where it is on every way to $at, else where the ways
    # of the innermost branch it is in meet above $at; $p where none do.
    method _met ( $p, $at ) { return ( $self->way_to( $p, $at ) // [ undef, $p ] )->[1] }

    # way_to($p, $at) -> [the Proj $p is under, the Region its branch's ways
    # meet at] of the innermost branch with $p on one way, that meets above
    # $at; undef where $p is on every way to $at, or none does.
    method way_to ( $p, $at ) {
        for ( my $d = $p; $d && !$self->dominates( $d, $at ); $d = $self->idom($d) ) {
            my $if = $self->idom($d) // last;
            my ($r) = $if->operation eq 'If' ? grep { $self->dominates( $_, $at ) } ( $joins{ refaddr($if) } // [] )->@* : ();
            return [ $d, $r ] if $r;
        }
        return undef;
    }

    # _use_point($user, $i) -> where user's input $i is used: before a point,
    # at the end of a phi's way in, at a floating user's own place.
    method _use_point ( $u, $i ) {
        return $u->region->inputs->[$i] if $u->operation eq 'Phi';
        return $self->is_point($u) ? $self->idom($u) : $self->place($u);
    }

    # place($n) -> the latest point floating $n may stand at: above all its
    # uses, and where the version it reads (or its arms do) is current; undef
    # where nothing uses it.
    method place ($n) {
        my $k = refaddr($n);
        return $late{$k} if exists $late{$k};
        $late{$k} = undef;
        my $l;
        for my $use ( ( $uses{$k} // [] )->@* ) {
            my $p = $self->_use_point(@$use) // next;
            $l = $l ? $self->_meet( $l, $p ) : $p;
        }
        return undef unless $l;
        $l = $self->_out_of_loops( $n, $l ) if $n->operation =~ /\A(?:ArrayLiteral|HashLiteral)\z/ && defined $n->symbol;
        my %want = map { ( $_->operation eq 'MemStart' ? 0 : refaddr($_) ) => 1 }
            grep { defined } $n->memory_operand, $n->_is_choice ? $self->_arm_versions($n) : ();
        return $late{$k} = $l unless %want;
        if ( keys %want > 1 ) {
            $problem{$k} = [ $n, 'its arms read at more than one memory version' ];
            return $late{$k} = $l;
        }
        my ( $at, $past ) = ($l);    # ($past: a branch's arm left on the way up)
        while ( $at && !$want{ refaddr( $self->version($at) // $n ) } && !( $want{0} && !$self->version($at) ) ) {
            $past ||= $self->is_skippable($at);
            $at = $self->idom($at);
        }
        if ( !$at ) {
            $problem{$k} = [ $n, 'its memory version is current above no use of it' ];
            return $late{$k} = $l;
        }
        if ( $self->_may_die($n) ) {
            $problem{$k} = [ $n, 'it may die, and stands before a branch it is under' ] if $past;
            $problem{$k} //= [ $n, 'it may die, and stands before the choice it is an arm of' ] if refaddr($at) != refaddr($l) && $self->in_arm($n);
        }
        return $late{$k} = $at;
    }

    # _out_of_loops($n, $at) -> $at, or the point before the outermost loop above
    # it that $n rests on nothing in. A `my` array that floats is made once
    # (B::SoN pins one a loop makes each pass), and a loop may change it.
    method _out_of_loops ( $n, $at ) {
        for ( my $p = $at; $p; $p = $self->idom($p) ) {
            next unless $p->operation eq 'Loop';
            last if $self->_rests_under( $n, $p );
            $at = $self->idom($p);
        }
        return $at;
    }

    # _rests_under($n, $point) -> true where $n is made of what is at or below $point.
    method _rests_under ( $n, $p ) {
        my %seen;
        my @todo = ( $n->inputs->@*, $n->memory_operand );
        while (@todo) {
            my $x = shift @todo;
            next if !blessed($x) || $seen{ refaddr($x) }++;
            my $at = $self->is_point($x) ? $x : $x->operation eq 'Phi' ? $x->region : undef;
            if ($at) { return 1 if $self->dominates( $p, $at ); next }
            push @todo, $x->inputs->@*, $x->memory_operand;
        }
        return 0;
    }

    # is_skippable($point) -> true where it begins an arm that may not run: a
    # Proj, but for a loop's way out (the way that never comes back round).
    method is_skippable ($p) {
        return 0 unless $p->operation eq 'Proj';
        my $loop = $p->inputs->[0]->inputs->[0];
        return 1 unless $loop->operation eq 'Loop' && blessed( $loop->inputs->[1] );
        return $self->dominates( $p, $loop->inputs->[1] );
    }

    # in_arm($n) -> true where every use of $n is under an arm of a choice: a
    # value perl may not make. (A choice's first operand it always makes.)
    method in_arm ($n) {
        my @u = ( $uses{ refaddr($n) } // [] )->@* or return 0;
        return !grep { my ( $u, $i ) = @$_; !( $u->_is_choice && $i > 0 || !$self->is_point($u) && $u->operation ne 'Phi' && $self->in_arm($u) ) } @u;
    }

    # _arm_versions($choice) -> the memory versions of the reads its arms make
    # that may die: made only where the choice is, so it stands where they may.
    method _arm_versions ($n) {
        my ( @v, %seen );
        my @todo = $n->inputs->@[ 1 .. $n->inputs->$#* ];
        while ( my $x = shift @todo ) {
            next if !blessed($x) || $seen{ refaddr($x) }++ || $self->is_point($x) || $x->operation eq 'Phi';
            push @v, $x->memory_operand if $x->memory_operand && $self->_may_die($x) && $self->in_arm($x);
            push @todo, $x->inputs->@*;
        }
        return @v;
    }

    # _may_die($n) -> a read through a reference, which may be none.
    method _may_die ($n) {
        return 0 unless $n->operation =~ /\A(?:Subscript|Exists|PostfixDeref|Slice)\z/;

        my $c = $n->inputs->[0];
        return 0 if blessed($c) && ( $c->stamp // '' ) =~ /\A(?:Array|Hash|List)\z/;   # static type: no reference to follow
        # (a field says no sigil: one not stamped an array or a hash is a scalar)
        return 0 if blessed($c) && $c->operation eq 'FieldAccess' && ( $c->stamp // '' ) =~ /\A(?:Array|Hash)\z/;   # static type
        return blessed($c)
            && $c->operation =~ /\A(?:LexicalAccess|EntryDef|ArrayLiteral|HashLiteral|ArgsSource|Parameter)\z/ && ( $c->can('sigil') ? $c->sigil // '' : '' ) ne '$' ? 0 : 1;
    }

    method floating () { return grep { !$self->is_point($_) && $_->operation !~ /\A(?:Phi|MemStart)\z/ } @$nodes }

    # problems() -> [node, why] of each floating node with no legal place.
    method problems () {
        for my $n ( $self->floating ) {
            my $at = $self->place($n) // next;
            my $e  = $self->early($n);
            $problem{ refaddr($n) } //= [ $n, 'an operand is made only after ' . ( $n->memory_operand ? 'its memory version is stored over' : 'a use of it' ) ]
                if $e && !$self->dominates( $e, $at );
        }
        return map { $problem{ refaddr($_) } // () } @$nodes;
    }
}
