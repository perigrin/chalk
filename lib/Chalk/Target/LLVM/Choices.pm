# ABOUTME: Chalk::Target::LLVM::Choices: T2's first pass. A `?:`, `&&`, `||` or `//` with an arm perl may not run is a value
# ABOUTME: on the wire (Perl, a target too, has them); LLVM has only branches, so T2 makes it one before it builds.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM::Schedule;
use Chalk::Target::LLVM::Builder ();   # _is_list: which values are lists (Builder/Shape.pm)

# Where an arm rests on what B::SoN made on one way of a branch (a call, a
# store), that branch is the choice's own; else it gets one, where it is used.
# One that picks a variable, not a value, stays a choice (_stays).
class Chalk::Target::LLVM::Choices {
    field $nodes :param;
    # which calls take their arguments' variables, not only their values
    field $takes_aliases :param = sub ($call) { 0 };
    # which values are one thing to a caller wanting a list, another to one wanting a scalar
    field $in_context :param = sub ($value) { 0 };
    field $factory = Chalk::IR::NodeFactory->new;
    field $s;

    # branched() -> the graph's nodes, each choice that works a branch. The
    # graph itself is changed, a sweep at a time: in one, only choices none of
    # which another changed in it uses or is made of (a branch goes before
    # what uses it).
    method branched () {
        my @at = @$nodes;
        while (1) {
            $s = Chalk::Target::LLVM::Schedule->new( nodes => \@at );
            my ( %done, @new );
            my @choice = grep { $_->_is_choice && $s->uses($_) && !$self->_stays($_) } @at;
            # (B::SoN's branches first: what stands in an arm is placed by them.
            # Then the outermost: one in another's arm is placed by its branch)
            my @outer = grep { ( $_->is_pinned || !$s->in_arm($_) ) && !$self->_is_walked($_) } @choice;
            for my $try ( [ _at_its_branch => @choice ], [ _split => @outer ] ) {
                my ( $how, @c ) = @$try;
                for my $c (@c) {
                    next if $self->_touched( $c, \%done );
                    my @made = $self->$how($c) or next;
                    $done{ refaddr($_) } = 1 for $c, @made;
                    push @new, @made;
                }
                last if %done;
            }
            return @at unless %done;
            @at = ( ( grep { !$done{ refaddr($_) } } @at ), @new );
        }
    }

    # _touched($choice, \%done) -> true where one changed in this sweep uses
    # it, or it is made of one, or stands at one.
    method _touched ( $c, $done ) {
        return 0 unless %$done;
        my ( %seen, @todo );
        # (used by one through what floats, `$b = 1 if ( $x // '' ) eq 'm'`:
        # its branch must come before that one's, which stands there already)
        @todo = $c;
        while ( my $x = shift @todo ) {
            for my $u ( map { $_->[0] } $s->uses($x) ) {
                return 1 if $done->{ refaddr($u) };
                push @todo, $u unless $seen{ refaddr($u) }++ || $u->operation eq 'Phi' || $s->is_point($u);
            }
        }
        my $at = $self->_where($c);
        return 1 if $at && $done->{ refaddr($at) };
        %seen = ();
        push @todo, grep { blessed($_) } $c->inputs->@*;
        while ( my $x = shift @todo ) {
            next if $seen{ refaddr($x) }++;
            return 1 if $done->{ refaddr($x) };
            push @todo, grep { blessed($_) } $x->inputs->@* unless $x->operation eq 'Phi' || $s->is_point($x);
        }
        return 0;
    }

    # _stays($choice) -> true for one a merge, one value, is not: it picks a
    # variable, or what it returns is its caller's context's to say.
    method _stays ($c) {
        return $c->operation eq 'TernaryExpr' && ( $c->is_alias_guard || $c->chooses_a_place && !$self->_only_copied($c) || $c->is_pinned && blessed( $c->inputs->[1] ) && $c->inputs->[1]->operation eq 'Ref' )
            || $self->_names_a_variable($c) || !_called_for_a_list($c) && $self->_returned($c) && $in_context->($c);
    }

    # _only_copied($choice) -> true where each use hands it, itself or in a
    # list, to a sub that only copies its arguments.
    method _only_copied ($c) {
        for my $u ( map { $_->[0] } $s->uses($c) ) {
            next if $u->operation eq 'Call' && $u->is_sub_call && !$takes_aliases->($u);
            return false if !( $u->_is_choice || $u->operation eq 'AliasList' || $u->operation eq 'ArrayLiteral' && _is_list($u) ) || !$self->_only_copied($u);
        }
        return true;
    }

    # _called_for_a_list($choice) -> true where an arm is a call perl made for
    # a list (`my @l = $x // f(); return ( 1, @l )`): no caller's to say.
    sub _called_for_a_list ($c) {
        return scalar grep { blessed($_) && $_->operation eq 'Call' && ( $_->want // '' ) eq 'list' } $c->inputs->@*;
    }

    # _is_walked($choice) -> true for a list a loop walks item by item (`map
    # { ... } $c ? @a : @b[1, 2]`): a run of the arms' items, which a merge of
    # two arrays is not. At a branch of B::SoN's its arms are made there, and
    # merged there.
    method _is_walked ($c) {
        return _is_list($c) && scalar grep { $_->[0]->operation eq 'Subscript' && $_->[1] == 0 } $s->uses($c);
    }

    # _is_list($value) -> true for a list, not a reference to one.
    sub _is_list ($v) { return ( $v->_is_choice || $v->operation eq 'ArrayLiteral' ) && Chalk::Target::LLVM::Builder::_is_list($v) }

    # _picks_a_scalar($choice) -> true where an arm is a scalar variable, or an element.
    sub _picks_a_scalar ($c) {
        return 0 unless $c->_is_choice;
        return scalar grep { blessed($_) && ( $_->_is_choice ? _picks_a_scalar($_)
            : $_->operation eq 'FieldAccess' ? !$_->stamp_is(qw(Array Hash))   # static type (a field says no sigil)
            : $_->operation =~ /\A(?:LexicalAccess|EntryDef|PostfixDeref)\z/ ? ( $_->sigil // '' ) eq '$' : $_->operation eq 'Subscript' ) }
            $c->inputs->@[ ( $c->operation eq 'TernaryExpr' ? 1 : 0 ) .. $c->inputs->$#* ];
    }

    # _returned($value) -> true where a sub returns it, itself or in a list, a choice or a merge.
    method _returned ( $v, $seen = {} ) {
        return 0 if $seen->{ refaddr($v) }++;
        for my $u ( map { $_->[0] } $s->uses($v) ) {
            return 1 if $u->operation eq 'Return';
            return 1 if ( $u->_is_choice || $u->operation =~ /\A(?:ArrayLiteral|Coerce|Phi)\z/ ) && $self->_returned( $u, $seen );
        }
        return 0;
    }

    # _names_a_variable($value) -> true where a use of it is of the variable it
    # picks (a store's target, a reference, an alias), which a merge, a value,
    # is not. Such a choice stays one.
    method _names_a_variable ($v) {
        for ( $s->uses($v) ) {
            my ( $u, $i ) = @$_;
            my $op = $u->operation;
            return 1 if $op =~ /\A(?:Lvalue|LocalAlias|MakeCell)\z/ || $op eq 'Assign' && $i == 0;
            # (a reference to an item only read through, `${ \$a[$i] }`, is the value)
            return 1 if $op eq 'Ref' && ( $v->operation ne 'Subscript' || grep { $_->[0]->operation ne 'PostfixDeref' || ( $_->[0]->sigil // '' ) ne '$' || $self->_names_a_variable( $_->[0] ) } $s->uses($u) );
            # (a grep hands on its items, a map copies)
            return 1 if $op eq 'ListAppend' && ( $u->collector // '' ) eq 'grep';
            # (a builtin handed an alias list reads its items when it runs, a later one's call done)
            if ( $op eq 'Call' ) { return 1 if $u->is_sub_call ? $takes_aliases->($u) : $v->operation eq 'AliasList'; next }
            # (an element of the list it is in, as a loop's item is)
            return 1 if $op eq 'Subscript' && $i == 0 && $v->operation eq 'ArrayLiteral' && $self->_names_a_variable($u);
            # (a scalar in a loop's list: the body may store it, and its item is it)
            return 1 if $op eq 'ArrayLiteral' && _is_list($u) && _picks_a_scalar($v) && grep { $_->[0]->operation eq 'Subscript' && $_->[1] == 0 } $s->uses($u);
            if ( $op eq 'AliasList' ) {
                return 1 if $self->_names_a_variable($u) || grep { $_->[0]->operation ne 'Call' } $s->uses($u);
                next;
            }
            return 1 if ( $u->_is_choice || $op eq 'ArrayLiteral' && !$u->stamp_is('ArrayRef') ) && $self->_names_a_variable($u);   # static type
        }
        return 0;
    }

    # _at_its_branch($choice) -> its merge, at the branch B::SoN made for it;
    # () where it made none.
    method _at_its_branch ($c) {
        my $at  = $s->place($c) // return ();
        my @arm = $c->operation eq 'TernaryExpr' ? ( 1, 2 ) : (1);
        for my $i (@arm) {
            my ($way) = map { $s->way_to( $_, $at ) // () } $self->_made_in($c->inputs->[$i]);
            return $self->_merge( $c, $i, @$way ) if $way;
        }
        return ();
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
            # (a capture read at a memory version is read there, wherever its match ran)
            elsif ( $x->operation eq 'RegexCapture' && blessed( $x->mem_in ) ) { push @todo, $x->mem_in }
            else                               { push @todo, grep { blessed($_) } $x->inputs->@*, $x->memory_operand }
        }
        return @p;
    }

    # _values($choice) -> its value where its test is true, and where false.
    method _values ($c) {
        my @in = $c->inputs->@*;
        my ( $first, $second ) = $c->operation eq 'TernaryExpr' ? ( 1, 2 ) : $c->operation eq 'And' ? ( 1, 0 ) : ( 0, 1 );
        return ( $in[$first], $in[$second] );
    }

    # _merge($choice, $i, $proj, $region) -> the choice as a phi at $region,
    # its input $i brought by the ways through $proj, the other by the rest.
    method _merge ( $c, $i, $proj, $region ) {
        my $other = $c->operation eq 'TernaryExpr' ? 3 - $i : 0;
        my @in = map { $c->inputs->[ $s->dominates( $proj, $_ ) ? $i : $other ] } $region->inputs->@*;
        return $self->_phi( $c, $region, @in );
    }

    # _where($choice) -> the point its branch goes after: where it is pinned, or
    # used. No later than where a variable's hold on what it picks from ends,
    # `$x = $x && 0`: it takes the value, or lets it go, there.
    method _where ($c) {
        return $c->control_in if $c->is_pinned;
        my $at = $s->place($c) // return undef;
        my @made = $self->_made_in($c);
        for my $v ( grep { blessed($_) } $c->inputs->@* ) {
            push @made, $self->_made_in($v);
        }
        for my $v ( grep { blessed($_) && $_->operation ne 'Constant' } $c->inputs->@* ) {
            for my $d ( grep { blessed($_) && $_->operation eq 'ScopeDrop' && !$_->handed_on } $v->consumers->@* ) {
                my $from = $d->control_in // next;
                next unless $s->dominates( $d, $at );
                $at = $from unless grep { !$s->dominates( $_, $from ) } @made;
            }
        }
        return $at;
    }

    # _split($choice) -> a branch where the choice is used, and it the merge.
    method _split ($c) {
        my $at = $self->_where($c) // return ();
        my ( $yes, $no ) = $self->_values($c);
        my $test = $c->inputs->[0];
        my @new;
        # (a read in an arm that the branch goes before, `ref $x ? ( $x // [] )->@* : $x`: its type there is the arm's)
        my $early = ( grep { !$s->dominates( $_, $at ) } $self->_made_in($test) ) ? true : false;
        if ($early) { $_->set_stamp( Chalk::MOP::Type->named('Scalar') ) for grep { !_is_list($_) } $test, $c }
        if ( $c->operation eq 'DefinedOr' ) {
            push @new, $test = $factory->make( 'Defined', inputs => [$test] );
            $test->set_stamp( Chalk::MOP::Type->named('Boolean') );
        }
        $self->_unpin($c) if $c->is_pinned;
        my @after = $at->operation eq 'If' ? $at : grep { $self->_follows( $_, $at ) } $at->consumers->@*;
        my $from  = $at->operation eq 'If' ? $at->control_in : $at;
        my $if    = $factory->make_cfg( 'If', inputs => [ $from, $test ] );
        my @way   = map { $factory->make_cfg( 'Proj', inputs => [$if], index => $_ ) } 0, 1;
        my $r     = $factory->make_cfg( 'Region', inputs => [@way] );
        $if->set_region($r);
        $self->_evals_after( $c, $r );
        $self->_go_through( $_, $from, $r ) for @after;
        return ( @new, $if, @way, $r, $self->_phi( $c, $r, $yes, $no ) );
    }

    # _unpin($choice) -> it off the control chain: what followed it follows
    # what it followed. (A pinned read names the version it reads as its own.)
    method _unpin ($c) {
        my $from = $c->control_in;
        my @user = $c->consumers->@*;    # (each change takes one off the list)
        $self->_go_through( $_, $c, $from ) for grep { $self->_follows( $_, $c ) } @user;
        $_->set_mem_in( $c->memory_operand ) for grep { blessed($_) && blessed( $_->memory_operand ) && refaddr( $_->memory_operand ) == refaddr($c) } @user;
        $c->set_control_in(undef);
        return;
    }

    # _evals_after($choice, $point): an eval begun after $choice begins after $point.
    method _evals_after ( $c, $p ) {
        $_->set_eval_entry($p) for grep { $_->operation eq 'Region' && blessed( $_->eval_entry ) && refaddr( $_->eval_entry ) == refaddr($c) } @$nodes;
        return;
    }

    # _follows($node, $point) -> true where $node is next on the control chain.
    method _follows ( $n, $p ) {
        return 0 if !blessed($n) || $n->operation =~ /\A(?:Exc|Proj|Phi)\z/ || !$s->is_point($n);
        return ( grep { blessed($_) && refaddr($_) == refaddr($p) } $n->operation =~ /\A(?:Region|Loop)\z/ ? $n->inputs->@* : $n->control_in ) ? 1 : 0;
    }

    method _go_through ( $n, $from, $to ) {
        return $n->set_control_in($to) unless $n->operation =~ /\A(?:Region|Loop)\z/;
        $n->rewire_input( $_, $to ) for grep { blessed( $n->inputs->[$_] ) && refaddr( $n->inputs->[$_] ) == refaddr($from) } 0 .. $n->inputs->$#*;
    }

    # _arm_of($point) -> the arm it ends: the Proj it is under, past the
    # branches wholly in that arm.
    method _arm_of ($p) {
        while ( blessed($p) && $p->operation ne 'Proj' ) {
            $p = $p->operation eq 'Region' && blessed( $p->head ) ? $p->head->control_in : $p->control_in;
        }
        return $p;
    }

    method _phi ( $c, $region, @in ) {
        my $phi = $factory->make( 'Phi', region => $region, values => [@in], predecessors => [ map { $self->_arm_of($_) } $region->inputs->@* ] );
        $phi->set_stamp( $c->operation eq 'DefinedOr' && _is_list($c) ? Chalk::MOP::Type->named('List') : $c->stamp // Chalk::MOP::Type->named('Scalar') );
        $_->[0]->rewire_input( $_->[1], $phi ) for $s->uses($c);
        my @in_c = grep { blessed($_) } $c->inputs->@*;
        $_->remove_consumer($c) for @in_c;
        if ( $c->is_pinned ) { $self->_evals_after( $c, $c->control_in ); $self->_unpin($c) }
        return $phi;
    }
}
