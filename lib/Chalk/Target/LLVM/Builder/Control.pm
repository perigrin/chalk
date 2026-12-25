# ABOUTME: The LLVM builder's control flow: the walk of a control chain, eval frames,
# ABOUTME: if/else and its joins, loops and their exits (methods of Chalk::Target::LLVM::Builder).
use 5.42.0;
use utf8;

package Chalk::Target::LLVM::Builder;


# walk($ctl): the statements after $ctl, in order, to a Return or the end of
# a body. A statement of a kind T2 does not have makes the program fall back:
# skipped, its effect would be lost.
sub walk ($b, $ctl) {
    $b->open_eval($ctl);
    while (1) {
        # A STATEMENT AN EVAL'S BODY FOLLOWS opens it; the body's end closes it
        # at its Region, where the body's end and its catch meet.
        $b->open_eval($ctl);
        # A LIST BOUND FROM IT (`my ($x, $y) = @$r`), all it reads now run.
        for my $l ( grep { blessed($_) && $_->binds_a_list } ( $ctl->consumers // [] )->@* ) {
            $b->bind_list($l) unless grep { blessed($_) && $_->is_pinned && !$b->{fn}{at}{ refaddr($_) } } $l->inputs->@*;
        }
        if (my $r = $b->eval_region_after($ctl)) { $ctl = $b->close_eval($r, $ctl); next }
        my @s = $ctl->successors;
        # ONLY THE PROGRAM'S Return ends it: another hung on the same control is
        # not this program's (a graph built over an earlier one).
        @s = grep { $_->operation ne 'Return' || refaddr($_) == refaddr($b->{fn}{ret}) } @s;
        # (A LOOP'S TEST pinned beside its effect is made by the loop, not walked.)
        @s = grep { !$b->{fn}{loop_test}{ refaddr($_) } } @s;
        unless (@s) {
            # AN EVAL'S BODY THAT DIED where it ends (wire v2's `eval` profile:
            # no way from a die to the join but its catch's) is closed there.
            if ( my $f = ( $b->{fn}{evals} // [] )->[-1] ) {
                if ( $b->{fn}{cur}{dead} && ( $b->{fn}{depth} // 0 ) == $f->{depth} ) { $ctl = $b->close_eval( $f->{region}, undef ); next }
            }
            # A MERGE AN EARLIER ARM JUMPED TO, this control its other way in.
            if (my $r = $b->join_jumps($ctl)) { $ctl = $r; next }
            return $ctl;
        }
        out('a control node with ' . scalar(@s) . ' successors') if @s > 1;
        my $s = $s[0];
        my $op = $s->operation;
        $b->{fn}{stmt} = $s;   # (a die lowering it goes to its way out: exc_block)
        # (WHERE EACH STATEMENT STANDS: its turn and its block -- hash_reads_settled
        # makes a waiting read at the store right after the read's own version)
        $b->{fn}{at}{ refaddr($s) } = [ ++$b->{fn}{seq}, ( $b->{fn}{cur} // {} )->{line} // refaddr( $b->{fn}{cur} // 0 ), $b->{fn}{depth} // 0 ];
        $b->{fn}{by_turn}[ $b->{fn}{seq} ] = $s;
        # A STATEMENT A READ TAKES AS ITS MEMORY must be a version T2 orders
        # reads by (is_memory_version): a new store kind missing there let reads after
        # it be made after the next store (three wrong answers, slices 14-15).
        out("a statement $op that versions memory T2 does not order reads by")
            if !$s->is_memory_version && grep { my $m = blessed($_) ? $_->memory_operand : undef; blessed($m) && refaddr($m) == refaddr($s) } ( $s->consumers // [] )->@*;
        # A READ NAMES THE VERSION IT IS OF, and a statement that makes the next
        # version kills it: every read at this one is made first, whatever the
        # statement (Click's anti-dependence; audit 2026-11-22, risk 4 -- a
        # list assign made a read of its own target after its store).
        # (Not in an eval's body: a read made there is the body's, and one used
        # past the eval's end is then refused -- t2-what-an-eval-makes-flows-out.)
        $b->reads_before( $s->mem_in ) if $s->can('mem_out') && $s->mem_out && blessed( $s->mem_in ) && !( $b->{fn}{evals} // [] )->@*;
        return $ctl if $op eq 'Return';
        if ($op eq 'Print') {
            # TO STDOUT OR STDERR BY NAME (B::SoN: has_filehandle, the glob
            # first): file descriptor 1 or 2. Another filehandle is refused.
            my @args = $s->inputs->@*;
            my $fd = 1;
            # (to a handle in memory, its scalar appended to; with no handle, in a
            # program that selects one, to the one selected)
            my $to;
            if ( $s->can('has_filehandle') && $s->has_filehandle ) {
                my $fh = shift @args;
                my $name = blessed($fh) && $fh->operation eq 'Constant' && ( $fh->stamp // '' ) eq 'Glob' ? $fh->value // '' : '';
                if ( blessed($fh) && $fh->operation ne 'Constant' ) {
                    $b->reads_before($_) for $b->{fn}{passed}->@*;
                    $to = $b->fh_handle($fh);
                }
                # A HANDLE THE PROGRAM OPENS NOWHERE (`print __CLASS__;` is a
                # print to one): perl prints nothing to it. Its value (false) unread.
                elsif ( length $name && $name !~ /\A(?:main)?::(?:STDOUT|STDERR)\z|\A(?:STDOUT|STDERR|STDIN|DATA)\z/
                        && !grep { $_->operation eq 'Constant' && ( $_->const_type // '' ) eq 'glob' && ( $_->value // '' ) eq $name
                                   && grep { blessed($_) && $_->operation ne 'Print' } ( $_->consumers // [] )->@* } _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret}) ) {
                    out('a print to a handle opened nowhere, its value read') if $b->_value_read($s);
                    $ctl = $s;
                    next;
                }
                else {
                    $fd = { STDOUT => 1, STDERR => 2 }->{ $name =~ s/\A(?:main)?:://r }
                        // out('a print to a filehandle other than STDOUT or STDERR');
                }
            }
            elsif ( $b->selects ) { $b->reads_before($_) for $b->{fn}{passed}->@*; $fd = 'sel' }
            # (ITS VALUE, to a handle, is 1 where it was open for writing, else
            # undef: the last part's -- each says the same; to STDOUT or STDERR, 1)
            my $ok;
            my $put = sub ($str) {
                return $ok = $b->emit(op => 'FhPrint', type => 'i1', inputs => [ $to, $str ]) if $to;
                return $ok = $b->emit(op => 'PrintSel', type => 'i1', inputs => [$str]) if $fd eq 'sel';
                return $b->emit(op => 'Print', type => 'void', inputs => [$str], attr => { fd => $fd });
            };
            # One print of each argument, in order (perl prints the list); a
            # list's elements one after another ($, is "" until written).
            for my $in (@args) {
                # (a list B::SoN coerced to a string for print is printed as a list;
                # a copy: the loop variable aliases the Print's own inputs, and
                # assigning it rewrote the graph the fallback then lowered)
                my $x = $in;
                $x = $x->inputs->[0] if $x->operation eq 'Coerce' && blessed( $x->inputs->[0] ) && _is_list( $x->inputs->[0] );
                if (_is_list($x)) {
                    out('$, written') if $b->{writes_out_sep} //= scalar grep {
                        $_->operation =~ /\A(?:EntryWrite|LocalAlias)\z/ && grep { blessed($_) && $_->can('symbol') && ( $_->symbol // '' ) eq ',' } ( $_, $_->inputs->@* )
                    } _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret});
                    my $none = $b->const_str('');
                    $put->( $b->emit(op => 'Join', type => '%Str', inputs => [ $none, $b->array_of($x) ]) );
                    next;
                }
                $put->( $b->as($b->value($x), '%Str') );
            }
            # ITS VALUE is 1 (perl's print returns true): a block's last
            # statement, a try's catch.
            out('a print of nothing to a handle, its value read') if ( $to || $fd eq 'sel' ) && !$ok && $b->_value_read($s);
            # (perl's print to a handle not open for writing is undef)
            $b->{fn}{memo}{ refaddr($s) } = $ok
                ? $b->emit(op => 'Select', type => '%Slot', inputs => [ $ok, $b->as( $b->emit(op => 'Const', type => 'i64', attr => { value => 1 }), '%Slot' ), $b->emit(op => 'Undef', type => '%Slot') ])
                : $b->emit(op => 'Const', type => 'i64', attr => { value => 1 });
            $ctl = $s;
        }
        elsif ($op eq 'Loop') { $ctl = $b->loop($s) }
        # (undef: both arms left -- the loop, or for a merge on in it: a
        # continue block both a `next` and the body's end reach)
        elsif ($op eq 'If')   { $ctl = $b->if_stmt($s) // $b->full_jump // return undef }
        # A READ OF A TIED AGGREGATE PINNED where it runs (B::SoN): a FETCH,
        # FETCHSIZE or EXISTS call, made here, in order.
        elsif ($op eq 'RegexSubst' || $op eq 'Transliterate') { $b->regex_subst_stmt($s); push $b->{fn}{passed}->@*, $s; $ctl = $s }
        elsif ($op =~ /\A(?:Subscript|Count|Exists|PostfixDeref|FieldAccess|RegexMatch|Match|BitAnd|BitOr|BitXor|Complement|LeftShift|RightShift)\z/
               || $op eq 'Call' && $s->reads_state) {
            # (A WHOLE ARRAY THROUGH AN ELEMENT, COUNTED, read where B::SoN pinned
            # it -- `scalar @{ $h->{l} }`: one that is no array there stops, see
            # array_of. Read as a list it stays refused there.)
            local $b->{fn}{whole_stop} = $op eq 'PostfixDeref' && $s->is_array_deref
                && blessed( $s->inputs->[0] ) && $s->inputs->[0]->operation eq 'Subscript' && _only_counted($s);
            # (one of an element B::SoN knows is not there -- a missing key --
            # would only stop: perl's count is undef, or its die)
            out('a count of @{} over an element known undef')
                if $b->{fn}{whole_stop} && ( $s->inputs->[0]->stamp // '' ) eq 'Undef';   # static type
            # (A WHOLE AGGREGATE THROUGH A REFERENCE B::SoN pinned only to order
            # it, whose value nothing takes -- `my %p = %$h` reads B::SoN's copy
            # beside it -- is not made: its place is passed, what reads at it
            # reads there. See _stood_already.)
            # (A BLESS replaces what its reference is blessed into: a ref() or
            # a blessed() of an earlier version is made before it)
            $b->class_reads_settled if $op eq 'Call' && $s->blesses;
            # (AN ARRAY THROUGH A REFERENCE READ ONLY FOR ITS ELEMENTS -- an
            # item of the list a `my` array is made from, of [...], of a
            # print, a join, an `x` -- is its elements here: a copy, as a read
            # made before a store is (reads_before). What reads them is made
            # where it is first used, after a push or a call that changes the
            # array -- `my @l = (@{$h{a}}, 0); push @{$h{a}}, 3` gave `1 2 3 0`
            # -- fifth final audit, Q13. Read some other way, or both ways,
            # it is refused by name.)
            # (Its die is still perl's where it stands: what it reads through
            # is checked as a whole read is -- audit 8 R1, `my @c = @$n` of a
            # number, @c unread, lived.)
            if ( $op eq 'PostfixDeref' && ( $s->sigil // '' ) =~ /\A[\@%]\z/ && !$b->_value_read($s) ) {
                $b->{fn}{stood}{ refaddr($s) } = 1;
                if ( defined $s->line ) {
                    my $r = $b->as( $b->value( $s->inputs->[0] ), '%Slot' );
                    $s->sigil eq '@' ? $b->whole_deref( $s, $r ) : $b->whole_hash( $s, $r );
                }
            }
            elsif ( $op eq 'PostfixDeref' && $s->is_array_deref && ( my $uses = _element_uses($s) ) =~ /\A(?:elements|unknown)\z/ ) {
                out('an array through a reference made where it stands, read whole where it is not said (its elements, or the array)')
                    if $uses eq 'unknown';
                local $b->{fn}{snapshot} = refaddr($s);
                $b->value($s);
            }
            else { $b->value($s) }
            # (B::SoN'S COPY BESIDE A DEREF PERL MAY DIE IN is taken here, past
            # its die: left to its first use, or to a store after, it died
            # there -- past the end of the eval that caught this one.)
            if ( $op eq 'PostfixDeref' && defined $s->line ) {
                $b->value($_) for grep { $_->operation eq 'PostfixDeref' && !$_->is_pinned && $_->copy && ( $_->sigil // '' ) eq ( $s->sigil // '' )
                                         && refaddr( $_->inputs->[0] ) == refaddr( $s->inputs->[0] ) } +( $b->{fn}{readers}{ refaddr( $s->mem_in ) } // [] )->@*;
            }
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # A HANDLE'S open, close, readline, eof, select, where it stands. (A
        # format's formline, a tie OR untie -- every later access of the
        # container is the new metaobject's -- and a bless: Call::reads_state.)
        elsif ($op eq 'Call' && $s->does_handle_io) {
            $b->value($s);
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # A CHANGE TO AN ARRAY (push, unshift, shift, pop, splice).
        elsif ($op eq 'Call' && $s->mutates_array) {
            $b->array_stmt($s);
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # `my (...) = @_` PINNED (a call follows it): its reads are the
        # arguments already (args), nothing to store.
        elsif ($b->{fn}{args} && $s->is_args_list_assign) {
            $b->{fn}{argsarr} ? $b->list_args_assign($s) : $b->args_assign($s);
            $ctl = $s;
        }
        elsif ($op eq 'Assign') { $b->assign($s); push $b->{fn}{passed}->@*, $s; $ctl = $s }
        # A SLICE THROUGH A REFERENCE PINNED where it may die (B::SoN: no ARRAY
        # or HASH reference there -- audit 7, V7): made here, inside its eval,
        # whether or not its list is read. Through the wrong kind it stops.
        elsif ($op eq 'Slice') { $b->array_of($s); push $b->{fn}{passed}->@*, $s; $ctl = $s }
        # A REFERENCE TO AN ELEMENT, taken where it stands (B::SoN orders it on
        # the aggregate's memory: Ref's taken_where_it_stands): made here, in
        # order -- the element at its index or key now, made if it is not there.
        elsif ($op eq 'Ref' && $s->taken_where_it_stands) {
            out('a reference to what is no array or hash element') unless $s->is_element_ref || $s->is_hash_element_ref || $s->anon;   # (or a new scalar: made here)
            $s->each ? $b->array_of($s) : $b->value($s);
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # AN UNCAUGHT DIE: its message (a list joined) to STDERR, " at FILE
        # line N.\n" added where it does not end in a newline, and exit 255.
        # The block ends there: nothing after it in its arm runs.
        # A RETHROW (B::SoN, design B1): the end of a way out with no eval,
        # the restores walked before it -- on up, the dying flag still set.
        # A LEAVE (`last LABEL` ending the sub): the sub returns, and its
        # caller's Leave after the call goes to the block's end.
        elsif ($op eq 'Unwind' && defined $s->leave) {
            out('a leave outside a sub') unless $b->{fn}{in_func};
            $b->{fn}{cur}{term} = [ 'retval', $b->emit(op => 'Undef', type => '%Slot') ];
            $b->{fn}{cur}{dead} = 1;
            my $dead = $b->new_block('dead');
            $dead->{term} = ['unreachable'];
            $dead->{dead} = 1;
            $ctl = $s;
        }
        # A CALL'S LEAVE: its edge is the way on (the walk follows the chain).
        elsif ($op eq 'Leave') { $ctl = $s }
        elsif ($op eq 'Unwind' && $s->rethrow) {
            out('a rethrow outside a sub') unless $b->{fn}{in_func};
            $b->{fn}{cur}{term} = [ 'retval', $b->emit(op => 'Undef', type => '%Slot') ];
            $b->{fn}{cur}{dead} = 1;
            my $dead = $b->new_block('dead');
            $dead->{term} = ['unreachable'];
            $dead->{dead} = 1;
            $ctl = $s;
        }
        elsif ($op eq 'Unwind' && $b->dies_of_a_value($s)) { $ctl = $s }
        elsif ($op eq 'Unwind') {
            my @m = grep { blessed($_) } $s->inputs->@*;
            out('a die of a list') if grep { _is_list($_) } @m;
            my $msg = @m ? $b->as($b->value( shift @m ), '%Str') : $b->const_str('Died');
            $msg = $b->emit(op => 'Concat', type => '%Str', inputs => [ $msg, $b->as($b->value($_), '%Str') ]) for @m;
            my $at = ' at ' . ( $s->can('file') ? $s->file // '-' : '-' ) . ' line ' . ( $s->can('line') ? $s->line // 0 : 0 ) . ".\n";
            my $full = $b->emit(op => 'DieMsg', type => '%Str', inputs => [ $msg, $b->const_str($at) ]);
            if (my $f = ( $b->{fn}{evals} // [] )->[-1]) {
                # IN AN EVAL HERE: $@ is the message, and on to its catch.
                out('a die of another eval than the one open here') if defined $s->eval_id && $s->eval_id ne ( $f->{region}->eval_id // '' );
                # (its __DIE__ handler first, where the program has %SIG: the
                # runtime's die and unwind ask it themselves)
                $full = $b->emit(op => 'DieHook', type => '%Str', inputs => [$full])
                    if $b->special_containers->{'%SIG'};
                $b->emit(op => 'SetErr', type => 'void', inputs => [$full]);
                $b->topic_put_back($f);
                $b->{fn}{cur}{term} = [ 'br', $b->eval_catch($f) ];
            }
            elsif ($b->{has_eval} && $b->{fn}{in_func}) {
                # AN EVAL MAY BE OPEN UP THE CALLS: caught there (the dying flag
                # unwinds every caller), else perl's exit.
                $b->topic_put_back;
                $b->emit(op => 'DieUnwind', type => 'void', inputs => [$full]);
                $b->{fn}{cur}{term} = [ 'retval', $b->emit(op => 'Undef', type => '%Slot') ];
            }
            else {
                $b->emit(op => 'Die', type => 'void', inputs => [$full]);
                $b->{fn}{cur}{term} = ['unreachable'];
            }
            $b->{fn}{cur}{dead} = 1;
            # WHAT FOLLOWS A DIE never runs: it goes in a block of its own, no
            # way into it (in the die's block it ran before the branch: `eval {
            # die "b"; print "c" }` printed c).
            my $dead = $b->new_block('dead');
            $dead->{term} = ['unreachable'];
            $dead->{dead} = 1;
            $ctl = $s;
        }
        # exit: the process ends with the status (0 when none is given). Like
        # a die, nothing after it in its block runs.
        # shortcut: END blocks are not run (T2 refuses a program with one).
        elsif ($op eq 'Call' && $s->ends_program) {
            my ($x) = grep { blessed($_) } $s->inputs->@*;
            my $v = $x
                ? $b->as( $b->value($x), 'i64' )
                : $b->emit(op => 'Const', type => 'i64', attr => { value => 0 });
            $b->emit(op => 'Exit', type => 'void', inputs => [$v]);
            $b->{fn}{cur}{term} = ['unreachable'];
            $b->{fn}{cur}{dead} = 1;
            my $dead = $b->new_block('dead');
            $dead->{term} = ['unreachable'];
            $dead->{dead} = 1;
            $ctl = $s;
        }
        # A CELL MADE WHERE IT STANDS (B::SoN places a MakeCell on the chain, a
        # memory version): made where its value is first asked for (Values.pm),
        # by the version it was made at -- making a cell writes nothing.
        # (A FOREACH'S VARIABLE's is the element: taken here, at the top of the
        # pass, whatever a callee makes of the array before a closure is made)
        elsif ($op eq 'MakeCell') { $b->value($s) if $s->of_element; $ctl = $s }
        # A STORE THROUGH A CELL (a captured variable written): what it is
        # given, then the store into the variable's storage.
        elsif ($op eq 'CellWrite') {
            my ($cell, $val) = $s->inputs->@[0, 1];
            my $v = $b->as($b->value($val), '%Slot');
            my $ptr = $b->value($cell);
            $b->hash_reads_settled('a store to a captured variable');
            $b->emit(op => 'Store', type => 'void', inputs => [ $v, $ptr ]);
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # A CLASS'S CONSTRUCTOR (K::new, from its MOP): the new object, made
        # where it stands; each field of it set (perl's initfield) by its key.
        elsif ($op eq 'NewObject') {
            $b->value($s);
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        elsif ($op eq 'FieldInit') {
            my ($obj, $val) = $s->inputs->@[0, 1];
            my ($key) = $b->field_of($s);
            my $o = $b->as($b->value($obj), '%Slot');
            my $v = $b->as($b->value($val), '%Slot');
            $b->hash_reads_settled('a field set');
            $b->emit(op => 'HSet', type => 'void', inputs => [ $o, $b->const_str($key), $v ]);
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # A delete (or an exists) on the chain: made where it stands.
        elsif ($op =~ /\A(?:Delete|Exists)\z/ && ( $s->can('kind') ? $s->kind // '' : '' ) =~ /\Ahash(?:_slice)?\z/) {
            my @was = $op eq 'Delete' ? $b->saved_by_local( $s->inputs->@[ 0, 1 ] ) : ();   # (`delete local`: one a restore puts back)
            $b->hash_reads_settled('a delete') if $op eq 'Delete';
            if (@was) {
                out('a delete local of a slice') if $s->kind ne 'hash';
                $b->local_elem( \@was, $b->hash_of( $s->inputs->[0] ), $b->as( $b->value( $s->inputs->[1] ), '%Str' ), 0 );
            }
            $b->value($s);
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # map's `$_` FOR A CALLEE: its body reads the element itself; only code
        # reading the global $_ needs it -- none in the program, a no-op.
        # WHERE THE PROGRAM READS $_ (a sub called in the body), the global $_
        # is the element: a copy, stored here each pass -- sound only where
        # nothing writes $_ (perl's alias would write the element) -- and what
        # it held before put back when the loop ends (alias_saves).
        elsif ($op eq 'LocalAlias' && ( $s->can('name') ? $s->name // '' : '' ) eq '_') {
            if ($b->reads_topic || $b->topic_alias) {
                out('a $_ aliased where the program reads $_, outside a loop T2 restores it after') unless $b->{fn}{alias_restore};
                my $src = $s->inputs->[0];
                # (B::SoN's guarded reference to the element: the element)
                # (B::SoN's reference to the element, guarded or not: the element)
                $src = $src->inputs->[1] if blessed($src) && $src->operation eq 'TernaryExpr' && blessed( $src->inputs->[1] ) && $src->inputs->[1]->operation eq 'Ref';
                $src = $src->inputs->[0] if blessed($src) && $src->operation eq 'Ref';
                # (A QUIET LOOP -- its body, and all it calls, writes no $_
                # and stores into no element: topic_quiet -- $_ is a fresh
                # cell of a copy, which reads as perl's alias would)
                # (an element whose list holds no variable by its name --
                # `for ($x)`'s $x, stored by its name, is no element store)
                my $elem_of = blessed($src) && $src->operation eq 'Subscript' ? $src->inputs->[0] : undef;
                my $named_item = grep { $_->operation eq 'LexicalAccess' && ( $_->sigil // '$' ) eq '$' || $_->can('is_package_scalar') && $_->is_package_scalar } _listed_items($elem_of);
                # (A RANGE'S COUNTER -- `for (1 .. $n)`, the loop's own phi:
                # perl's $_ is a fresh temporary of it each pass, no variable's)
                my $counter = blessed($src) && $src->operation eq 'Phi' && $b->{fn}{loopx} && blessed( $src->region )
                    && blessed( $b->{fn}{loopx}{loop} ) && refaddr( $src->region ) == refaddr( $b->{fn}{loopx}{loop} );
                if ( $b->topic_alias && ( $counter || $b->{fn}{loopx} && $elem_of && !$named_item
                     && ( _grep_values($elem_of) && !$b->topic_written || $b->topic_quiet( $b->{fn}{loopx}{loop}, $src->kind // 'array' ) ) ) ) {
                    my $raw = $b->emit(op => 'Fresh', type => '%Slot', inputs => [ $b->as( $b->value($src), '%Slot' ) ]);
                    $b->emit(op => 'GStore', type => 'void', inputs => [$raw], attr => { global => $b->global_named('my::0topic') });
                }
                elsif ($b->topic_alias) {
                    # (ALIASED: what $_ is now, as @_ holds an argument -- an
                    # element alias, a variable's cell, a literal read-only,
                    # a temporary's fresh cell; one perl aliases and T2
                    # cannot reach is refused there)
                    # B::SoN SEES NO WRITE THROUGH $_ to what it aliases: an
                    # item of a list written out it may have folded (`for
                    # ($x)`: $x read as its constant after), and a read of
                    # $_ it folds to the element, at a version before a sub
                    # that writes $_ ran. Refused, both.
                    my $c = blessed($src) && $src->operation eq 'Subscript' ? $src->inputs->[0] : undef;
                    out('a $_ aliased to an item of a list written out, where the program writes $_ (B::SoN may have folded the item)')
                        if $b->topic_written && blessed($c) && $c->operation eq 'ArrayLiteral' && !defined $c->symbol;
                    out('a read of $_ B::SoN folds to the element it aliases, where the program writes $_ (B::SoN sees no write through $_)')
                        if $b->topic_written && blessed($c) && grep {
                            my $o = $_;
                            blessed($o) && refaddr($o) != refaddr($src) && $o->operation eq 'Subscript' && ( $o->kind // 'array' ) eq ( $src->kind // 'array' )
                                && blessed( $o->inputs->[1] ) && blessed( $src->inputs->[1] ) && refaddr( $o->inputs->[1] ) == refaddr( $src->inputs->[1] )
                                && grep { blessed($_) && $_->operation ne 'Ref' } ( $o->consumers // [] )->@*
                        } ( $c->consumers // [] )->@*;
                    my $raw = do { local $b->{fn}{alias_strict} = 1; local $b->{fn}{alias_refs} = 0; $b->arg_alias($src) };
                    $b->emit(op => 'GStore', type => 'void', inputs => [$raw], attr => { global => $b->global_named('my::0topic') });
                }
                else { $b->emit(op => 'GStore', type => 'void', inputs => [ $b->as( $b->value($src), '%Slot' ) ], attr => { global => $b->global_named('main::_') }) }
            }
            $ctl = $s;
        }
        # A `local` ON AN ELEMENT ENDS: what it held put back (local_elem).
        elsif ($op eq 'ElemRestore' && ( $s->kind // '' ) eq 'hash') { $b->elem_restore($s); push $b->{fn}{passed}->@*, $s; $ctl = $s }
        # `package X;` names the package code after it is in: nothing T2 reads.
        elsif ($op eq 'PackageMark') { $ctl = $s }
        # A CHOICE PINNED WHERE IT RUNS (B::SoN pins one that reads memory, `$n
        # > 1 ? ... : ...` of a package scalar): its value made here, in order.
        # (A FOREACH ALIAS'S GUARDED REFERENCE is never made: its deref is the element.)
        elsif ($op eq 'TernaryExpr') { $b->value($s) unless $s->is_alias_guard; push $b->{fn}{passed}->@*, $s; $ctl = $s }
        # (and its bare one, over the foreach's own list: likewise)
        elsif ($op eq 'Ref' && $s->is_alias_ref) { push $b->{fn}{passed}->@*, $s; $ctl = $s }
        # A READ OF $@ ON THE CHAIN is made where it stands: a caught die sets
        # $@ with no store in the graph, so only its place orders it.
        # (B::SoN gives two reads of $@ around a caught die one version, and
        # the pipeline makes them one node: what is made from the first stands
        # for both -- the outer eval's message printed the inner's, "in" for
        # "out". Forgetting it would make a value saved from the first, used
        # later, read the second. A $@ read already made is refused here.)
        elsif ($op eq 'EntryDef' && $s->is_package_scalar) {
            out('a $@ read B::SoN made one node with an earlier one') if $s->symbol eq '@' && $b->{fn}{memo}{ refaddr($s) };
            $b->value($s);
            $ctl = $s;
        }
        # A `local $!` OR `local $?` (its write, and its restore) where the
        # program reads neither but to put it back: no value of it is ever
        # seen, so it is nothing (Test::Chalk's lives). T2 has no errno or
        # child status; a real read of one is refused where it is made.
        elsif ($op eq 'EntryWrite' && $b->_errno_or_status_unread( $s->inputs->[0] )) { $ctl = $s }
        # A SCALAR WHOSE METAOBJECT IS CHALK'S ($$, $!, $/) WRITTEN: its STORE.
        # A `local` of one (docs/plans/2026-12-16, "saves and restores the
        # slot's value"): what its FETCH answers first is the save -- each
        # `\$x` at this store's memory holds it, as for a package scalar --
        # then the STORE; ITS RESTORE (a bind of the name to that save) is a
        # STORE of the save.
        elsif ($op =~ /\A(?:EntryWrite|LocalAlias)\z/ && grep { $_ isa Chalk::IR::Node && $_->operation eq 'EntryDef' && $_->metaobject_class && ( $_->sigil // '' ) eq '$' } $s->inputs->[0]) {
            my $t = $s->inputs->[0];
            my $local = $s->can('local') && $s->local;
            my $binds = $s->can('binds') && $s->binds;
            my $restore = $binds && _restores_metaobject( $t, $s->inputs->[1] );
            out( 'a local of $' . $t->symbol ) if $op eq 'LocalAlias' || $binds && !$restore;
            my $val;
            if ($restore) {
                $b->reads_before($_) for $b->{fn}{passed}->@*;
                $val = $b->{fn}{agg_save}{ refaddr( $s->inputs->[1] ) } // out( 'a local of $' . $t->symbol . ' restored with no save made' );
            }
            else {
                _metaobject_store_known( $t, $s->inputs->[1] );
                $val = $b->as( $b->value( $s->inputs->[1] ), '%Slot' );
                $b->reads_before($_) for $b->{fn}{passed}->@*;
                if ($local) {
                    my $mem = $s->mem_in;
                    my $saved;
                    for my $r ( grep { blessed($_) && _restores_metaobject( $t, $_ ) } _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ) ) {
                        next unless blessed( $r->inputs->[0]->mem_in ) && blessed($mem) && refaddr( $r->inputs->[0]->mem_in ) == refaddr($mem);
                        $saved //= $b->special_load($t);
                        $b->{fn}{agg_save}{ refaddr($r) } //= $saved;
                    }
                }
            }
            $b->special_store( $t, $val );
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # ONE OF PERL'S SPECIAL SCALARS OF THE RUN WRITTEN ($^W, $^O, $^T, $^):
        # each changes what perl does (its warnings, a handle's format) --
        # refused by name.
        elsif ($op =~ /\A(?:EntryWrite|LocalAlias)\z/ && grep { $_ isa Chalk::IR::Node && $_->operation eq 'EntryDef' && $_->special_scalar } $s->inputs->[0]) {
            my $k = $s->inputs->[0]->special_scalar;
            out( 'a write to ' . { warnings_switch => q{$^W (perl's warnings switch)}, os_name => '$^O', start_time => '$^T', format_top_name => q{$^ (a handle's top-of-page format name)} }->{$k} );
        }
        # A GLOB'S CODE SLOT WRITTEN (`*name = sub {...}`): the sub put in its
        # package's run-time stash, here (glob_code_write).
        elsif ($op eq 'EntryWrite' && $s->inputs->[0] isa Chalk::IR::Node && $s->inputs->[0]->operation eq 'EntryDef' && ( $s->inputs->[0]->sigil // '' ) eq '&') {
            $b->glob_code_write($s);
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # A `local` OF A PACKAGE SCALAR (B::SoN, design B section 4): the name
        # bound to a new scalar holding the value. The scalar it was bound to
        # is what a save (`\$x` at this store's memory) holds, made first;
        # THE RESTORE (a bind of the name to that save) puts it back.
        elsif ($op eq 'EntryWrite' && $s->can('local') && $s->local && $b->bound_scalar( $s->inputs->[0] )) {
            my $t = $s->inputs->[0];
            my $val = $b->as($b->value($s->inputs->[1]), '%Slot');
            $b->hash_reads_settled('a package store');
            $b->reads_before($_) for $b->{fn}{passed}->@*;
            my $mem = $s->mem_in;
            for my $r ( grep { blessed($_) && $_->operation eq 'Ref' } _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret}) ) {
                my $in = $r->inputs->[0];
                next unless blessed($in) && $in->is_package_scalar && $b->global_of($in) eq $b->global_of($t)
                    && blessed( $in->mem_in ) && blessed($mem) && refaddr( $in->mem_in ) == refaddr($mem);
                $b->{fn}{agg_save}{ refaddr($r) } //= $b->emit(op => 'SRef', type => '%Slot', inputs => [ $b->scalar_addr($t) ]);
            }
            $b->emit(op => 'GStore', type => 'void', inputs => [ $b->emit(op => 'Fresh', type => '%Slot', inputs => [$val]) ],
                attr => { global => $b->global_named( 'bind::' . $t->qualified_name ) });
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        elsif ($op eq 'EntryWrite' && $s->binds && $b->bound_scalar( $s->inputs->[0] ) && _is_restore_of($b, $s)) {
            my $t = $s->inputs->[0];
            my $r = $s->inputs->[1];
            my $slot = $b->{fn}{agg_save}{ refaddr($r) } // out('a local scalar restored with no save made');
            $b->reads_before($_) for $b->{fn}{passed}->@*;
            $b->emit(op => 'GStore', type => 'void', inputs => [$slot], attr => { global => $b->global_named( 'bind::' . $t->qualified_name ) });
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # A GLOB BIND OF A PACKAGE SCALAR (`*x = \EXPR`): the name bound to the
        # scalar EXPR refers to, as a local binds it -- never the reference
        # stored into $x (audit 4, X2: SCALAR(0x...) for perl's 42).
        elsif ($op eq 'EntryWrite' && $s->binds && ( $s->inputs->[0] isa Chalk::IR::Node && $s->inputs->[0]->is_package_scalar )) {
            my ( $t, $r ) = $s->inputs->@*;
            out('a glob bind of a package scalar that is not bound by name (the topic, or what is no reference)')
                unless $b->bound_scalar($t) && blessed($r) && ( $r->operation eq 'Ref' || ( $r->operation eq 'Constant' && ( $r->const_type // '' ) eq 'ref' ) );
            # (to a literal: perl's scalar is the literal itself, read-only --
            # a store through the name dies, as through a reference to it)
            my $ref = $r->operation eq 'Constant' ? $b->ro_literal_ref( $s, $r ) : $b->as( $b->value($r), '%Slot' );
            $b->hash_reads_settled('a package store');
            $b->reads_before($_) for $b->{fn}{passed}->@*;
            $b->emit(op => 'GStore', type => 'void', inputs => [$ref], attr => { global => $b->global_named( 'bind::' . $t->qualified_name ) });
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # A PACKAGE SCALAR WRITTEN: what it held is read first, then stored.
        elsif ($op eq 'EntryWrite' && ( $s->inputs->[0] isa Chalk::IR::Node && $s->inputs->[0]->is_package_scalar )) {
            out('a local') if $s->can('local') && $s->local;
            my $val = $b->as($b->value($s->inputs->[1]), '%Slot');
            # (a store to $@ -- an eval clears it where its body ends -- changes
            # no read but of $@: the others wait, made where they are used)
            my $err = $s->inputs->[0]->symbol eq '@' && ( $s->inputs->[0]->package // 'main' ) eq 'main';
            $b->hash_reads_settled('a package store', $err ? sub ($r) { $r->operation eq 'EntryDef' && ( $r->symbol // '' ) eq '@' } : undef);
            if ( $b->is_topic( $s->inputs->[0] ) && $b->topic_alias ) {
                # (through $_'s alias: the element it is, perl's die on a literal)
                my $at = $b->deref_at( $s->inputs->[0] );
                my $line = $s->can('line') && defined $s->line ? $s : undef;
                $at = $b->deref_at($line) if $line;
                $b->emit(op => 'AliasStore', type => 'void', inputs => [ $b->topic_raw, $val ], attr => { msg => $at->{msg}, id => $at->{id} });
            }
            elsif ( $b->bound_scalar( $s->inputs->[0] ) && $b->literal_bound( $s->inputs->[0] ) ) {
                # (a name a glob bind may give a literal: perl's die on its store --
                # which an eval would catch where the wire gives the store no way out)
                out('a store to a name a glob bind may give a literal, in a program with an eval')
                    if grep { $_->operation eq 'Region' && $_->can('eval_id') && defined $_->eval_id }
                        _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ),
                        map { $_->graph ? $_->graph->component : () } map { $_->methods } $b->{mop} ? $b->{mop}->classes : ();
                my $at = $b->deref_at( $s->can('line') && defined $s->line ? $s : $s->inputs->[0] );
                $b->emit(op => 'AliasStore', type => 'void', attr => { msg => $at->{msg}, id => $at->{id} },
                    inputs => [ $b->emit(op => 'SRef', type => '%Slot', inputs => [ $b->scalar_addr( $s->inputs->[0] ) ]), $val ]);
            }
            else { $b->mop_store( $b->scalar_addr( $s->inputs->[0] ), $val ) }
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # `local @a` / `local %h` (B::SoN's glob binds): THE SWAP puts a fresh
        # aggregate in the global, the old one's reference saved first for
        # THE RESTORE, which puts that back. A reference taken to the old one
        # keeps its contents; a sub called inside the scope sees the new one.
        elsif ($op eq 'EntryWrite' && $s->binds && ( $s->inputs->[0] isa Chalk::IR::Node && $s->inputs->[0]->is_package_aggregate )) {
            my ($t, $v) = $s->inputs->@*;
            my $mem = $s->mem_in;
            my $h = $t->sigil eq '%';
            # (A REFERENCE TO THE NAME, taken at no memory version: which of
            # the two aggregates it refers to is where perl takes it, and the
            # wire does not say where that is -- T2 makes it at its first use,
            # or looks through it to the name -- fifth final audit, Q7)
            # (One only stored -- `$r = \@a` into a variable kept in memory --
            # is taken where the store stands, which is perl's.)
            out('a reference to a package array or hash a `local` swaps, taken at no memory version (which of the two it refers to is not said)')
                if grep { blessed($_) && $_->operation eq 'Ref' && $b->swapped_place( $_->inputs->[0] ) && _pkg_agg_name( $_->inputs->[0] ) eq _pkg_agg_name($t)
                          && !_only_stored($_) }
                    _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret});
            $b->hash_reads_settled('a local');
            $b->reads_before($_) for $b->{fn}{passed}->@*;
            my $slot;
            if (blessed($v) && $v->operation =~ /\A(?:ArrayLiteral|HashLiteral)\z/ && !$v->inputs->@* && !$v->stored_whole_into) {
                # the save: a Ref over a read of this name at this store's memory version
                for my $r ( grep { blessed($_) && $_->operation eq 'Ref' } _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret}) ) {
                    my $in = $r->inputs->[0];
                    next unless ( $in isa Chalk::IR::Node && $in->is_package_aggregate ) && _pkg_agg_name($in) eq _pkg_agg_name($t)
                        && blessed( $in->mem_in ) && refaddr( $in->mem_in ) == refaddr($mem);
                    my $old = $b->pkg_agg($in);
                    $b->{fn}{agg_save}{ refaddr($r) } = $h ? $old : $b->emit(op => 'ARef', type => '%Slot', inputs => [$old]);
                }
                $slot = $h ? $b->emit(op => 'HNew', type => '%Slot')
                           : $b->emit(op => 'ARef', type => '%Slot', inputs => [ $b->emit(op => 'NewArray', type => '%Array*') ]);
            }
            elsif (blessed($v) && $v->operation eq 'Ref') {
                $slot = $b->{fn}{agg_save}{ refaddr($v) } // out('a local aggregate restored with no save made');
            }
            else { out('a glob bind of a package aggregate') }
            $b->emit(op => 'GStore', type => 'void', inputs => [$slot], attr => { global => $b->global_named( _pkg_agg_name($t) ) });
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # A PACKAGE ARRAY OR HASH STORED WHOLE (`@a = LIST`): its one aggregate
        # refilled in place -- a reference taken to it sees the new contents.
        elsif ($op eq 'EntryWrite' && ( $s->inputs->[0] isa Chalk::IR::Node && $s->inputs->[0]->is_package_aggregate ) && blessed($s->inputs->[1])
               && $s->inputs->[1]->operation =~ /\A(?:ArrayLiteral|HashLiteral)\z/) {
            out('a local') if $s->can('local') && $s->local;
            my ($t, $v) = $s->inputs->@*;
            my $h = $t->sigil eq '%';
            my $list = $b->emit(op => 'NewArray', type => '%Array*');
            for my $e (grep { blessed($_) } $v->inputs->@*) {
                if (_is_list($e)) { $b->emit(op => 'AAppend', type => 'void', inputs => [ $list, $b->array_of($e) ]) }
                else { $b->emit(op => 'APush', type => 'void', inputs => [ $list, $b->as($b->value($e), '%Slot') ]) }
            }
            $b->hash_reads_settled('a package store');
            $b->reads_before($_) for $b->{fn}{passed}->@*;
            $b->emit(op => $h ? 'HAssign' : 'AAssign', type => 'void', inputs => [ $b->pkg_agg($t), $list ]);   # where it stands: a local may have swapped it
            push $b->{fn}{passed}->@*, $s;
            $ctl = $s;
        }
        # `@X::ISA = (...)`: the run-time MOP's parents of X, replaced.
        elsif ($op eq 'EntryWrite' && $b->isa_write($s)) { $ctl = $s }
        # A `my @a` PINNED WHERE IT RUNS (B::SoN pins one in a loop body or an
        # arm): a fresh array there, each time control reaches it.
        elsif ($op eq 'ArrayLiteral' && ( $s->stamp // '' ) =~ /\A(?:Array|ArrayRef)\z/) { $b->value($s); $ctl = $s }   # static type
        # A `{...}` PINNED WHERE IT RUNS: a fresh hash there, each time.
        elsif ($op eq 'HashLiteral' && ( $s->stamp // '' ) eq 'HashRef') { $b->value($s); $ctl = $s }   # static type
        # A `my %h = (...)` LIST PINNED where it runs: made by the assign that
        # stores it into its hash, in place. A `my %g` PINNED where it runs
        # (B::SoN: `my %g = %h` of a hash the program writes, its pairs read
        # there; one in a loop body or an arm) is made there.
        elsif ($op eq 'HashLiteral' && ( $s->stamp // '' ) eq 'Hash') { $b->value($s) if defined $s->symbol; $ctl = $s }
        # A chdir OR A require is made where it stands (the next -d reads its cwd).
        elsif ($op eq 'Call' && $s->changes_state) { $b->value($s); $ctl = $s }
        # `defined &{EXPR}` asks the stash where it stands (a glob assignment may define the sub).
        elsif ($op eq 'Call' && ( $s->builtin_kind // '' ) =~ /\A(?:sub_defined|overloaded_op)\z/) { $b->value($s); $ctl = $s }
        # A lock is a no-op without threads (its operand the variable, not a value).
        elsif ($op eq 'Call' && $s->does_nothing_unthreaded) { $ctl = $s }
        # `$#a = N` where it stands: the array resized (t2_aset_len).
        elsif ($op eq 'Call' && ( $s->builtin_kind // '' ) eq 'sets_last_index') {
            my @a = grep { blessed($_) } $s->inputs->@*;
            $b->emit(op => 'ASetLen', type => 'void', inputs => [ $b->array_of( $a[0] ), $b->as( $b->value( $a[1] ), 'i64' ) ]);
            $b->{fn}{memo}{ refaddr($s) } = $b->value( $a[1] );
            $ctl = $s;
        }
        # A FOUR-ARGUMENT substr (an lvalue substr, an s/// into one): its part
        # replaced in the `my` scalar where it stands.
        elsif ($op eq 'Call' && ( $s->builtin_kind // '' ) eq 'piece') { $b->substr_write($s); $ctl = $s }
        # A printf WHERE IT STANDS: its format's string printed (printf_stmt).
        elsif ($op eq 'Call' && ( $s->builtin_kind // '' ) eq 'prints_formatted') { $b->printf_stmt($s); $ctl = $s }
        # A DIVISION OR A MODULUS PINNED WHERE IT RUNS (B::SoN pins one whose
        # divisor may be zero): made here, so its die is where perl's is --
        # before the print that follows it, inside the eval it stands in --
        # and not at its value's first use. It reads no memory: nothing waits
        # on it.
        elsif ($op eq 'Divide' || $op eq 'Modulo') { $b->value($s); $ctl = $s }
        # A GROUP OF THE MATCH AN `&&` RAN IN ITS OWN BLOCK, read there to be
        # carried out to where the && is known true (B::SoN's _pin_arm_captures)
        elsif ($op eq 'RegexCapture') { $b->carried_capture($s); $ctl = $s }
        # A SHIFT OF @_ BOUND TO AN ARGUMENT is on the chain for its order; its
        # value is the argument. A direct call is made where it stands, and so
        # is a method named by a value (`$o->$m()`): what it does, it does here.
        elsif ($op eq 'Call' && ( $b->{fn}{args}{ refaddr($s) } || $s->is_sub_call )) {
            # (AN ARRAY OR HASH THROUGH A REFERENCE HANDED TO IT beside a later
            # argument that is a call: perl takes its elements, aliased, before
            # that call runs, which may change it; T2 hands the aggregate --
            # `f(@$o, c())` with c pushing gave `1 9 0` for `1 0`, fifth final
            # audit, Q13)
            out('an array or hash through a reference handed to a sub beside a later call that may change it (perl takes its elements before the call)')
                if $s->is_sub_call && _whole_deref_beside_a_later_call($s);
            $b->value($s);
            push $b->{fn}{passed}->@*, $s;   # B::SoN versions memory at a call
            $ctl = $s;
        }
        else { out("a statement $op" . ( $op eq 'Call' ? ' ' . ( $s->dispatch_kind // '' ) . ' ' . ( $s->name // '' ) : '' )) }
    }
    return $ctl;
}

# dies_of_a_value($Unwind) -> true when made here: a die of one value that
# may be a reference, on wire v2's `eval` profile (its Exc's value is the
# exception in flight, a Slot). What it leaves in $@ is the reference itself,
# or the value's message with its site (t2_die_value); stored there in an
# eval open here, else up the calls or perl's exit, as a die of a message is.
# Its __DIE__ handler would be handed a string: refused where %SIG is used.
# _errno_or_status_unread($target) -> true when $target is main's $! or $?
# and every read of it in the program only puts it back: each EntryDef of it
# is used as a value nowhere but as a write's target, or as what a write to
# it stores (a `local`'s restore).
sub _errno_or_status_unread ($b, $t) {
    return 0 unless blessed($t) && $t->operation eq 'EntryDef' && ( $t->sigil // '' ) eq '$'
        && ( $t->symbol // '' ) =~ /\A[!?]\z/ && ( $t->package // 'main' ) eq 'main';
    my $sym = $t->symbol;
    return $b->{errno_unread}{$sym} //= do {
        my $same = sub ($x) { blessed($x) && $x->operation eq 'EntryDef' && ( $x->symbol // '' ) eq $sym && ( $x->sigil // '' ) eq '$' };
        my $ok = 1;
        for my $d ( grep { $same->($_) } Chalk::Target::LLVM::Builder::_all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ) ) {
            for my $u ( $d->consumers->@* ) {
                my @in = $u->inputs->@*;
                next unless grep { blessed($_) && refaddr($_) == refaddr($d) } map { ref $_ eq 'ARRAY' ? @$_ : $_ } @in;   # (its value, not its memory)
                next if $u->operation eq 'EntryWrite' && $same->( $in[0] );   # (its target, or what is put back into it)
                $ok = 0;
            }
        }
        $ok;
    };
}

sub dies_of_a_value ($b, $s) {
    my @m = grep { blessed($_) } $s->inputs->@*;
    return 0 unless @m == 1 && !_is_list( $m[0] ) && $m[0]->operation ne 'Constant'
        && ( $m[0]->stamp // '' ) !~ /\A(?:Str|Int|Num|Boolean)\z/;   # static type
    out('a die of what may be a reference, where %SIG is in use') if $b->special_containers->{'%SIG'};
    my $at = ' at ' . ( $s->can('file') ? $s->file // '-' : '-' ) . ' line ' . ( $s->can('line') ? $s->line // 0 : 0 ) . ".\n";
    my $v = $b->emit(op => 'DieValue', type => '%Slot', inputs => [ $b->as( $b->value( $m[0] ), '%Slot' ), $b->const_str($at) ]);
    if ( my $f = ( $b->{fn}{evals} // [] )->[-1] ) {
        out('a die of another eval than the one open here') if defined $s->eval_id && $s->eval_id ne ( $f->{region}->eval_id // '' );
        $b->emit(op => 'SetErrSlot', type => 'void', inputs => [$v]);
        $b->topic_put_back($f);
        $b->{fn}{cur}{term} = [ 'br', $b->eval_catch($f) ];
    }
    elsif ( $b->{has_eval} && $b->{fn}{in_func} ) {
        $b->topic_put_back;
        $b->emit(op => 'DieUnwindSlot', type => 'void', inputs => [$v]);
        $b->{fn}{cur}{term} = [ 'retval', $b->emit(op => 'Undef', type => '%Slot') ];
    }
    else {
        $b->emit(op => 'DieSlot', type => 'void', inputs => [$v]);
        $b->{fn}{cur}{term} = ['unreachable'];
    }
    $b->{fn}{cur}{dead} = 1;
    my $dead = $b->new_block('dead');
    $dead->{term} = ['unreachable'];
    $dead->{dead} = 1;
    return 1;
}

# EVAL FRAMES. B::SoN's block eval (and try): `$@ = ""` stored before it, its
# body on the chain after the node eval_entry names, and a Region (eval_id)
# its join, where the body's end and its catch meet (wire v2's `eval`
# profile). The body opens a frame: a die in it stores $@ and branches to its
# way out (exc_block); a call in it that comes back dying (the flag a die in
# a sub sets) does too. @t2_eval_depth counts the evals open at run time: a
# die where none is exits.
sub open_eval ($b, $ctl) {
    my $r = $b->{fn}{eval_at}{ refaddr($ctl) } or return;
    return if $b->{fn}{eval_opened}{ refaddr($r) }++;
    out('an eval whose body makes a value that may die') if $r->can('eval_may_die') && $r->eval_may_die;
    # IN ITS CALLER'S CONTEXT (B::SoN's runtime: no copy of the sub for a
    # context) a caught die gives undef or the empty list, by the caller's.
    # In list context, the empty list (close_eval); in scalar context, undef.
    out('an eval in its caller\'s context') if defined $r->eval_want && $r->eval_want !~ /\A(?:list|scalar|void)\z/;
    $b->hash_reads_settled('an eval');
    $b->emit(op => 'EvalEnter', type => 'void');
    push $b->{fn}{evals}->@*, { region => $r, depth => $b->{fn}{depth} // 0, start => $b->{fn}{cur}, made_before => { map { ( $_ => 1 ) } keys $b->{fn}{memo}->%* },
                            excs => [], passed => [ ( $b->{fn}{passed} // [] )->@* ] };
}

sub eval_catch ($b, $f) {
    return $b->exc_block($f);
}

# eval_region_after($ctl) -> the open eval's Region when $ctl is its body's end.
sub eval_region_after ($b, $ctl) {
    my $f = ( $b->{fn}{evals} // [] )->[-1] or return;
    my $r = $f->{region};
    return ( grep { blessed($_) && refaddr($_) == refaddr($ctl) } $r->inputs->@* ) ? $r : undef;
}

# exc_block($f) -> the block a die of the statement being lowered goes to, in
# an eval on wire v2's `eval` profile: its Exc's, made once, the values made
# so far its values (close_eval walks the restores on it, to the catch).
sub exc_block ($b, $f) {
    my $s = $b->{fn}{stmt};
    my ($x) = blessed($s) ? grep { blessed($_) && $_->operation eq 'Exc' && refaddr( $_->inputs->[0] ) == refaddr($s) } ( $s->consumers // [] )->@* : ();
    out( 'a die in an eval where the wire gives it no way out (' . ( blessed($s) ? $s->operation : 'no statement' ) . ')' ) unless $x;
    my ($e) = grep { refaddr( $_->{exc} ) == refaddr($x) } $f->{excs}->@*;
    return $e->{block} if $e;
    my $here = $b->{fn}{cur};
    my $before = scalar $b->{fn}{blocks}->@*;   # (the blocks made before its dying branch)
    my $blk  = $b->new_block('exc');
    $b->{fn}{cur} = $here;
    push $f->{excs}->@*, { exc => $x, block => $blk, before => $before, memo => { $b->{fn}{memo}->%* }, stood => { ( $b->{fn}{stood} // {} )->%* }, passed => [ ( $b->{fn}{passed} // [] )->@* ] };
    return $blk;
}

# _common(@preds) -> the memo every pred has, value for value: what was made
# before they parted (a value one made alone does not reach the merge).
sub _common_memo (@preds) {
    my $m = $preds[0]{memo};
    my $same = sub ( $x, $y ) { ref $x ? ref $y && refaddr($x) == refaddr($y) : !ref $y && ( $x // '' ) eq ( $y // '' ) && defined $x == defined $y };
    return { map { ( $_ => $m->{$_} ) } grep { my $k = $_; !grep { !exists $_->{memo}{$k} || !$same->( $_->{memo}{$k}, $m->{$k} ) } @preds } keys $m->%* };
}

# _common_passed(@preds) -> the memory versions every pred passed, in order.
sub _common_passed (@preds) {
    my @p = $preds[0]{passed}->@*;
    my $n = @p;
    for my $q (@preds) {
        my $i = 0;
        $i++ while $i < $n && $i < $q->{passed}->@* && refaddr( $q->{passed}[$i] ) == refaddr( $p[$i] );
        $n = $i;
    }
    return [ @p[ 0 .. $n - 1 ] ];
}

# close_eval($join, $end) -> the join, made (wire v2's `eval` profile). Its ways in are the body's end ($end; undef where the body died)
# and its catch's: each Exc's block (exc_block) runs the restores on its edge
# to the catch Region, where the evals open at run time and the dying flag are
# put back and the edges' values merge (the exception each read); the $@ store
# after it is the producer's. A value the body made past what all ways in
# share is not seen after the join (a die may skip it; see value).
sub close_eval ($b, $r, $end) {
    my $f = $b->{fn}{evals}[-1];
    out('an eval closed at another depth') if ( $b->{fn}{depth} // 0 ) != $f->{depth};
    pop $b->{fn}{evals}->@*;
    my $body_memo = $b->{fn}{memo};
    my ( @preds, $body );
    if ( !$b->{fn}{cur}{dead} ) {
        # (its end: an eval left normally; $@ is cleared by the producer's store)
        $b->emit(op => 'EvalLeave', type => 'void');
        push @preds, $body = { block => $b->{fn}{cur}, memo => $b->{fn}{memo}, stood => $b->{fn}{stood}, passed => $b->{fn}{passed}, end => $end };
    }
    my ( $catch, @cpreds );
    my $died_outside = $b->{fn}{died_here};
    local $b->{fn}{died_here} = { ( $died_outside // {} )->%* };   # (on the way out, to the catch's end)
    for my $e ( $f->{excs}->@* ) {
        local $b->{fn}{memo}   = $e->{memo};
        local $b->{fn}{stood}  = $e->{stood};
        local $b->{fn}{passed} = $e->{passed};
        $b->{fn}{cur} = $e->{block};
        # (what died, made before its dying branch: a call's value, read on
        # the body's way only, is there too)
        my $t = $e->{exc}->inputs->[0];
        # (ONE MADE PAST ITS DYING BRANCH -- a deref's pairs, made after its
        # die check -- is not there: a read of it on this way is refused by
        # name in value, not made of a value lli rejects -- audit 7, tf56)
        if ( exists $body_memo->{ refaddr($t) } ) {
            my $m = $body_memo->{ refaddr($t) };
            my $made_before = !blessed($m) || grep { refaddr($_) == refaddr($m) } map { $_->{nodes}->@* } $b->{fn}{blocks}->@[ 0 .. $e->{before} - 1 ];
            if ($made_before) { $b->{fn}{memo}{ refaddr($t) } //= $m }
            else              { $b->{fn}{died_here}{ refaddr($t) } = 1 }
        }
        # (the exception in flight: read before a restore of $@ puts back what it held)
        $b->{fn}{memo}{ refaddr( $e->{exc} ) } = $b->emit(op => 'GLoad', type => '%Slot', attr => { global => '@t2_err' });
        my $at = $b->walk( $e->{exc} );
        my ($c) = grep { blessed($_) && $_->operation eq 'Region' && $_->catch && grep { blessed($_) && refaddr($_) == refaddr($at) } $_->inputs->@* } ( $at->consumers // [] )->@*;
        out('an exceptional edge that reaches no catch of its eval') unless $c && ( $c->eval_id // '' ) eq ( $r->eval_id // '' ) && ( !$catch || refaddr($catch) == refaddr($c) );
        $catch = $c;
        push @cpreds, { block => $b->{fn}{cur}, memo => $b->{fn}{memo}, stood => $b->{fn}{stood}, passed => $b->{fn}{passed}, end => $at };
    }
    my $from_catch;
    if (@cpreds) {
        my ( $blk, $memo ) = $b->merge_at( $catch, 'catch', _common_memo(@cpreds), @cpreds );
        local $b->{fn}{memo}   = $memo;
        local $b->{fn}{stood}  = { ( $b->{fn}{stood} // {} )->%* };
        local $b->{fn}{passed} = _common_passed(@cpreds);
        $b->{fn}{cur} = $blk;
        $b->emit(op => 'EvalLeave', type => 'void');
        $b->emit(op => 'ClearDying', type => 'void');
        push $b->{fn}{passed}->@*, $catch, $catch->memory_phis;
        my $at = $b->walk($catch);
        out('an eval whose catch does not reach its join') unless grep { blessed($_) && refaddr($_) == refaddr($at) } $r->inputs->@*;
        push @preds, $from_catch = { block => $b->{fn}{cur}, memo => $b->{fn}{memo}, stood => $b->{fn}{stood}, passed => $b->{fn}{passed}, end => $at };
    }
    my @ways = $r->inputs->@*;
    my @pred_of = map { my $in = $_; my ($i) = grep { blessed($in) && refaddr( $preds[$_]{end} ) == refaddr($in) } 0 .. $#preds; $i } @ways;
    # (a way in neither the body's live end nor the catch's: a return in the
    # body, or the body's end where it died)
    out('an eval whose body returns') if grep { !defined $pred_of[$_] && !( !$body && defined $end && blessed( $ways[$_] ) && refaddr( $ways[$_] ) == refaddr($end) ) } 0 .. $#ways;
    my @phis = grep { $_->operation eq 'Phi' && blessed( $_->region ) && refaddr( $_->region ) == refaddr($r) && !$_->memory } ( $r->consumers // [] )->@*;
    my %seen;
    @phis = grep { !$seen{ refaddr($_) }++ && !_only_restores($_) } @phis;
    # NO WAY TO ITS END: what follows never runs -- a block of its own.
    unless (@preds) {
        my $join = $b->new_block('evaljoin');
        $join->{dead} = 1;
        $b->{fn}{cur} = $join;
        $b->{fn}{memo}{ refaddr($_) } = $b->emit(op => 'Undef', type => '%Slot') for grep { $b->phi_type($_) eq '%Slot' } @phis;
        out('an eval of no way to its end whose value is read') if grep { $b->phi_type($_) ne '%Slot' } @phis;
        push $b->{fn}{passed}->@*, $r, $r->memory_phis;
        return $r;
    }
    my @made;
    for my $p (@phis) {
        my $ty = $b->phi_type($p);
        my @in;
        for my $k ( grep { defined $pred_of[$_] } 0 .. $#ways ) {
            my $pr = $preds[ $pred_of[$k] ];
            local $b->{fn}{cur}  = $pr->{block};
            local $b->{fn}{memo} = $pr->{memo};
            local $b->{fn}{died_here} = $died_outside if $body && $pr == $body;   # (its own end: nothing died)
            # (in list context a caught die gives the empty list; in a merge
            # a sub returns, in its caller's context: the empty list or undef
            # -- audit 8, R15, trd1138)
            my $rwant = ( $b->{fn}{ret_phi} // {} )->{ refaddr($p) };
            push @in, [ $from_catch && $pr == $from_catch && ( $r->eval_want // '' ) eq 'list' && $ty eq '%Array*'
                        ? $b->emit(op => 'NewArray', type => '%Array*')
                        : $from_catch && $pr == $from_catch && $rwant
                        ? $b->emit(op => 'Select', type => '%Slot', inputs => [ $rwant,
                              $b->emit(op => 'ARef', type => '%Slot', inputs => [ $b->emit(op => 'NewArray', type => '%Array*') ]),
                              $b->emit(op => 'Undef', type => '%Slot') ])
                        : $b->phi_input( $p, $p->inputs->[$k], $ty ), $pr ];
            $pr->{block} = $b->{fn}{cur};
        }
        push @made, [ $p, $ty, \@in ];
    }
    my $join = $b->new_block('evaljoin');
    $_->{block}{term} = [ 'br', $join ] for @preds;
    $b->{fn}{cur}    = $join;
    $b->{fn}{memo}   = _common_memo(@preds);
    $b->{fn}{stood}  = { ( $preds[0]{stood} // {} )->%* };
    $b->{fn}{passed} = _common_passed(@preds);
    # (a value the body made that does not reach here is not read after: value)
    $b->{fn}{past_eval}{$_} = 1 for grep { !exists $b->{fn}{memo}{$_} && !$f->{made_before}{$_} } keys $body_memo->%*;
    for my $m (@made) {
        my ( $p, $ty, $in ) = @$m;
        $b->{fn}{memo}{ refaddr($p) } = $in->@* == 1 ? $in->[0][0]
            : $b->emit(op => 'Phi', type => $ty, inputs => [ map { $_->[0] } @$in ], attr => { from => [ map { $_->[1]{block} } @$in ] });
    }
    push $b->{fn}{passed}->@*, $r, $r->memory_phis;
    return $r;
}

# if_stmt($If) -> the Region the program continues from: the condition, each
# arm walked in its own block from its Proj (0 true, 1 false), and at the join
# a phi of each value the Region merges, from the end of each arm.
sub if_stmt ($b, $if) {
    my %proj = map { ( $_->index => $_ ) } grep { $_->operation eq 'Proj' } $if->successors_by_input;
    out('an if without two arms') unless $proj{0} && $proj{1};
    # EVERY READ MADE SO FAR IS MADE HERE, before the arms: one built in an arm
    # (before a store there) is the arm's, and a use after the join would load
    # it again, after the store (`my $x = $i; if ($c) { $i = 5 } print $x`).
    $b->reads_before($_) for $b->{fn}{passed}->@*;
    my $cond = $b->truth($b->value($if->inputs->[1]));
    $b->agg_settle;   # (a whole aggregate first needed in an arm: made before it)
    my $from = $b->{fn}{cur};
    my $outer_memo = $b->{fn}{memo};
    my (%end, %blk, %vals);
    for my $i (0, 1) {
        my $blk = $b->new_block($i ? 'else' : 'then');
        $blk{$i} = $blk;
        local $b->{fn}{memo} = { $b->{fn}{memo}->%* };   # an arm's values are the arm's
        local $b->{fn}{stood} = { ( $b->{fn}{stood} // {} )->%* };   # (as its memo: see _stood_already)
        # (AND ITS MEMORY VERSIONS: a read at one is made in the arm or not at
        # all -- made after the join it ran where the arm did not, `defined $r
        # && @$r` counting through an undef $r)
        local $b->{fn}{passed} = [ $b->{fn}{passed}->@* ];
        local $b->{fn}{depth} = ( $b->{fn}{depth} // 0 ) + 1;
        local $b->{fn}{scope_in} = [ 'arm', $outer_memo ];   # (see agg_made_here)
        local $b->{fn}{arms} = [ ( $b->{fn}{arms} // [] )->@*, [ $proj{$i}, $proj{ 1 - $i } ] ];   # (see other_arm)
        local $b->{fn}{rx_ok} = _rx_arm( $b->{fn}{rx_ok}, $if->inputs->[1], $i );
        $end{$i} = $b->walk($proj{$i});
        # The arm's memo is kept: its phi inputs are read from it (a call made
        # in the arm is that value, not made again).
        $vals{$i} = { block => $b->{fn}{cur}, ctl => $end{$i}, memo => $b->{fn}{memo}, passed => $b->{fn}{passed} };
    }
    $from->{term} = [ 'condbr', $cond, $blk{0}, $blk{1} ];
    # IN A LOOP THAT LEAVES OR GOES ROUND FROM ITS BODY (see loop_breaks): an
    # arm that reaches the loop's exit or its latch is that loop's edge, made
    # there; the if goes on from the other arm, or (both left) the body ends.
    if ( my $lx = $b->{fn}{loopx} ) {
        my $meet = defined $end{0} && defined $end{1} && do {
            my ($r) = grep { $_->operation eq 'Region' } ( $end{0}->consumers // [] )->@*;
            $r && !( $lx->{exit} && refaddr($r) == refaddr( $lx->{exit} ) ) && grep { blessed($_) && refaddr($_) == refaddr($end{1}) } $r->inputs->@*;
        };
        unless ($meet) {
            my %left = map { ( $_ => ( !defined $end{$_} || $b->loop_edge( $lx, $end{$_}, $vals{$_} ) || $b->loop_jump( $end{$_}, $vals{$_} ) ) ) } 0, 1;
            if ( $left{0} && $left{1} ) { $b->{fn}{cur} = $b->new_block('left'); $b->{fn}{cur}{dead} = 1; $b->{fn}{cur}{term} = ['unreachable']; return undef }
            if ( $left{0} || $left{1} ) {
                my $go = $left{0} ? 1 : 0;
                $b->{fn}{rx_ok} = _rx_arm( $b->{fn}{rx_ok}, $if->inputs->[1], $go );   # (what held there holds on)
                $b->{fn}{cur}  = $vals{$go}{block};
                $b->{fn}{memo} = $vals{$go}{memo};
                $b->{fn}{passed} = $vals{$go}{passed};
                return $end{$go};
            }
        }
    }
    my ($region) = grep { $_->operation eq 'Region' } ( $end{0}->consumers // [] )->@*;
    # ARMS THAT DO NOT MEET: one leaves early (`// return` in an arm) for a
    # merge further out. That arm waits there (jump); the if goes on from the
    # other, which is where its statements continue (pvm 093).
    unless ($region && grep { refaddr($_) == refaddr($end{1}) } grep { blessed($_) } $region->inputs->@*) {
        my %far = map { my $i = $_; ( $i => [ grep { $_->operation eq 'Region' } ( $end{$i}->consumers // [] )->@* ] ) } 0, 1;
        # AN ARM THAT DIED (`die` in a catch) meets nothing: the if goes on
        # from the other.
        if ( my ($died) = grep { $vals{$_}{block}{dead} && !$far{$_}->@* } 0, 1 ) {
            my $go = 1 - $died;
            $b->{fn}{rx_ok} = _rx_arm( $b->{fn}{rx_ok}, $if->inputs->[1], $go );
            out('an if both of whose arms die') if $vals{$go}{block}{dead};
            $b->{fn}{cur}  = $vals{$go}{block};
            $b->{fn}{memo} = $vals{$go}{memo};
            $b->{fn}{passed} = $vals{$go}{passed};
            return $end{$go};
        }
        my ($jump) = grep { my $i = $_; $far{$i}->@* == 1 && $far{$i}[0]->reached_by($end{ 1 - $i }) } 0, 1;
        out('an if whose arms do not meet') unless defined $jump;
        my $r = $far{$jump}[0];
        push $b->{fn}{jumps}{ refaddr($r) }->@*, { $vals{$jump}->%*, end => $end{$jump} };
        my $go = 1 - $jump;
        $b->{fn}{rx_ok} = _rx_arm( $b->{fn}{rx_ok}, $if->inputs->[1], $go );
        $b->{fn}{cur}  = $vals{$go}{block};
        $b->{fn}{memo} = $vals{$go}{memo};
        $b->{fn}{passed} = $vals{$go}{passed};
        return $end{$go};
    }
    my @phis = grep { $_->operation eq 'Phi' && blessed($_->region) && refaddr($_->region) == refaddr($region)
                      && !$_->memory } ( $region->consumers // [] )->@*;
    my %seen;
    @phis = grep { !$seen{ refaddr($_) }++ && !_only_restores($_) } @phis;
    # Each Region input is an arm's end; the phi's input of the same place is
    # that arm's value -- made in the arm, where it is live.
    my @arm_of = map { my $in = $_; ( grep { refaddr($end{$_}) == refaddr($in) } 0, 1 )[0] } $region->inputs->@*;
    out('an if Region whose ways in are not its arms') if grep { !defined } @arm_of;
    # AN ARM THAT DIED ends where it died: no way into the join from it.
    my @live = grep { !$vals{ $arm_of[$_] }{block}{dead} } 0 .. $#arm_of;
    out('an if both of whose arms die') unless @live;
    my @made;
    for my $p (@phis) {
        my $ty = $b->phi_type($p);
        my @in;
        for my $k (@live) {
            my $arm = $arm_of[$k];
            local $b->{fn}{cur} = $vals{$arm}{block};
            local $b->{fn}{memo} = $vals{$arm}{memo};
            local $b->{fn}{rx_ok} = _rx_arm( $b->{fn}{rx_ok}, $if->inputs->[1], $arm );   # (its phi input made in that arm)
            push @in, [ $b->phi_input( $p, $p->inputs->[$k], $ty ), $arm ];
            # MAKING IT MAY MAKE BLOCKS (a ?: B::SoN folded an inner if into):
            # the arm ends where that left off (it ended before, a phi from
            # the old end, and that block's condbr overwritten by the br).
            $vals{$arm}{block} = $b->{fn}{cur};
        }
        push @made, [ $p, $ty, \@in ];
    }
    # AN && OR || OF THIS IF'S CONDITION whose other side is made only in the
    # arm it decides (B::SoN: a sub ending in `if ($c) { X if $d }` returns
    # `$c && <X's merge>`, that merge the arm's own): the join's phi -- the
    # arm's value from that arm, the condition's from the other. Made after
    # the join, the arm's value was not there to read.
    my $cnode = $if->inputs->[1];
    for my $lo ( grep { blessed($_) && $_->operation =~ /\A(?:And|Or)\z/ && !$b->{fn}{memo}{ refaddr($_) }
                        && blessed( $_->inputs->[0] ) && refaddr( $_->inputs->[0] ) == refaddr($cnode) } ( $cnode->consumers // [] )->@* ) {
        next if $seen{ refaddr($lo) }++;
        my $rhs = $lo->inputs->[1];
        my $arm_of_rhs = $lo->operation eq 'And' ? 0 : 1;   # (&& goes on where the condition is true: the then arm)
        next unless blessed($rhs) && !$b->{fn}{memo}{ refaddr($rhs) } && $vals{$arm_of_rhs}{memo}{ refaddr($rhs) };
        my $ty = $b->type_of($lo);
        my @in;
        for my $k (@live) {
            my $arm = $arm_of[$k];
            local $b->{fn}{cur} = $vals{$arm}{block};
            local $b->{fn}{memo} = $vals{$arm}{memo};
            push @in, [ $b->as( $b->value( $arm == $arm_of_rhs ? $rhs : $cnode ), $ty ), $arm ];
            $vals{$arm}{block} = $b->{fn}{cur};
        }
        push @made, [ $lo, $ty, \@in ];
    }
    # A VARIABLE A LIST ASSIGNMENT IN AN ARM GIVES ITS VALUE (`($lo, $u) =
    # f()` in one arm, `= (1, 2)` in the other): B::SoN gives the variable one
    # node, the assignments' targets and the reads after the join alike, and
    # no merge. Its value after the join is the join's phi of what each arm
    # left it (list_assign's memo), else what it was before the if.
    my %tgt = map { ( refaddr($_) => $_ ) } grep { blessed($_) && $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' }
        map { $_->inputs->@[ 0 .. $_->targets - 1 ] } grep { $_->operation eq 'Assign' && $_->can('targets') && defined $_->targets } +($b->{fn}{own_nodes} // [])->@*;
    for my $k ( sort keys %tgt ) {
        my @arms = map { $arm_of[$_] } @live;
        my $before = $b->{fn}{memo}{$k};
        next unless grep { my $v = $vals{$_}{memo}{$k}; defined $v && !( $before && refaddr($v) == refaddr($before) ) } @arms;
        # (one arm only, of no value before: a `my` of that arm, or one a read
        # after the join finds unmade -- refused there, as before)
        next if grep { !defined $vals{$_}{memo}{$k} } @arms;
        my @in;
        for my $arm (@arms) {
            local $b->{fn}{cur} = $vals{$arm}{block};
            my $v = $vals{$arm}{memo}{$k};
            push @in, [ $b->as( $v, '%Slot' ), $arm ];
            $vals{$arm}{block} = $b->{fn}{cur};
        }
        push @made, [ $tgt{$k}, '%Slot', \@in, $tgt{$k}->symbol ];
    }
    # A STATEMENT AN ARM RAN READ AS A VALUE AFTER THE JOIN by the && or ||
    # of the if's own condition (`push @p, $v if $c` a sub's last statement:
    # `$c && push ...`): that && reads it only where the arm ran, so its value
    # is the arm's, carried to the join (the other way's is never read).
    my $c1 = $if->inputs->[1];
    if ( @live == 2 && blessed($c1) ) {
        my %seen_s;
        for my $u ( grep { blessed($_) && $_->operation =~ /\A(?:And|Or)\z/ && blessed( $_->inputs->[0] ) && refaddr( $_->inputs->[0] ) == refaddr($c1) } ( $c1->consumers // [] )->@* ) {
            my $arm = $u->operation eq 'And' ? 0 : 1;
            my $st = $u->inputs->[1];
            next unless blessed($st) && $st->is_pinned && !$seen_s{ refaddr($st) }++ && !$outer_memo->{ refaddr($st) };
            my $v = $vals{$arm}{memo}{ refaddr($st) } or next;
            my $ty = $v->type;
            next if $ty eq '%Array*' || _is_list($st);   # (a list: the choice of lists makes its own, list_choice)
            my $none = do { local $b->{fn}{cur} = $vals{ 1 - $arm }{block}; my $u0 = $b->emit(op => 'Undef', type => '%Slot'); my $x = $b->as($u0, $ty); $vals{ 1 - $arm }{block} = $b->{fn}{cur}; $x };
            push @made, [ $st, $ty, [ [ $v, $arm ], [ $none, 1 - $arm ] ] ];
        }
    }
    my $join = $b->new_block('join');
    $_->{block}{term} = [ 'br', $join ] for grep { !$_->{block}{dead} } values %vals;
    for my $m (@made) {
        my ($p, $ty, $in, $sym) = @$m;
        $b->{fn}{memo}{ refaddr($p) } = $b->emit(op => 'Phi', type => $ty,
            inputs => [ map { $_->[0] } @$in ], attr => { from => [ map { $vals{ $_->[1] }{block} } @$in ] });
        $b->{fn}{lvals}{$sym} = $b->{fn}{memo}{ refaddr($p) } if defined $sym;   # (what the last list assign gave it: list_assign)
    }
    push $b->{fn}{passed}->@*, $region->memory_phis;
    return $region;
}

# join_jumps($ctl) -> the merge the walk goes on from, or undef: where control
# runs out at $ctl and $ctl feeds a merge an earlier arm jumped to, that merge
# is made -- each jump and this way in a predecessor, each phi's input made in
# its own predecessor's block.
sub join_jumps ($b, $ctl) {
    my ($r) = grep { $_->operation eq 'Region' && $b->{fn}{jumps}{ refaddr($_) } } ( $ctl->consumers // [] )->@*;
    return undef unless $r;
    my @preds = ( $b->{fn}{jumps}{ refaddr($r) }->@*, { block => $b->{fn}{cur}, ctl => $ctl, end => $ctl, memo => $b->{fn}{memo} } );
    my @ways = $r->inputs->@*;
    # (one index per way, undef for a way no arm reached: a list slice of an
    # empty grep is no element at all, and the ways after it shifted onto the
    # wrong arms)
    my @pred_of = map { my $in = $_; my ($k) = grep { blessed($in) && refaddr($preds[$_]{end}) == refaddr($in) } 0 .. $#preds; $k } @ways;
    # A WAY IN NOT YET REACHED (B::SoN merges every `return` into the sub's
    # one exit Region: a `return` in a second loop's body reaches it before
    # that loop's own exit does): this control is one more jump to it, which
    # its caller records (loop_jump, if_stmt) -- the merge is made at its last.
    return undef if grep { !defined } @pred_of;
    delete $b->{fn}{jumps}{ refaddr($r) };
    # (A WAY THAT DIED, `for (...) { return $k if ... } die "none\n"`, comes in
    # nowhere: the merge is of the others, with what all of them had made)
    if ( grep { $_->{block}{dead} } @preds ) {
        my ( $one, @more ) = grep { !$_->{block}{dead} } @preds;
        return undef unless $one;
        my %memo = map { ( $_ => $one->{memo}{$_} ) }
            grep { my $k = $_; !grep { refaddr( $_->{memo}{$k} // $r ) != refaddr( $one->{memo}{$k} ) } @more } keys $one->{memo}->%*;
        ( $b->{fn}{cur}, $b->{fn}{memo} ) = $b->merge_at( $r, 'join', \%memo, $one, @more );
        push $b->{fn}{passed}->@*, $r->memory_phis;
        return $r;
    }
    my @phis = grep { $_->operation eq 'Phi' && blessed($_->region) && refaddr($_->region) == refaddr($r)
                      && !$_->memory } ( $r->consumers // [] )->@*;
    my %seen;
    @phis = grep { !$seen{ refaddr($_) }++ && !_only_restores($_) } @phis;
    my @made;
    for my $p (@phis) {
        my $ty = $b->phi_type($p);
        my @in;
        for my $k (0 .. $#pred_of) {
            my $pr = $preds[ $pred_of[$k] ];
            local $b->{fn}{cur}  = $pr->{block};
            local $b->{fn}{memo} = $pr->{memo};
            push @in, [ $b->phi_input( $p, $p->inputs->[$k], $ty ), $pr ];
            $pr->{block} = $b->{fn}{cur};   # making it may make blocks (see if_stmt)
        }
        push @made, [ $p, $ty, \@in ];
    }
    my $join = $b->new_block('join');
    $_->{block}{term} = [ 'br', $join ] for @preds;
    for my $m (@made) {
        my ($p, $ty, $in) = @$m;
        $b->{fn}{memo}{ refaddr($p) } = $b->emit(op => 'Phi', type => $ty,
            inputs => [ map { $_->[0] } @$in ], attr => { from => [ map { $_->[1]{block} } @$in ] });
    }
    push $b->{fn}{passed}->@*, $r->memory_phis;
    return $r;
}

# full_jump() -> the merge the walk goes on from, or undef: when control ran
# out (both arms of an if left), a merge every way into which an arm jumped to
# (a loop's continue block, both its `next` and the body's end reaching it) is
# made, each phi's input in its way's block.
sub full_jump ($b) {
    for my $k (sort keys $b->{fn}{jumps}->%*) {
        my @preds = $b->{fn}{jumps}{$k}->@*;
        my ($r) = grep { $_->operation eq 'Region' && refaddr($_) == $k } ( $preds[0]{end}->consumers // [] )->@*;
        next unless $r;
        my @ways = grep { blessed($_) } $r->inputs->@*;
        next if grep { my $in = $_; !grep { refaddr( $_->{end} ) == refaddr($in) } @preds } @ways;
        delete $b->{fn}{jumps}{$k};
        my @live = grep { !$_->{block}{dead} } @preds;
        next unless @live;
        ( $b->{fn}{cur}, $b->{fn}{memo} ) = $b->merge_at( $r, 'join', $b->{fn}{memo}, @live );
        push $b->{fn}{passed}->@*, $r->memory_phis;
        return $r;
    }
    return undef;
}

# loop($Loop) -> the control node the program continues from: a header of
# phis (each its initial value, then the body's) and the condition, a body
# walked forward back to the header, and an exit.
#
# ITS BODY MAY LEAVE OR GO ROUND FROM INSIDE (`last if C` or `next if C`
# mid-body, B::SoN's If whose arm reaches the exit Region or the latch): its
# ifs see the loop's edges (loopx, see loop_breaks); the ways round merge at
# the latch, and the ways out -- the header's, then each `last` -- at the
# Region the exit Proj feeds, whose phis are made there.
# _head_aggregates($cond) -> the `my @a` / `my %h` lists (ArrayLiteral,
# HashLiteral, not pinned, not yet made) a loop's condition reads, through
# anything but a phi -- none of them the loop's own (made in its body).
sub _head_aggregates ($b, $cond) {
    my (%seen, @out);
    my @q = ($cond);
    while (defined( my $n = shift @q )) {
        next unless blessed($n) && $n->can('operation') && !$seen{ refaddr($n) }++;
        next if $n->operation eq 'Phi' || $n->is_memory_version;
        if ( $n->operation =~ /\A(?:ArrayLiteral|HashLiteral)\z/ && ( $n->stamp // '' ) =~ /\A(?:Array|Hash)\z/   # static type
                && !$n->is_pinned && !$b->{fn}{memo}{ refaddr($n) } && !$b->_needs_unmade_phi($n, {})
                && $b->agg_home_here($n, $b->{fn}{lscope} // 'top') ) {
            push @out, $n;
            next;
        }
        push @q, $n->inputs->@*;
    }
    return @out;
}

# _loop_if($Loop) -> (If, its condition's effects): THE TEST of a loop (wire
# v2's `loop` profile) -- the If the Loop's chain comes to through pinned
# statements alone (the condition's effects, run each pass before it, as in
# `while (my $n = shift @w)`), whose Proj 1 is a way into the Loop's exit
# Region. Empty where the loop has none (`while (1)`, a label a goto goes
# back to): its body follows the Loop.
sub _loop_if ($L) {
    my ( $c, @effect ) = ($L);
    while (1) {
        my @s = grep { $_->operation ne 'Phi' } $c->successors;
        return () unless @s == 1;
        my $s = $s[0];
        if ( $s->operation eq 'If' ) {
            my ($out) = grep { $_->operation eq 'Proj' && $_->index == 1 } $s->successors_by_input;
            return ( $s, @effect ) if $out && grep {
                $_->operation eq 'Region' && blessed( $_->head ) && refaddr( $_->head ) == refaddr($L)
            } ( $out->consumers // [] )->@*;
            # (A BRANCH IN THE TEST -- `while ($n && $n->op eq "C")`, a call
            # on the right of && -- is an If of its own, and the chain goes
            # on from where its arms meet: a part of the condition's effects)
            my $r = $s->region;
            return () unless blessed($r) && $r->operation eq 'Region';
            push @effect, $s;
            $c = $r;
            next;
        }
        return () if $s->operation =~ /\A(?:Region|Loop|Proj|Return|Unwind|Exc)\z/;
        push @effect, $s;
        $c = $s;
    }
}

# _tested_loop($If) -> the Loop whose test the If is (_loop_if), or undef.
sub _tested_loop ($if) {
    my ( $c, %seen ) = ( $if->inputs->[0] );
    $c = $c->control_in while blessed($c) && !$seen{ refaddr($c) }++ && $c->operation !~ /\A(?:Loop|Region|If|Proj|Start|Exc)\z/;
    return undef unless blessed($c) && $c->operation eq 'Loop';
    my ($t) = _loop_if($c);
    return $t && refaddr($t) == refaddr($if) ? $c : undef;
}

# loop_body_proj($Loop) -> its body's Proj 0 (of its test), or undef: a
# loop with no test.
sub loop_body_proj ($L) {
    my ($if) = _loop_if($L) or return undef;
    my ($p) = grep { $_->operation eq 'Proj' && $_->index == 0 } $if->successors_by_input;
    return $p;
}

sub loop ($b, $L) {
    my ( $if, @effect ) = _loop_if($L);
    # (A TEST PINNED ON THE LOOP, its Projs the Loop's: a wire without the
    # `loop` profile, which T2 no longer reads)
    out('a loop whose test is pinned on it (a wire without the `loop` profile)')
        if grep { $_->operation eq 'Proj' } $L->successors_by_input;
    my %proj = $if ? map { ( $_->index => $_ ) } grep { $_->operation eq 'Proj' } $if->successors_by_input : ();
    my ($bodyp, $exitp) = ( $proj{0}, $proj{1} );
    # (NO WAY OUT BUT THE RETURN: a label a `goto` goes back to -- B::SoN's
    # Loop at it, the goto's arm its way round -- in a body that runs on to
    # the program's end: see loop_breaks)
    return $b->loop_breaks($L) if !$bodyp && !$exitp;
    out('a loop without a body and an exit') unless $bodyp && $exitp;
    my @phis = grep { $_->operation eq 'Phi' && blessed($_->region) && refaddr($_->region) == refaddr($L)
                      && !$_->memory } ( $L->consumers // [] )->@*;
    my %seen;
    @phis = grep { !$seen{ refaddr($_) }++ && !_only_restores($_) } @phis;
    # THE TEST IS AN If: its condition an ordinary value; the effects before
    # it (`while (my $n = shift @w)`: the shift) a chain walked each pass,
    # which stops at the If.
    my @cond = ( $if->inputs->[1] );
    $b->{fn}{loop_test}{ refaddr($if) } = 1 if @effect;
    out('a loop phi with other than two ways in') if grep { scalar( $_->inputs->@* ) != 2 } @phis;

    $b->reads_before($_) for $b->{fn}{passed}->@*;   # see if_stmt
    # A FOREACH ALIASING $_ where the program reads it: what $_ held saved here,
    # put back at the exit.
    my $save = $b->alias_saves($L);
    local $b->{fn}{alias_restore} = $save ? 1 : $b->{fn}{alias_restore};
    local $b->{fn}{alias_open} = $save ? [ ( $b->{fn}{alias_open} // [] )->@*, { save => $save, loop => $L, evals => scalar( ( $b->{fn}{evals} // [] )->@* ) } ] : $b->{fn}{alias_open};
    # A LIST THE LOOP WALKS (map's and grep's over a slice or a range: its
    # count each pass, its elements by index) is made once, before it, as
    # perl makes the list before it walks it.
    # (and B::SoN's AliasList: an array's element scalars, taken before it)
    $b->value($_) for grep { blessed($_) && $_->operation =~ /\A(?:Slice|Range|AliasList)\z/ }
        map { $_->inputs->[0] } grep { blessed($_) && $_->operation eq 'Count' } $cond[0]->inputs->@*;
    # A `my` ARRAY OR HASH ITS CONDITION READS (`my @s = ($x); while (@s) {
    # ... pop @s ... }`) was made before the loop, once: made first in the
    # header, it was made again each pass, the pops undone ("runs away").
    $b->agg_settle;
    # (and one its effect reads: `while (my $n = pop @walk)`)
    $b->value($_) for map { $b->_head_aggregates($_) } $cond[0], map { $_->inputs->@* } @effect;
    my $pre = $b->{fn}{cur};
    my $pre_memo = { $b->{fn}{memo}->%* };   # (what is made before the loop, its phis not yet: see agg_made_here)
    # A LIST THE LOOP BUILDS starts empty each time the loop is entered: a
    # fresh array here (the empty literal, made once at entry, was every
    # pass's of an outer loop: "xa c ya c a c" for "xa c ya c").
    # (a grep's of its elements' places: a list of aliases, as @_ is)
    my @init = map {
        my $i0 = $_->inputs->[0];
        my @app = grep { blessed($_) && $_->operation eq "ListAppend" } $_->inputs->@*;
        $b->loop_type($_) eq '%Array*' && blessed($i0) && $i0->operation eq 'ArrayLiteral' && !$i0->inputs->@* && @app
            ? $b->emit(op => ( ( grep { $b->grep_of_places($_) } @app ) ? 'NewArgs' : 'NewArray' ), type => '%Array*')
            : $b->as($b->value($i0), $b->loop_type($_))
    } @phis;
    my $pre_end = $b->{fn}{cur};
    my $head = $b->new_block('loop');
    $pre_end->{term} = [ 'br', $head ];
    # THE PHI IS MADE NOW, ITS BACK EDGE WHEN THE BODY IS: the body reads it.
    my @t2 = map {
        my $p = $b->emit(op => 'Phi', type => $b->loop_type($phis[$_]), inputs => [ $init[$_] ], attr => { from => [$pre_end] });
        $b->{fn}{memo}{ refaddr( $phis[$_] ) } = $p;
    } 0 .. $#phis;
    # Reads at the loop's memory, each pass: made in the header, before the body
    # can store, and seen after the loop (the header runs as it exits).
    my @mphis = $L->memory_phis;
    $b->reads_before($_) for @mphis;
    push $b->{fn}{passed}->@*, @mphis;
    # (the effect, walked here: each pass, before the test -- in the loop)
    my $pass = $b->new_pass;
    if (@effect) {
        local $b->{fn}{depth} = ( $b->{fn}{depth} // 0 ) + 1;
        local $b->{fn}{fresh_pass} = $pass;
        my $e = $b->walk($L);
        out('a loop condition whose effect does not end in the header') if $b->{fn}{cur}{dead} || !defined $e
            || refaddr($e) != refaddr( $if->inputs->[0] );
    }
    my $cond = $b->truth($b->value($cond[0]));
    my $head_end = $b->{fn}{cur};
    my $body = $b->new_block('body');
    my ($region) = grep { $_->operation eq 'Region' } ( $exitp->consumers // [] )->@*;
    my $lx = { exit => $region // $exitp, exits => [], latches => [], outer => $b->{fn}{loopx}, restores => $save ? 1 : 0, loop => $L, pass => $pass };
    my $head_memo = { $b->{fn}{memo}->%* };
    {
        # A value made in the body is the body's: not seen after the loop.
        local $b->{fn}{memo} = { $b->{fn}{memo}->%* };
        local $b->{fn}{stood} = { ( $b->{fn}{stood} // {} )->%* };   # (as its memo: see _stood_already)
        # (so is a memory version it passed: a read at one is not made after the loop)
        local $b->{fn}{passed} = [ $b->{fn}{passed}->@* ];
        local $b->{fn}{depth} = ( $b->{fn}{depth} // 0 ) + 1;
        local $b->{fn}{fresh_pass} = $pass;
        local $b->{fn}{lscope} = scope_key($bodyp);
        local $b->{fn}{scope_in} = [ 'loop', $pre_memo ];
        local $b->{fn}{rx_ok} = _rx_arm( $b->{fn}{rx_ok}, $cond[0], 0 );   # (a body runs where its condition held)
        local $b->{fn}{loopx} = $lx;
        $b->alias_bind( $cond[0] );
        my $e = $b->walk($bodyp);
        $b->loop_edge( $lx, $e, { block => $b->{fn}{cur}, memo => $b->{fn}{memo} } )
            || out('a loop body that ends neither going round nor leaving') if defined $e;
    }
    $b->go_round( $lx, $head, $head_memo, \@phis, \@t2 );
    my $exit = $b->new_block('exit');
    $head_end->{term} = [ 'condbr', $cond, $body, $exit ];
    # THE WAYS OUT: the header's (its condition false), and each `last`.
    my @out = grep { !$_->{block}{dead} } $lx->{exits}->@*;
    if (@out) {
        # (each way's value made at its end, in the body: its depth)
        ( $b->{fn}{cur}, $b->{fn}{memo} ) = do { local $b->{fn}{depth} = ( $b->{fn}{depth} // 0 ) + 1; $b->merge_at( $region, 'exit', $b->{fn}{memo},
            { block => $exit, memo => $b->{fn}{memo}, end => $exitp }, @out ) };
    }
    # (what $_ held put back where every way out has met)
    $b->emit(op => 'GStore', type => 'void', inputs => [$save], attr => { global => $b->global_named( $b->topic_alias ? 'my::0topic' : 'main::_' ) }) if $save;
    $b->grep_places_read_out( @phis, $region ? ( $region->consumers // [] )->@* : () );
    # THE EXIT'S MEMORY is a version too: a read at it, before a store after.
    push $b->{fn}{passed}->@*, $region->memory_phis if $region;
    return $region // $exitp;
}

# grep_places_read_out(@nodes) -> AT A LOOP'S EXIT, a grep's list of its
# elements' places (a list of aliases, Containers grep_of_places) is read:
# its values, copied, are what the program goes on with. Perl's grep returns
# the scalars, and what takes them copies them (`my @b = grep ...`: a store
# into $b[0] is not $a's -- xxb11, zpa71). A sub that may write @_ handed
# them is refused (list_read_array), a foreach storing through them by
# B::SoN.
sub grep_places_read_out ($b, @nodes) {
    for my $n (grep { blessed($_) && $_->operation eq 'Phi' && !$_->memory } @nodes) {
        my %seen;
        my @q = ($n);
        my $places;
        while ( my $x = shift @q ) {
            next if $seen{ refaddr($x) }++;
            if ( $b->grep_of_places($x) ) { $places = 1; last }
            push @q, grep { blessed($_) && $_->operation =~ /\A(?:Phi|ListAppend)\z/ } $x->inputs->@* if $x->operation eq 'Phi';
        }
        next unless $places;
        # (A FOREACH WALKING IT -- its count, whether item i is there, item i,
        # and nothing else: its alias is each element scalar grep handed on,
        # as perl's is. B::SoN walks it so only where the body may store.)
        next unless grep { blessed($_) && $_->operation !~ /\A(?:Count|Exists|Subscript|Phi|ListAppend)\z/ } ( $n->consumers // [] )->@*;
        my $have = $b->{fn}{memo}{ refaddr($n) } // next;
        my $copy = $b->emit(op => 'NewArray', type => '%Array*');
        $b->emit(op => 'AAppend', type => 'void', inputs => [ $copy, $have ]);
        $b->{fn}{memo}{ refaddr($n) } = $copy;
    }
}

# alias_bind($cond): A FOREACH OVER A HASH'S VALUES (or an element of one) --
# its test `Count(list) > i` -- binds item i where its pass begins: an alias
# of a value freed before its turn stops there by name, as perl dies
# (t2_alias_bind; its alias is the value's cell, t2_elv_h -- audit 8, trt001).
sub alias_bind ($b, $c) {
    return unless blessed($c) && $c->operation eq 'NumGt';
    my ( $cnt, $i ) = $c->inputs->@*;
    return unless blessed($cnt) && $cnt->operation eq 'Count' && blessed($i) && $i->operation eq 'Phi';
    my $l = $cnt->inputs->[0];
    return unless blessed($l) && $l->operation eq 'ArrayLiteral' && grep {
        blessed($_) && ( $_->operation eq 'Call' && ( $_->lists_a_hash // '' ) eq 'values'
            || $_->operation eq 'Subscript' && ( $_->kind // '' ) eq 'hash'
            || $_->can('sigil') && ( $_->sigil // '' ) eq '%' )
    } $l->inputs->@*;
    my $list = $b->value($l);
    return unless $list->type eq q{%Array*};
    $b->emit(op => 'AliasBind', type => 'void', inputs => [ $list, $b->as( $b->value($i), 'i64' ) ]);
}

# _only_counted($n) -> true where every value use of $n is a Count's (its
# memory and control uses aside: a later read's version, a loop's way in).
sub _only_counted ($n) {
    for my $u (grep { blessed($_) } ( $n->consumers // [] )->@*) {
        next if $u->operation =~ /\A(?:Loop|Region|If|Proj)\z/ || $u->operation eq 'Phi' && $u->memory;
        my @pos = grep { blessed( $u->inputs->[$_] ) && refaddr( $u->inputs->[$_] ) == refaddr($n) } 0 .. $u->inputs->$#*;
        return 0 if @pos && $u->operation ne 'Count';
    }
    return 1;
}

# _element_uses($n) -> how $n's value is used: 'elements' where every use
# reads only its elements, never the array itself -- an item of the list a
# `my` array or hash is made from, of [...] or {...}, of a print, a join or
# another builtin that changes nothing, of a string, or of an unnamed list or
# an `x` whose own uses are all such (a copy there is perl's answer: each
# takes the elements as they are where the item stands); 'container' where
# every use is of the array itself (a count, an element, a slice, a sub's
# argument, a push, a reference, a foreach's list); 'none' where nothing
# takes its value; else 'unknown' (a use of each kind, or one not told).
sub _element_uses ($n, $depth = undef) {
    return 'unknown' if ( $depth //= 0 ) > 8;
    my %kind;
    for my $u (grep { blessed($_) && $_->operation ne 'Exc' } ( $n->consumers // [] )->@*) {
        next if $u->operation =~ /\A(?:Loop|Region|If|Proj)\z/ || $u->operation eq 'Phi' && $u->memory;
        my @at = grep { blessed( $u->inputs->[$_] ) && refaddr( $u->inputs->[$_] ) == refaddr($n) } 0 .. $u->inputs->$#*;
        next unless @at;
        my $op = $u->operation;
        if ( $op eq 'Print' || $op eq 'Concat'
            || $op =~ /\A(?:ArrayLiteral|HashLiteral)\z/ && ( defined $u->symbol && $u->symbol !~ /::/ || ( $u->stamp // '' ) =~ /\A(?:ArrayRef|HashRef)\z/ )   # static type
            || $op eq 'Call' && !$u->is_sub_call && !$u->mutates_array
                && ( Chalk::Grammar::Perl::BuiltinTable::fact( $u->name, 'effect_pure' ) || Chalk::Grammar::Perl::BuiltinTable::fact( $u->name, 'reads_list' ) )
            # (a list assign's right side, `my ($n, $d) = @$f`; map's yield)
            || $op eq 'Assign' && $u->can('targets') && defined $u->targets && !( grep { $_ < $u->targets } @at )
            || $op eq 'ListAppend' && !( grep { $_ == 0 } @at )
            # (a sub's value: perl returns copies of the elements)
            || $op eq 'Return' ) {
            $kind{elements} = 1;
        }
        # (a merge only a loop goes round with, nothing reading it: no use)
        elsif ( $op eq 'Phi' ) { my $k = _element_uses( $u, $depth + 1 ); $kind{$k} = 1 unless $k eq 'none' }
        elsif ( $op =~ /\A(?:Coerce|Repeat|ArrayLiteral)\z/ ) { $kind{ _element_uses( $u, $depth + 1 ) =~ s/\Anone\z/unknown/r } = 1 }
        # (a count made at the deref's own version: of a copy or the array alike)
        elsif ( $op eq 'Count' && blessed( $u->mem_in ) && refaddr( $u->mem_in ) == refaddr($n) ) { }
        elsif ( $op =~ /\A(?:Count|Exists|Delete|Ref|LocalAlias)\z/ || $op eq 'Subscript' && "@at" eq '0'
            || $op eq 'Slice' && "@at" eq $u->inputs->$#* || $op eq 'Call' && ( $u->is_sub_call || $u->mutates_array ) ) {
            $kind{container} = 1;
        }
        else { $kind{unknown} = 1 }
    }
    return 'none' unless %kind;
    return keys(%kind) == 1 ? ( keys %kind )[0] : 'unknown';
}

# _only_stored($n) -> $n's value is used, and only as the value a store on
# the chain stores (an Assign's, an EntryWrite's, a CellWrite's).
sub _only_stored ($n) {
    my $used = 0;
    for my $u (grep { blessed($_) && $_->operation ne 'Exc' } ( $n->consumers // [] )->@*) {
        my @at = grep { blessed( $u->inputs->[$_] ) && refaddr( $u->inputs->[$_] ) == refaddr($n) } 0 .. $u->inputs->$#*;
        next unless @at;
        return 0 unless $u->operation =~ /\A(?:Assign|EntryWrite|CellWrite)\z/ && $u->is_pinned && !( grep { $_ != $u->inputs->$#* } @at );
        $used = 1;
    }
    return $used;
}

# _whole_deref_beside_a_later_call($call) -> an argument of $call is an array
# or hash through a reference, and one after it is a sub call (through a
# coercion).
sub _whole_deref_beside_a_later_call ($c) {
    my @in = map { my $x = $_; $x = $x->inputs->[0] while blessed($x) && $x->operation eq 'Coerce'; $x } grep { blessed($_) } $c->inputs->@*;
    for my $i ( grep { $in[$_]->operation eq 'PostfixDeref' && ( $in[$_]->sigil // '' ) =~ /\A[\@%]\z/ } 0 .. $#in ) {
        return 1 if grep { $_->operation eq 'Call' && $_->is_sub_call } @in[ $i + 1 .. $#in ];
    }
    return 0;
}

# reads_topic -> the program reads the global $_ (a sub reading it, called
# in a foreach's body). Where anything writes it too, $_ is aliased
# (topic_alias): perl's $_ is the element itself, and a write through it
# changes the list.
sub reads_topic ($b) {
    return $b->{reads_topic} //= do {
        my @all = _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret});
        my @top = grep { $_->is_package_scalar && ( $_->symbol // '' ) eq '_' } @all;
        my $reads = grep { my $t = $_; grep { blessed($_) && $_->operation ne 'EntryWrite' } ( $t->consumers // [] )->@* } @top;
        $reads ? 1 : 0;
    };
}

# topic_saves_left($f) -> A DIE LEAVING A LOOP THAT ALIASES $_ -- to the open
# eval $f's catch outside it, or (no $f) out of this function: the loops'
# saves it leaves, outermost first. An eval opened inside the loop catches
# it there.
sub topic_saves_left ($b, $f = undef) {
    my $open = $f ? scalar( $b->{fn}{evals}->@* ) : 0;   # ($f is the innermost eval)
    return grep { $_->{evals} >= $open } ( $b->{fn}{alias_open} // [] )->@*;
}

# topic_put_back($f): what $_ held before the outermost loop the die leaves,
# stored back here -- perl's savestack puts it back as the die unwinds.
sub topic_put_back ($b, $f = undef) {
    my ($out) = $b->topic_saves_left($f) or return;
    $b->emit(op => 'GStore', type => 'void', inputs => [ $out->{save} ], attr => { global => $b->global_named( $b->topic_alias ? 'my::0topic' : 'main::_' ) });
}

# topic_alias -> $_ IS AN ALIAS: the program aliases $_ (a foreach, a map)
# and writes it -- a store, or an s///, tr or chomp of it. Its global
# (my::0topic, a name no lexical has) then holds what $_ is now, as an element of @_ does: a
# reference to a cell (to $main::_ itself outside any alias), an element
# alias, or a value as it is (read-only: a literal). Every read of $_ is
# through it, every store to it (AliasVal, AliasStore).
sub topic_alias ($b) {
    return $b->{topic_alias} //= do {
        my @all = _all_nodes($b->{mop}, $b->{root_ret} // $b->{fn}{ret});
        my $aliased = grep { $_->operation eq 'LocalAlias' && ( $_->name // '' ) eq '_' } @all;
        my $writes = ( grep { $_->operation eq 'EntryWrite' && blessed( $_->inputs->[0] ) && ( $_->inputs->[0]->symbol // '' ) eq '_' && $_->inputs->[0]->is_package_scalar } @all
                     or grep { $_->operation =~ /\A(?:RegexSubst|Transliterate|Chomp)\z/ && blessed( $_->inputs->[0] ) && ( $_->inputs->[0]->can('symbol') ? $_->inputs->[0]->symbol // '' : '' ) eq '_' } @all
                     or grep { $_->operation eq 'Call' && $_->decodes_utf8 && grep { $b->is_topic($_) } $_->inputs->@* } @all );
        # (WHETHER OR NOT THIS GRAPH READS IT: a callee's store to $_ is to the
        # element -- `for (@l) { f() } sub f { $_ = 9 }` left @l as it was,
        # audit 2026-11-22)
        # (AND WHERE THE PROGRAM READS $_ BY ITS NAME and stores into an
        # element by another: the element as it is where $_ is read, which
        # that store -- `$a[0]++` in a callee -- changes; a copy made at the
        # pass's start did not see it -- fifth final audit, Q17)
        my $elem_store = grep {
            $_->operation eq 'Assign' && blessed( $_->inputs->[0] ) && $_->inputs->[0]->operation =~ /\A(?:Subscript|Slice)\z/
                || $_->operation =~ /\A(?:Delete|ElemRestore)\z/ || $_->operation eq 'Call' && $_->mutates_array
        } @all;
        # (an alias to an element of a named aggregate: one of a temporary --
        # a sorted list, a range -- no other name reaches)
        my @listed;
        my $of_named = grep {
            my $x = $_->inputs->[0];
            $x = $x->inputs->[1] if blessed($x) && $x->operation eq 'TernaryExpr';
            $x = $x->inputs->[0] if blessed($x) && $x->operation eq 'Ref';
            my $c = blessed($x) && $x->operation eq 'Subscript' ? $x->inputs->[0] : undef;
            # (an unnamed list, or a choice of them, names what its items are)
            push @listed, _listed_items($c);
            blessed($c) && !( $c->operation =~ /\A(?:Call|Range)\z/
                || $c->operation eq 'ArrayLiteral' && !defined $c->symbol
                    && !grep { $_->operation =~ /\A(?:Subscript|Slice)\z/ } _listed_items($c) )
        } grep { $_->operation eq 'LocalAlias' && ( $_->name // '' ) eq '_' } @all;
        # (so is a variable of an unnamed list, stored by its name)
        my %stored = map { ( $_->inputs->[0]->symbol => 1 ) } grep { $_->operation eq 'Assign' && blessed( $_->inputs->[0] ) && $_->inputs->[0]->operation eq 'LexicalAccess' } @all;
        my $var_stored = grep { $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' && $stored{ $_->symbol } } @listed;
        # (and where $_ itself is an argument, and a sub may write its own)
        my $handed = $aliased && $b->writes_args && grep { $_->operation eq 'Call' && $_->is_sub_call && grep { $b->is_topic($_) } $_->inputs->@* } @all;
        # (AND WHERE $_ MAY BE A MAGIC LVALUE -- a substr or $#a item, B::SoN's
        # Lvalue -- and the program reads $_ by its name: the string or the
        # array as it is where $_ is read, not a copy made at the pass's start)
        my $magic = grep { $_->operation eq 'Lvalue' } @all;
        $b->{topic_written} = $writes ? 1 : 0;
        $aliased && ( $writes || ( $of_named && $elem_store || $var_stored || $magic || $handed ) && $b->reads_topic ) ? 1 : 0;
    };
}


# _grep_values($list) -> true for an unnamed list that is a grep's, of the
# items' values: B::SoN hands on values, not places, only where it proved the
# walking body stores into none of them. A copy reads as perl's alias would.
sub _grep_values ($c) {
    my @in = blessed($c) && $c->operation eq 'ArrayLiteral' && !defined $c->symbol ? $c->inputs->@* : ();
    my $phi = $in[0];
    return 0 unless @in == 1 && blessed($phi) && $phi->operation eq 'Phi' && blessed( $phi->region ) && $phi->region->operation eq 'Loop';
    my @made = grep { blessed($_) && !( $_->operation eq 'ArrayLiteral' && !defined $_->symbol && !$_->inputs->@* ) } $phi->inputs->@*;
    return @made && !grep { !( $_->operation eq 'ListAppend' && ( $_->collector // '' ) eq 'grep'
        && !( blessed( $_->inputs->[1] ) && $_->inputs->[1]->can('place') && $_->inputs->[1]->place ) ) } @made;
}

# _listed_items($list) -> the items of an unnamed list, through a choice of
# lists and the scalars one holds (an AliasList).
sub _listed_items ($c) {
    my ( %seen, @items );
    my @todo = ($c);
    while ( defined( my $x = shift @todo ) ) {
        next unless blessed($x) && !$seen{ refaddr($x) }++;
        if    ( $x->operation eq 'TernaryExpr' ) { push @todo, $x->inputs->@[ 1, 2 ] }
        elsif ( $x->operation =~ /\A(?:AliasList|Phi)\z/ || $x->operation eq 'ArrayLiteral' && !defined $x->symbol ) { push @todo, $x->inputs->@* }
        else  { push @items, $x }
    }
    return @items;
}

# topic_quiet($Loop) -> true where nothing the loop's body runs writes $_ or
# stores into an element of its item's kind ($kind: array or hash -- a
# hash store, a vivified `$n->{l}`, is no array element's): its own memory versions (back from its memory
# phi's back edge) and every sub they may call, transitively. There a copy
# of the element is what perl's alias would read: $_ aliases a fresh cell of
# it. (A callee T2 cannot tell, or a magic lvalue anywhere: not quiet.)
sub topic_quiet ($b, $L, $kind) {
    return 0 unless blessed($L) && $L->operation eq 'Loop';
    return $b->{topic_quiet}{ refaddr($L) }{$kind} //= do {
        my ($mphi) = grep { $_->operation eq 'Phi' && $_->memory && blessed( $_->region ) && refaddr( $_->region ) == refaddr($L) } ( $L->consumers // [] )->@*;
        my (%seen, @mine);
        my @q = $mphi ? grep { blessed($_) } $mphi->inputs->@[ 1 .. $mphi->inputs->$#* ] : ();
        while (defined( my $x = shift @q )) {
            next if $seen{ refaddr($x) }++ || refaddr($x) == refaddr($mphi);
            push @mine, $x;
            push @q, $x->operation eq 'Phi' ? grep( { blessed($_) } $x->inputs->@* ) : grep( { blessed($_) } $x->memory_operand );
        }
        my %callee_seen;
        my $all = [ _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} ) ];
        my $stirs;
        $stirs = sub ($x) {
            my $op = $x->operation;
            my $in0 = $x->inputs->[0];
            return 1 if $op eq 'EntryWrite' && blessed($in0) && ( $in0->symbol // '' ) eq '_' && $in0->is_package_scalar;
            return 1 if $op =~ /\A(?:RegexSubst|Transliterate|Chomp)\z/ && blessed($in0) && ( $in0->can('symbol') ? $in0->symbol // '' : '' ) eq '_';
            my $el = $op =~ /\A(?:Assign|Delete|ElemRestore)\z/ && blessed($in0) && $in0->operation =~ /\A(?:Subscript|Slice)\z/ ? $in0 : undef;
            return 1 if $el ? ( $el->kind // 'array' ) eq $kind : $op =~ /\A(?:Delete|ElemRestore)\z/;
            return 1 if $op eq 'Call' && $x->mutates_array && $kind eq 'array';
            if ( $op eq 'Call' && ( $x->dispatch_kind // '' ) ne 'builtin' ) {
                my @t;
                if ( ( $x->dispatch_kind // '' ) eq 'indirect' ) {   # (a closure's: the subs _code_held knows it may be)
                    my $held = blessed( $x->inputs->[0] ) ? _code_held( $x->inputs->[0], $all ) : undef;
                    return 1 unless $held && @$held;
                    for my $a (@$held) { my $s = $a->sub; return 1 unless blessed($s) && $s->can('graph') && $s->graph; push @t, $s }
                }
                else { @t = $b->call_targets($x) or return 1 }
                for my $t (@t) {
                    next if $callee_seen{ refaddr($t) }++;
                    return 1 if grep { $stirs->($_) } $t->graph->component;
                }
            }
            return 0;
        };
        my $quiet = $mphi && !( grep { $_->operation eq 'Lvalue' } @$all )
            && !grep { $stirs->($_) } @mine;
        undef $stirs;
        $quiet ? 1 : 0;
    };
}

# topic_written -> the program stores into $_ by its name (topic_alias).
sub topic_written ($b) { $b->topic_alias; return $b->{topic_written} }

# is_topic($n) -> $n is the package scalar $_ (main::_).
sub is_topic ($b, $n) {
    return blessed($n) && $n->is_package_scalar && $b->global_of($n) eq $b->global_named('main::_');
}

# topic_raw -> what $_'s alias holds now (topic_alias).
sub topic_raw ($b) { return $b->emit(op => 'GLoad', type => '%Slot', attr => { global => $b->global_named('my::0topic') }) }

# alias_saves($Loop) -> what $_ held before the loop (a GLoad), where the
# loop's body aliases $_ and the program reads it; else undef.
sub alias_saves ($b, $L) {
    my $mine = sub ($a) {
        my @todo = ( $a->inputs->@* );
        for (1 .. 8) {
            my @next;
            for my $x (grep { blessed($_) } @todo) {
                return 1 if $x->operation eq 'Phi' && blessed( $x->region ) && refaddr( $x->region ) == refaddr($L);
                push @next, $x->inputs->@* unless $x->operation eq 'Phi';
            }
            @todo = @next;
        }
        return 0;
    };
    return undef unless grep { $_->operation eq 'LocalAlias' && ( $_->name // '' ) eq '_' && $mine->($_) } +($b->{fn}{own_nodes} // [])->@*;
    return undef unless $b->reads_topic || $b->topic_alias;
    return $b->emit(op => 'GLoad', type => '%Slot', attr => { global => $b->global_named( $b->topic_alias ? 'my::0topic' : 'main::_' ) });
}

# loop_breaks($Loop) -> the control the program goes on from: A LOOP THAT
# LEAVES OR GOES ROUND FROM ITS BODY (B::SoN's `while (1) { ... next if C;
# ... last }`, a bare block's `redo`): no test at its head. Its body is walked
# from the Loop; an arm reaching the Loop's exit Region leaves (a way into
# the exit, merged after), one reaching its latch -- a control with no way on,
# or a Region of such -- goes round (the latch merged, its values the head
# phis' back edges).
sub loop_breaks ($b, $L) {
    my $R = $b->loop_exit($L);
    my @phis = grep { $_->operation eq 'Phi' && blessed($_->region) && refaddr($_->region) == refaddr($L)
                      && !$_->memory } ( $L->consumers // [] )->@*;
    my %seen;
    @phis = grep { !$seen{ refaddr($_) }++ && !_only_restores($_) } @phis;
    out('a loop phi with other than two ways in') if grep { scalar( $_->inputs->@* ) != 2 } @phis;
    $b->reads_before($_) for $b->{fn}{passed}->@*;
    $b->agg_settle;
    my $pre_memo = { $b->{fn}{memo}->%* };   # (what is made before the loop, its phis not yet: see agg_made_here)
    # (a grep's of its elements' places: a list of aliases, as @_ is)
    my @init = map {
        my $i0 = $_->inputs->[0];
        my @app = grep { blessed($_) && $_->operation eq "ListAppend" } $_->inputs->@*;
        $b->loop_type($_) eq '%Array*' && blessed($i0) && $i0->operation eq 'ArrayLiteral' && !$i0->inputs->@* && @app
            ? $b->emit(op => ( ( grep { $b->grep_of_places($_) } @app ) ? 'NewArgs' : 'NewArray' ), type => '%Array*')
            : $b->as($b->value($i0), $b->loop_type($_))
    } @phis;
    my $pre_end = $b->{fn}{cur};
    my $head = $b->new_block('loop');
    $pre_end->{term} = [ 'br', $head ];
    my @t2 = map {
        my $p = $b->emit(op => 'Phi', type => $b->loop_type($phis[$_]), inputs => [ $init[$_] ], attr => { from => [$pre_end] });
        $b->{fn}{memo}{ refaddr( $phis[$_] ) } = $p;
    } 0 .. $#phis;
    my @mphis = $L->memory_phis;
    $b->reads_before($_) for @mphis;
    push $b->{fn}{passed}->@*, @mphis;
    my $lx = { exit => $R, exits => [], latches => [], outer => $b->{fn}{loopx}, loop => $L, pass => $b->new_pass };
    my $outer_memo = $b->{fn}{memo};
    my ($head_memo, $returns);
    {
        local $b->{fn}{memo}  = { $b->{fn}{memo}->%* };
        local $b->{fn}{depth} = ( $b->{fn}{depth} // 0 ) + 1;
        local $b->{fn}{fresh_pass} = $lx->{pass};
        local $b->{fn}{lscope} = scope_key($L);
        local $b->{fn}{scope_in} = [ 'loop', $pre_memo ];
        local $b->{fn}{loopx} = $lx;
        $head_memo = { $b->{fn}{memo}->%* };
        my $e = $b->walk($L);
        # A LOOP WITH NO EXIT leaves by the program's Return: its body runs on
        # to the program's end (the only statement after it), from where the
        # walk goes on -- the loop never left another way.
        if ( !$R ) {
            my @s = defined $e ? $e->successors : ();
            out('a loop with no exit that does not run on to the Return')
                unless @s == 1 && refaddr( $s[0] ) == refaddr( $b->{fn}{ret} ) && !$b->{fn}{cur}{dead}
                && !$lx->{exits}->@* && !$lx->{outer} && !( $b->{fn}{evals} // [] )->@*;
            $returns = { ctl => $e, block => $b->{fn}{cur}, memo => $b->{fn}{memo} };
        }
        else {
            $b->loop_edge( $lx, $e, { block => $b->{fn}{cur}, memo => $b->{fn}{memo} } )
                || out('a loop body that ends neither going round nor leaving') if defined $e;
        }
    }
    $b->go_round( $lx, $head, $head_memo, \@phis, \@t2 );
    if ($returns) {
        ( $b->{fn}{cur}, $b->{fn}{memo} ) = $returns->@{qw(block memo)};
        return $returns->{ctl};
    }
    # THE EXIT: the ways out merged, with the exit Region's phis.
    my @out = grep { !$_->{block}{dead} } $lx->{exits}->@*;
    out('a loop that never leaves') unless @out;
    ( $b->{fn}{cur}, $b->{fn}{memo} ) = do { local $b->{fn}{depth} = ( $b->{fn}{depth} // 0 ) + 1; $b->merge_at( $R, 'exit', $outer_memo, @out ) };
    $b->grep_places_read_out( @phis, ( $R->consumers // [] )->@* );
    push $b->{fn}{passed}->@*, $R->memory_phis;
    return $R;
}

# go_round($lx, $head, $head_memo, \@phis, \@t2): THE LATCH of the loop $lx
# walked -- the ways round merged (one: that arm itself); its values are the
# head phis' back edges, and it goes back to the head.
sub go_round ($b, $lx, $head, $head_memo, $phis, $t2) {
    # (what is made here is the body's: in it, each pass -- a `\$x` or a cell
    # made for a back edge is the pass's there, as in the body)
    local $b->{fn}{depth} = ( $b->{fn}{depth} // 0 ) + 1;
    local $b->{fn}{fresh_pass} = $lx->{pass};
    my @lat = grep { !$_->{block}{dead} } $lx->{latches}->@*;
    # A LOOP NO WAY GOES ROUND (every pass dies: `for (1) { die }`) has no
    # latch: its head phis keep their one way in.
    return unless @lat;
    # A WAY ROUND THROUGH A REGION THAT FEEDS THE LATCH (a `redo` in a nested
    # arm): that Region merged first, its merge one way into the next.
    while (1) {
        my %by = map { ( refaddr($_->{region}) => $_->{region} ) } grep { $_->{region} } @lat;
        # (innermost first: a Region no other way round still comes into)
        my %fed = map { ( refaddr($_) => 1 ) } map { $_->out_regions } values %by;
        my ($inner) = grep { my $r = $_; my @o = $r->out_regions; @o == 1 && !$fed{ refaddr($r) } } values %by;
        last unless $inner;
        my ($outer) = $inner->out_regions;
        my @in = grep { $_->{region} && refaddr($_->{region}) == refaddr($inner) } @lat;
        my ( $blk, $memo ) = $b->merge_at( $inner, 'round', $head_memo, @in );
        @lat = ( ( grep { !( $_->{region} && refaddr($_->{region}) == refaddr($inner) ) } @lat ),
                 { block => $blk, memo => $memo, end => $inner, region => $outer } );
    }
    my %lr = map { ( ( $_->{region} ? refaddr( $_->{region} ) : 0 ) => $_->{region} ) } @lat;
    out('a loop whose ways round do not meet at one latch') if keys %lr > 1;
    my ($latch) = values %lr;
    my ( $lblk, $lmemo ) = blessed($latch) ? $b->merge_at( $latch, 'latch', $head_memo, @lat ) : ( $lat[0]{block}, $lat[0]{memo} );
    my @back;
    {
        local $b->{fn}{cur}  = $lblk;
        local $b->{fn}{memo} = $lmemo;
        local $b->{fn}{at_way} = 1;   # (each its way's value, made at its end)
        @back = map { $b->as($b->value($phis->[$_]->inputs->[1]), $t2->[$_]->type) } 0 .. $#$phis;
        $lblk = $b->{fn}{cur};
    }
    $lblk->{term} = [ 'br', $head ];
    for my $i (0 .. $#$t2) {
        push $t2->[$i]->inputs->@*, $back[$i];
        push $t2->[$i]->attr->{from}->@*, $lblk;
    }
}

# loop_exit($Loop) -> the Region the program goes on from after it: of the
# Regions B::SoN heads with it (its exit, and the merge of its ways round,
# which has no way on), the one with a way on.
sub loop_exit ($b, $L) {
    my @r = grep { $_->operation eq 'Region' && blessed( $_->head ) && refaddr( $_->head ) == refaddr($L) && $_->goes_on }
        +($b->{fn}{own_nodes} // [])->@*;
    out('a loop with more than one exit') if @r > 1;
    return $r[0];
}

# loop_jump($end, $arm) -> true (and recorded as a jump, see if_stmt) when an
# arm in a loop body ends at a merge out past the loop (`return 0 unless ...`
# reaching the sub's last merge): the walk after the loop joins it there.
sub loop_jump ($b, $e, $arm) {
    return 0 unless blessed($e) && !$e->successors;
    my @r = grep { $_->operation eq 'Region' } ( $e->consumers // [] )->@*;
    return 0 unless @r == 1 && $r[0]->goes_on;
    $b->jump_puts_back( $r[0], $arm );
    push $b->{fn}{jumps}{ refaddr( $r[0] ) }->@*, { %$arm, end => $e };
    return 1;
}

# jump_puts_back($Region, $arm): the arm leaves every loop aliasing $_ that is
# not round $Region (`return` out of a foreach): what $_ held before the
# outermost of them is put back at the arm's end, after what is read of $_ there.
sub jump_puts_back ($b, $r, $arm) {
    my $on = _ctl_reach($r);
    my ($out) = grep { my $end = $_->{loop}->inputs->[1]; !( blessed($end) && $on->{ refaddr($end) } ) } ( $b->{fn}{alias_open} // [] )->@*
        or return;
    local $b->{fn}{cur}    = $arm->{block};
    local $b->{fn}{memo}   = $arm->{memo};
    local $b->{fn}{passed} = $arm->{passed} // $b->{fn}{passed};
    for my $v ( $b->{fn}{passed}->@* ) { $b->reads_before( $v, sub ($n) { $b->is_topic($n) } ) }
    $b->emit(op => 'GStore', type => 'void', inputs => [ $out->{save} ], attr => { global => $b->global_named( $b->topic_alias ? 'my::0topic' : 'main::_' ) });
    $arm->{block} = $b->{fn}{cur};
}

# loop_edge($lx, $end, $arm) -> true (and recorded) when control $end leaves
# the loop $lx is walking (it feeds its exit Region) or goes round (it has no
# way on, or feeds only a Region that has none: the latch). A LOOP IT IS IN
# (`next OUTER`, `last OUTER` from an inner loop's body) is the one whose
# exit it feeds, or whose latch: the innermost the latch is not after.
sub loop_edge ($b, $lx, $e, $arm) {
    return 0 unless blessed($e);
    my @r = grep { $_->operation eq 'Region' } ( $e->consumers // [] )->@*;
    for ( my $x = $lx; $x; $x = $x->{outer} ) {
        if ( @r == 1 && $x->{exit} && refaddr( $r[0] ) == refaddr( $x->{exit} ) ) { $b->leaves_restore($lx, $x); push $x->{exits}->@*, { %$arm, end => $e }; return 1 }
    }
    return 0 if $e->successors;
    if ( !@r ) { push $lx->{latches}->@*, { %$arm, end => $e }; return 1 }
    if ( @r == 1 && !$r[0]->goes_on ) {
        my $x = $lx;
        $x = $x->{outer} while $x->{outer} && $x->{exit} && $r[0]->reached_by( $x->{exit} );
        $b->leaves_restore($lx, $x);
        push $x->{latches}->@*, { %$arm, end => $e, region => $r[0] };
        return 1;
    }
    return 0;
}

# leaves_restore($lx, $x): an edge from the loop $lx to the loop $x it is in
# (`next OUTER`, `last OUTER`) skips the exit of every loop between: one that
# puts $_ back there (a foreach aliasing it) is refused.
sub leaves_restore ($b, $lx, $x) {
    for ( my $y = $lx; $y && refaddr($y) != refaddr($x); $y = $y->{outer} ) {
        out('a jump out of a foreach aliasing $_ past its restore') if $y->{restores};
    }
}

# merge_at($Region, $name, $base, @arms) -> (block, memo): a block the arms (each
# {block, memo, end}, end a way into the Region) go on to, the Region's phis
# made there from each arm's value -- and the memo after it.
# (_only_restores($Phi): what a `local` under a condition saved, joined for its
# restore, which puts back what the frame holds: elem_restore)
sub _only_restores ($p, $seen = {}) {
    return 1 if $seen->{ refaddr($p) }++;
    my @c = grep { blessed($_) } ( $p->consumers // [] )->@*;
    return @c && !grep { !( $_->operation eq 'ElemRestore' || $_->operation eq 'Phi' && _only_restores( $_, $seen ) ) } @c;
}
sub merge_at ($b, $r, $name, $base, @preds) {   # $base: the memo where every arm began
    my @ways = grep { blessed($_) } $r->inputs->@*;
    # (one entry per way: a list slice of no match would be no entry, and the
    # ways after it shifted onto the wrong arms)
    my @pred_of = map { my $in = $_; my ($i) = grep { refaddr( $preds[$_]{end} ) == refaddr($in) } 0 .. $#preds; $i } @ways;
    my @live = grep { defined $pred_of[$_] } 0 .. $#ways;   # (a way from an arm that died, or an edge never taken, is no way in)
    my @phis = grep { $_->operation eq 'Phi' && blessed($_->region) && refaddr($_->region) == refaddr($r)
                      && !$_->memory } ( $r->consumers // [] )->@*;
    my %seen;
    @phis = grep { !$seen{ refaddr($_) }++ && !_only_restores($_) } @phis;
    my @made;
    for my $p (@phis) {
        my $ty = $b->phi_type($p);
        my @in;
        for my $k (@live) {
            my $pr = $preds[ $pred_of[$k] ];
            local $b->{fn}{cur}  = $pr->{block};
            local $b->{fn}{memo} = $pr->{memo};
            push @in, [ $b->phi_input( $p, $p->inputs->[$k], $ty ), $pr ];
            $pr->{block} = $b->{fn}{cur};
        }
        push @made, [ $p, $ty, \@in ];
    }
    my $join = $b->new_block($name);
    $_->{block}{term} = [ 'br', $join ] for @preds;
    local $b->{fn}{cur} = $join;
    my %memo = %$base;
    for my $m (@made) {
        my ( $p, $ty, $in ) = @$m;
        $memo{ refaddr($p) } = $b->emit(op => 'Phi', type => $ty, inputs => [ map { $_->[0] } @$in ], attr => { from => [ map { $_->[1]{block} } @$in ] });
    }
    return ( $join, \%memo );
}


# _restores_metaobject($EntryDef, $node) -> whether $node is a `\$x` of the
# same metaobject scalar (a local's save, its restore's value).
sub _restores_metaobject ( $t, $r ) {
    return 0 unless blessed($r) && $r->operation eq 'Ref';
    my $in = $r->inputs->[0];
    return blessed($in) && $in->operation eq 'EntryDef' && ( $in->sigil // '' ) eq '$'
        && ( $in->metaobject_class // '' ) eq $t->metaobject_class ? 1 : 0;
}

# _metaobject_store_known($EntryDef, $value): a store T2's runtime answers
# as perl -- $/ (readline's and chomp's separator) a constant: undef, or a
# string not empty -- or what a read of $/ itself answered (B::SoN's `local
# $/` where a return leaves before it: a store of undef, and one of the read
# made before it). Paragraph mode (""), a record read (\N) and what is not
# known here are refused by name.
sub _metaobject_store_known ( $t, $v ) {
    return unless $t->symbol eq '/';
    my $ok = blessed($v) && $v->operation eq 'Constant' && ( $v->const_type // '' ) ne 'ref'
        && ( !defined $v->value || length $v->value );
    $ok ||= blessed($v) && $v->operation eq 'EntryDef' && ( $v->sigil // '' ) eq '$'
        && ( $v->metaobject_class // '' ) eq $t->metaobject_class;
    out('a store to $/ of other than undef or a constant string not empty (paragraph mode, a record read, or a value not known here)') unless $ok;
}

# _is_restore_of($b, $EntryWrite) -> true for a local's restore of a package
# scalar: a bind of the name to a reference to a read of that same name (its
# save). Any other bind of the name is a glob bind (`*x = \EXPR`).
sub _is_restore_of ($b, $s) {
    my ( $t, $r ) = $s->inputs->@*;
    return 0 unless blessed($r) && $r->operation eq 'Ref';
    my $in = $r->inputs->[0];
    return blessed($in) && $in->is_package_scalar && $b->global_of($in) eq $b->global_of($t) ? 1 : 0;
}

1;
