# ABOUTME: Chalk::Target::LLVM::Schedule: where each floating node of one graph may stand (global code motion),
# ABOUTME: on the control tree its pinned nodes make, and which values T2 makes before their first use.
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
    field %unplaced;   # refaddr -> why made_at found no point for it
    field %checks;     # what a pinned `@$r` dereferences -> it, or 0 where more than one does (checked)
    field %points;
    field %guarded;    # refaddr -> { refaddr of a point => 1 }: wanted there by a choice's arm only
    field %made_at;
    field %body;       # refaddr of a Loop -> its body's points (_body)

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
        for my $d ( grep { $_->operation eq 'PostfixDeref' && $_->is_pinned && $_->is_memory_version } @$nodes ) {
            my $k = $self->_deref_key($d);
            $checks{$k} = exists $checks{$k} ? 0 : $d;
        }
        for my $n (@$nodes) {
            if ( $n->operation eq 'Phi' && $n->memory ) { $mem_phi{ refaddr( $n->region ) } = $n; next }
            my $in = $n->inputs;
            if ( $n->operation eq 'Region' && ( my $d = $self->idom($n) ) ) { push $joins{ refaddr($d) }->@*, $n }
            # (A LIST BOUND WITH NO STORE -- `my ($x, $y) = @$r` -- is what each of its targets is made of)
            # (not one it reads: `($x, $y) = ($y, $x)` binds what each was before)
            if ( $n->binds_a_list ) {
                my %read = map { ( refaddr($_) => 1 ) } grep { blessed($_) } $in->@[ $n->targets .. $in->$#* ];
                push $uses{ refaddr($n) }->@*, [ $_, 0 ] for grep { blessed($_) && !$read{ refaddr($_) } && !$self->_had_a_value( $_, $n ) } $in->@[ 0 .. $n->targets - 1 ];
            }
            for my $i ( ( $n->binds_a_list ? $n->targets : $self->_first_value($n) ) .. $in->$#* ) { push $uses{ refaddr( $in->[$i] ) }->@*, [ $n, $i ] if blessed( $in->[$i] ) }
        }
    }

    method _deref_key ($n) { return join ',', $n->sigil // '', map { blessed($_) ? refaddr($_) : '' } $n->inputs->[0], $n->memory_operand }

    # _had_a_value($target, $assign) -> true where $assign is not the first to
    # bind $target: made of what stands after a statement that binds or reads it
    # (`my ($x, $y) = @a; ($x, $y) = @a[0, 1] = ($y, $x)`). The node is the
    # variable as first bound; reads after $assign name what it lists.
    method _had_a_value ( $t, $a ) {
        return scalar grep { blessed($_) && $_->is_pinned && refaddr($_) != refaddr($a) && $self->_rests_under( $a, $_ ) } $t->consumers->@*;
    }

    # checked($n) -> the pinned dereference B::SoN writes beside a copy of what
    # it dereferences (`my @a = @$r`: one dies where perl does, the other is the
    # value), else undef.
    method checked ($n) {
        return $n->operation eq 'PostfixDeref' && $n->copy && !$n->is_pinned && $checks{ $self->_deref_key($n) } || undef;
    }

    # _reads_at($n) -> the memory version $n reads. A copy beside its pinned
    # dereference reads just after it: that one stores nothing, and has died if either would.
    method _reads_at ($n) { return $self->checked($n) // $n->memory_operand }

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
        my @in = ( $n->inputs->@*, $self->_reads_at($n) );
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
        my %want = map { $self->_seen_from( $_, $l ) => 1 }
            grep { defined } $self->_reads_at($n), $n->_is_choice ? $self->_arm_versions( $n, $l ) : ();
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
            last if $self->_rests_under( $n, $p ) || $n->operation ne 'AliasList' && $self->_is_a_pass_s( $n, $p );
            $at = $self->idom($p);
        }
        return $at;
    }

    # _before_its_loop($n, $at) -> the point before the loop whose test $at is
    # in, where that loop walks $n and $n rests on nothing in it; else $at. A
    # list a loop walks is made once, before it.
    method _before_its_loop ( $n, $at ) {
        for ( my $p = $at; $p && $p->operation ne 'Proj'; $p = $self->idom($p) ) {
            return !$self->_walks( $p, $n ) || $self->_rests_under( $n, $p ) ? $at : $self->idom($p) if $p->operation eq 'Loop';
        }
        return $at;
    }

    # _walks($loop, $n) -> true where $n is a foreach's, map's or grep's list:
    # $loop's test is `Count($n) > its index`. (A list its test only asks for,
    # `while ( (localtime)[0] < 5 )`, is made each pass.)
    method _walks ( $loop, $n ) {
        for my $t ( map { $self->uses( $_->[0] ) } grep { $_->[0]->operation eq 'Count' } $self->uses($n) ) {
            my $i = $t->[0]->operation eq 'NumGt' && $t->[1] == 0 ? $t->[0]->inputs->[1] : undef;
            return 1 if blessed($i) && $i->operation eq 'Phi' && refaddr( $i->region ) == refaddr($loop);
        }
        return 0;
    }

    # _is_a_pass_s($n, $loop) -> true where the array or hash $n is one of the
    # values its variable has in the body of $loop, merged there with another
    # (`@p = ()` in an arm): made in that pass, not once before the loop. (A
    # merge past the loop is no pass's, nor is one of two variables, `$c ? @a : @b`.)
    method _is_a_pass_s ( $n, $loop ) {
        for my $use ( grep { $_->[0]->operation eq 'Phi' } $self->uses($n) ) {
            my ( $phi, $i ) = @$use;
            my $at = $phi->region;
            next unless refaddr($at) == refaddr($loop) ? $i : $self->_body($loop)->{ refaddr($at) };
            my %seen = ( refaddr($n) => 1 );
            my @todo = $phi;
            while ( my $x = shift @todo ) {
                next if !blessed($x) || $seen{ refaddr($x) }++;
                if    ( $x->operation eq 'Phi' ) { push @todo, $x->inputs->@* }
                elsif ( $x->can('symbol') && ( $x->symbol // '' ) eq $n->symbol ) { return 1 }
            }
        }
        return 0;
    }

    # _body($loop) -> the points a way round $loop passes, by address.
    method _body ($loop) {
        return $body{ refaddr($loop) } //= do {
            my %in   = ( refaddr($loop) => 1 );
            my @todo = $loop->inputs->[1];
            while (@todo) {
                my $p = shift @todo;
                next if !blessed($p) || $in{ refaddr($p) }++;
                push @todo, $p->operation eq 'Region' ? $p->inputs->@* : $self->idom($p);
            }
            \%in;
        };
    }

    # _is_a_variable_s($n) -> true for the value of a `my @a = (...)` or `my %h`
    # that floats: written in place after, so made once, above all that uses it.
    method _is_a_variable_s ($n) {
        return $n->operation =~ /\A(?:ArrayLiteral|HashLiteral)\z/ && defined $n->symbol && !$n->stored_whole_into;
    }

    # _elements_are_places($n) -> true for a list some use names an element's place
    # in (`$_ .= "!" for @s`, @s a sort's own value): an array, so made once too.
    method _elements_are_places ($n) {
        return 0 unless $n->operation =~ /\A(?:Call|Slice|Range)\z/;
        return scalar grep { $_->[1] == 0 && $_->[0]->operation eq 'Subscript' && !$_->[0]->memory_operand } $self->uses($n);
    }

    # _rests_under($n, $point) -> true where $n is made of what is at or below $point.
    method _rests_under ( $n, $p ) {
        my %seen;
        my @todo = ( $n->inputs->@*, $self->_reads_at($n) );
        while (@todo) {
            my $x = shift @todo;
            next if !blessed($x) || $seen{ refaddr($x) }++;
            my $at = $self->is_point($x) ? $x : $x->operation eq 'Phi' ? $x->region : undef;
            if ($at) { return 1 if $self->dominates( $p, $at ); next }
            push @todo, $x->inputs->@*, $self->_reads_at($x);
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
    # value perl may not make. (A choice's first operand it always makes. Two list
    # assigns that read each other's targets come back round: such a use says nothing.)
    method in_arm ( $n, $seen = {} ) {
        return 1 if $seen->{ refaddr($n) }++;
        my @u = ( $uses{ refaddr($n) } // [] )->@* or return 0;
        return !grep { my ( $u, $i ) = @$_; !( $u->_is_choice && $i > 0 || !$self->is_point($u) && $u->operation ne 'Phi' && $self->in_arm( $u, $seen ) ) } @u;
    }

    # _arm_versions($choice, $at) -> the memory versions of the reads its arms
    # make that may die: made only where the choice is ($at), so it stands where
    # they may. Not one something makes above $at whichever arm runs.
    method _arm_versions ( $n, $at ) {
        my ( @v, %seen );
        my @todo = $n->inputs->@[ 1 .. $n->inputs->$#* ];
        while ( my $x = shift @todo ) {
            next if !blessed($x) || $seen{ refaddr($x) }++ || $self->is_point($x) || $x->operation eq 'Phi';
            my $m = $self->_reads_at($x);
            push @v, $m if $m && $self->_may_die($x) && !$self->_made_above( $x, $at );
            push @todo, $x->inputs->@*;
        }
        return @v;
    }

    # _made_above($n, $at) -> true where a use of $n no choice guards stands on every way to $at.
    method _made_above ( $n, $at ) {
        for my $use ( $self->uses($n) ) {
            my ( $u, $i ) = @$use;
            next if $u->_is_choice && $i > 0 || !$self->is_point($u) && $u->operation ne 'Phi' && $self->in_arm($u);
            my $p = $self->_use_point( $u, $i ) // next;
            return 1 if $self->dominates( $p, $at );
        }
        return 0;
    }

    # _may_die($n) -> a read through a reference, which may be none.
    method _may_die ($n) {
        return 0 unless $n->operation =~ /\A(?:Subscript|Exists|PostfixDeref|Slice)\z/;
        return 0 if $self->checked($n);

        my $c = $n->inputs->[0];
        return 0 if blessed($c) && $c->stamp_is(qw(Array Hash List));   # static type: no reference to follow
        # (a field says no sigil: one not stamped an array or a hash is a scalar)
        return 0 if blessed($c) && $c->operation eq 'FieldAccess' && $c->stamp_is(qw(Array Hash));   # static type
        return blessed($c)
            && $c->operation =~ /\A(?:LexicalAccess|EntryDef|ArrayLiteral|HashLiteral|ArgsSource|Parameter)\z/ && ( $c->can('sigil') ? $c->sigil // '' : '' ) ne '$' ? 0 : 1;
    }

    # points($n) -> the points $n's value is wanted at: a floating user's, where
    # that user is made. (A read that may die, only in arms of choices, is made
    # with the choice, whose own points answer for it: _versions.)
    method points ($n) {
        my $k = refaddr($n);
        return $points{$k}->@* if $points{$k};
        $points{$k} = [];
        return () if $self->in_arm($n) && $self->_can_die( $n, {} );
        my ( %p, %sure );
        for my $use ( ( $uses{$k} // [] )->@* ) {
            my ( $u, $i ) = @$use;
            my @p = $u->operation eq 'Phi' ? $u->region->inputs->[$i] : $self->is_point($u) ? $self->idom($u) : map { $_->[1] } $self->made_at($u);
            for my $p ( grep { defined } @p ) {
                $p{ refaddr($p) } = $p;
                $sure{ refaddr($p) } = 1 unless $i && $u->_is_choice || !$self->is_point($u) && $u->operation ne 'Phi' && $guarded{ refaddr($u) }{ refaddr($p) };
            }
        }
        $guarded{$k} = { map { $_ => 1 } grep { !$sure{$_} } keys %p };
        $points{$k} = [ values %p ];
        return $points{$k}->@*;
    }

    # _versions($n) -> the memory versions $n is made at: a read's, a list's
    # items' where it is bound with no store (a pinned one's is itself: what it
    # lists is live), a choice's arms', an array's or hash's list it copies
    # (`my @q = @p`: @p read there is the array itself, as it is then) -- the
    # last of them: perl's stack holds the elements, not copies, till then.
    method _versions ($n) {
        my @v = ( $self->_reads_at($n) );
        if ( $n->_is_choice ) {
            for my $p ( $self->points($n) ) { push @v, $self->_arm_versions( $n, $p ) }
        }
        elsif ( $n->binds_a_list ) {
            for my $x ( grep { blessed($_) } $n->inputs->@[ $n->targets .. $n->inputs->$#* ] ) { push @v, $self->is_point($x) && $x->is_memory_version ? $x : $self->_reads_at($x) }
        }
        elsif ( $self->_is_a_variable_s($n) ) {
            my $last;
            for my $m ( map { $self->_reads_at($_) } grep { blessed($_) && $_->operation eq 'PostfixDeref' && !$_->copy && !$self->is_point($_) } $n->inputs->@* ) {
                $last = $m if !$last || $last->operation eq 'MemStart'
                    || $m->operation ne 'MemStart' && $self->dominates( map { $_->operation eq 'Phi' ? $_->region : $_ } $last, $m );
            }
            push @v, $last if $last && !$self->_made_past( $n, $last );
        }
        return grep { defined } @v;
    }

    # _made_past($n, $version) -> true where something $n is made of stands where
    # memory has changed since $version (`my @l = ( @$o, push( @$o, 9 ) )`): no
    # place for $n has both, so each list in it is made where it is read.
    method _made_past ( $n, $m ) {
        my $from = $m->operation eq 'MemStart' ? undef : $m->operation eq 'Phi' ? $m->region : $m;
        my %seen;
        my @todo = $n->inputs->@*;
        while (@todo) {
            my $x = shift @todo;
            next if !blessed($x) || $seen{ refaddr($x) }++;
            my $at = $self->is_point($x) ? $x : $x->operation eq 'Phi' ? $x->region : undef;
            if ( !$at ) { push @todo, $x->inputs->@*, $self->_reads_at($x); next }
            my $v = $self->version($at);
            return 1 if $v && refaddr($v) != refaddr($m) && ( !$from || $self->dominates( $from, $at ) );
        }
        return 0;
    }

    # _before_the_die($at) -> $at, or, where a die gets there (a catch's top, its
    # ways in), the point before what died: $@ is set where that dies, which no
    # memory version says.
    method _before_the_die ($at) {
        my $p = $at;
        $p = $self->idom($p) while $p && ( $p->operation =~ /\A(?:Exc|Unwind)\z/ || $p->operation eq 'Region' && $p->catch );
        return $at if !$p || refaddr($p) == refaddr($at);
        $p = $self->idom($p) // $p while $p->operation ne 'Start' && grep { $_->[0]->operation eq 'Exc' } $self->uses($p);
        return $p;
    }

    # _seen_from($version, $at) -> what version() says of $version, looked for
    # from $at: its address, 0 for the starting memory. One made on one way of a
    # branch whose ways have met by $at is the merge's there: what reads it runs
    # where that way did.
    method _seen_from ( $m, $at ) {
        return 0 if $m->operation eq 'MemStart';
        my $p = $m->operation eq 'Phi' ? $m->region : $m;
        my $way = $self->dominates( $p, $at ) ? undef : $self->way_to( $p, $at );
        my $v = $way ? $self->version( $way->[1] ) : $m;
        return $v ? refaddr($v) : 0;
    }

    # made_at($n) -> [wanted, made] for each point $n is wanted at: the nearest
    # above it, or it, where every version $n reads is the current one. EACH USE
    # BY ITSELF, never one place above them all: a read that may die, wanted
    # under two arms, is made in each. (Climbing out of an arm runs nothing perl
    # did not: a version not current where the arm begins was stored over before
    # the branch, so perl read it before the branch.) A list of aliases reads no version (it
    # names places), and is made before a loop it owes nothing to. A VARIABLE'S
    # ARRAY OR HASH IS THE ONE WITH ONE PLACE: made at two, it would be two.
    method made_at ($n) {
        my $k = refaddr($n);
        return $made_at{$k}->@* if $made_at{$k};
        $made_at{$k} = [];
        my @want = $self->_versions($n);
        my $once;    # (a variable's array or hash: the one place it is made)
        if ( $self->_is_a_variable_s($n) ) {
            $once = $once ? $self->_meet( $once, $_ ) : $_ for $self->points($n);
            $once = $self->_out_of_loops( $n, $once ) if $once;
        }
        elsif ( $self->_elements_are_places($n) ) {
            $once = $once ? $self->_meet( $once, $_ ) : $_ for $self->points($n);
            $once = $self->_before_its_loop( $n, $once ) if $once;
        }
        my $err = @want && $n->is_package_scalar && $n->symbol eq '@';
        for my $p ( $self->points($n) ) {
            my $at = $once ? $once
                : $n->operation eq 'AliasList' ? $self->_out_of_loops( $n, $p ) : $self->_before_its_loop( $n, $p );
            my @from = map { $self->_seen_from( $_, $p ) } @want;
            my $current = sub ($at) { !grep { my $v = $self->version($at); $_ != ( $v ? refaddr($v) : 0 ) } @from };
            $at = $self->idom($at) while $at && !$current->($at);
            if ( $err && $at ) { my $q = $self->_before_the_die($at); $at = $q if $current->($q) }
            $unplaced{$k} = 'its memory version is current above no use of it' unless $at;
            push $made_at{$k}->@*, [ $p, $at // $p ];
        }
        # (AN ARM'S, moved up out of its choice: legal only where perl makes it anyway)
        if ( $self->_can_die( $n, {} ) ) {
            for my $m ( grep { $guarded{$k}{ refaddr( $_->[0] ) } && refaddr( $_->[0] ) != refaddr( $_->[1] ) } $made_at{$k}->@* ) {
                $unplaced{$k} //= 'it may die, and stands before the choice it is an arm of'
                    unless grep { !$guarded{$k}{ refaddr( $_->[0] ) } && $self->dominates( $_->[1], $m->[0] ) } $made_at{$k}->@*;
            }
        }
        return $made_at{$k}->@*;
    }

    # made_early() -> { refaddr of a point => the values made there before what
    # wants them }, those that cannot die under 0, the rest under 1.
    method made_early () {
        my @at = ( {}, {} );
        for my $n ( $self->floating ) {
            my %p = map { refaddr( $_->[1] ) => 1 } grep { refaddr( $_->[0] ) != refaddr( $_->[1] ) } $self->made_at($n);
            push $at[ $self->_can_die( $n, {} ) ]{$_}->@*, $n for keys %p;
        }
        return \@at;
    }

    # _can_die($n, $seen) -> 1 where making $n may die: a read of it, or of what it is made of.
    method _can_die ( $n, $seen ) {
        return 0 if $self->is_point($n) || $n->operation eq 'Phi' || $seen->{ refaddr($n) }++;
        return 1 if $self->_may_die($n) || grep { blessed($_) && $self->_can_die( $_, $seen ) } $n->binds_a_list ? $n->inputs->@[ $n->targets .. $n->inputs->$#* ] : $n->inputs->@*;
        return 0;
    }

    method floating () { return grep { !$self->is_point($_) && $_->operation !~ /\A(?:Phi|MemStart)\z/ } @$nodes }

    # _past_an_eval($at, $point) -> true where $at is in an eval that $point is past the end of.
    method _past_an_eval ( $at, $p ) {
        return scalar grep { $_->operation eq 'Region' && blessed( $_->eval_entry ) && $self->dominates( $_, $p ) && !$self->dominates( $_, $at )
            && $self->dominates( $_->eval_entry, $at ) } @$nodes;
    }

    # unplaced() -> [node, why] of each value with no place it may be made: one
    # made_early found none for, or one that stands where it stands (pinned, or
    # merged) and is wanted where some way does not pass it (made in an eval's
    # body, read past what a die skips).
    # shortcut: past a plain branch only a call is (it would run twice); a read
    # is made again there: `f( $c ? $r->{a}{b} : $x )` picks a variable, and
    # reads $r->{a} whatever $c is. Gone when such a choice merges references.
    method unplaced () {
        return ( map { [ $_, $unplaced{ refaddr($_) } ] } grep { $unplaced{ refaddr($_) } } $self->floating ),
            map { [ $_, 'it is wanted where some way does not pass it' ] } grep {
            my $at = $_->operation eq 'Phi' ? $_->memory ? undef : $_->region : $self->is_point($_) ? $_ : undef;

            my $call = $_->operation eq 'Call';
            $at && grep { !$self->dominates( $at, $_ ) && ( $call || $self->_past_an_eval( $at, $_ ) ) } $self->points($_)
            } @$nodes;
    }

    # problems() -> [node, why] of each floating node with no one legal place.
    method problems () {
        for my $n ( $self->floating ) {
            my $at = $self->place($n) // next;
            my $e  = $self->early($n);
            $problem{ refaddr($n) } //= [ $n, 'an operand is made only after ' . ( $self->_reads_at($n) ? 'its memory version is stored over' : 'a use of it' ) ]
                if $e && !$self->dominates( $e, $at );
        }
        return map { $problem{ refaddr($_) } // () } @$nodes;
    }
}
