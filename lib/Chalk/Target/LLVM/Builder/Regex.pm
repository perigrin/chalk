# ABOUTME: The LLVM builder's regexes, each a graph of its own: matches, split, s///, tr,
# ABOUTME: pos(), qr//, and the in-place string writes (methods of Chalk::Target::LLVM::Builder).
use 5.42.0;
use utf8;

package Chalk::Target::LLVM::Builder;


# REGEXES ARE GRAPHS. regex_result($match) -> the %Slot its matcher returns
# ([start, end, g1s, g1e, ...] or undef), made once where the match is.
# (A PATTERN'S FUNCTION CANNOT DIE, no code block among its arguments: called with
# no way out, as it gets here and in regex_split, translit and the rest -- emit, not emit_call.)
sub regex_result ($b, $m) {
    my $k = 'rx' . refaddr($m);
    return $b->{fn}{memo}{$k} if $b->{fn}{memo}{$k};
    my $r = $b->_run_match( $m, $k );
    $b->keep_groups( $m, $r ) if grep { $_->operation eq 'RegexCapture' && blessed( $_->mem_in ) } $m->consumers->@*;
    return $r;
}

# keep_groups($match, $result): A CAPTURE READ AT A MEMORY VERSION (B::SoN: a
# call since may have run its match again) reads the groups perl keeps with the
# match's op, one place for every call of its sub: the last result that matched,
# and its subject. kept_groups($match) -> where, two scalars of the program.
# (Named by the sub and the node: a sub's copy for a context has the same ids.)
sub keep_groups ($b, $m, $r) {
    my $matched = $b->emit(op => 'Defined', type => 'i1', inputs => [$r]);
    my @now = ( $r, $b->as( $b->value( $m->inputs->[0] ), '%Slot' ) );
    for my $at ( $b->kept_groups($m) ) {
        my $new = $b->emit(op => 'Select', type => '%Slot', inputs => [ $matched, shift @now, $b->emit(op => 'Load', type => '%Slot', inputs => [$at]) ]);
        $b->emit(op => 'Store', type => 'void', inputs => [ $new, $at ]);
    }
    return;
}
sub kept_groups ($b, $m) {
    my $sub = $b->{fn}{sub} // out('a capture of the main program read at a memory version');
    my $of  = join ' ', $sub->class ? $sub->class->name : '', $sub->name, $m->id;
    return map { $b->emit(op => 'GAddr', type => '%Slot*', attr => { global => $b->global_named("$_ of $of") }) } 'groups', 'subject';
}

# matched_text($node) -> the %Slot that a matcher reads as its text: that of an undef is empty.
sub matched_text ( $b, $n ) {
    my $is = $b->as( $b->value($n), '%Slot' );
    return $is if $n->stamp && $n->stamp->is_subtype( Chalk::MOP::Type->named('Str') );   # static type
    return $b->emit(op => 'Stringify', type => '%Slot', inputs => [$is]);
}

# _run_match($match, $key) -> what its matcher returns, kept in the memo as $key.
sub _run_match ($b, $m, $k) {
    my @code = $b->code_bodies($m);
    # A MATCH WHOSE BLOCKS RUN STORES what they store: every read of an earlier
    # version is made before it (a read between two such matches saw the second).
    my $subj = $b->matched_text( $m->inputs->[0] );
    my ( $pat, $flags ) = ( $m->can('pattern') ? $m->pattern : undef, $m->flags // '' );
    my $rlits;
    if ( $m->operation eq 'Match' ) {
        my $re = $m->inputs->[1];
        # INTERPOLATED: constants B::SoN folded, and \Q$x\E literals (arguments).
        if ( my ( $cp, $lits ) = _pattern_parts($re) ) { ( $pat, $rlits ) = ( $cp, $lits ) }
        else {
        # AGAINST A qr VALUE made elsewhere: its matcher, called (a string
        # there is a pattern built at run time: a stop where it is matched).
        unless ( blessed($re) && $re->operation eq 'Constant' && ( $re->const_type // '' ) eq 'regex' ) {
            # (a string by what makes it -- not by its stamp: B::SoN stamps a
            # qr value Str where it is also joined to one -- a pattern built at run time)
            out('a match against a pattern built at run time') if $re isa Chalk::IR::Node && $re->makes_a_string;
            out('a match against a qr value with flags of its own (' . $flags . ')') if $flags =~ /[^u]/;
            return $b->{fn}{memo}{$k} = $b->emit_call(op => 'QrMatch', type => '%Slot', inputs => [ $b->as( $b->value($re), '%Slot' ), $subj ]);
        }
        ( $pat, $flags ) = ( $re->value // '', join '', ( $re->can('flags') ? $re->flags // '' : '' ), $flags );
        }
    }
    # A WHOLE PATTERN THAT IS ONE POSTPONED SUBEXPRESSION, `/(??{ CODE })/`:
    # perl's match is the leftmost of the pattern CODE gives, its groups its
    # own (discarded). CODE only reading, how often perl runs it is unseen:
    # run once, its value -- a qr value -- matched as a match against it is
    # (a string there is a pattern built at run time: a stop, t2_qr_match).
    if ( $m->operation eq 'RegexMatch' && @code == 1 && $flags eq '' && ( $pat // '' ) =~ /\A\(\?\?\{.*\}\)\z/s ) {
        my $g = $Chalk::IR::Loader::CODE_GRAPHS{ $m->code_bodies->[0] };
        out('a postponed subexpression whose body does more than read')
            if grep { $_->operation !~ /\A(?:Start|MemStart|Return|Constant|LexicalAccess|CellParam|CellRead|EntryDef)\z/ } $g->component;
        out('a postponed subexpression whose match is read in list context') if _is_list($m);
        out('a group of a postponed subexpression\'s match read (its groups are its own)')
            if grep { $_->operation eq 'RegexCapture' && blessed( $_->inputs->[0] ) && refaddr( $_->inputs->[0] ) == refaddr($m) } _all_nodes( $b->{mop}, $b->{root_ret} // $b->{fn}{ret} );
        $b->emit(op => 'SetWant', type => 'void', inputs => [ $b->emit(op => 'Const', type => 'i1', attr => { value => 0 }) ]);
        my $qr = $b->emit_call(op => 'CallCode', type => '%Slot', inputs => [ $code[0], $b->emit(op => 'NewArray', type => '%Array*') ]);
        return $b->{fn}{memo}{$k} = $b->emit_call(op => 'QrMatch', type => '%Slot', inputs => [ $qr, $subj ]);
    }
    my @lit = map { $b->as( $b->value($_), '%Slot' ) } +($rlits // [])->@*;
    my %ro = @lit ? ( rlits => scalar @lit ) : ();
    $ro{codes} = scalar @code if @code;
    # m//g IN SCALAR CONTEXT, AND \G: from the subject's pos(), which a /g
    # match then moves (a failed one resets it, unless /c).
    if ( $flags =~ /g/ || _reads_pos($pat) ) {
        my ( $pc, $zc ) = $b->pos_cells( $m->inputs->[0] );
        my $fn = $b->regex_fn( $pat // '', $flags, 'gscalar', %ro );
        my $r = $b->emit(op => 'Call', type => '%Slot', inputs => [ $subj, $b->emit(op => 'Load', type => '%Slot', inputs => [$pc]), $b->emit(op => 'Load', type => '%Slot', inputs => [$zc]), @lit ], attr => { fn => $fn->{name} });
        $b->emit(op => 'PosUpdate', type => 'void', inputs => [ $r, $pc, $zc ], attr => { keep => $flags =~ /c/ ? 1 : 0 }) if $flags =~ /g/;
        return $b->{fn}{memo}{$k} = $r;
    }
    my $fn = $b->regex_fn( $pat // '', $flags, 'scalar', %ro );
    my %call = ( op => 'Call', type => '%Slot', inputs => [ $subj, @lit, @code ], attr => { fn => $fn->{name} } );
    return $b->{fn}{memo}{$k} = @code ? $b->emit_call(%call) : $b->emit(%call);
}

# code_bodies($match) -> a code value of each `(?{ ... })` body B::SoN lifted
# (in pattern order): arguments of the match's graph, which calls them.
sub code_bodies ($b, $m) {
    my @names = $m->can('code_bodies') && $m->code_bodies ? $m->code_bodies->@* : ();
    return map {
        my $g = $Chalk::IR::Loader::CODE_GRAPHS{$_} // out('a regex code block whose body B::SoN did not give');
        my $sub = $b->{rxcode}{$_} //= Chalk::MOP::Sub->new( name => $_, class => undef, graph => $g, params => ['@_'], uses_args => 1 );
        $b->emit(op => 'CodeOfFn', type => '%Slot', attr => { fn => $b->func( $sub, 'rxcode_' . scalar keys $b->{rxcode}->%* )->{name} });
    } @names;
}

# pos_cells($subject) -> the two cells of a variable's pos(): where its next m//g
# starts (undef: none) and where its last /g match was empty (perl's /g does
# not match empty there again). Made at the function's entry, undef.
sub pos_cells ($b, $n) {
    my ( $key, $name ) = _pos_key($n);
    out('a pos() of what is not a `my` scalar kept here') unless defined $key;
    return ( $b->{fn}{locs}{$key} //= [ map {
        my $p = Chalk::Target::LLVM::Node::_n(op => 'Alloca', type => '%Slot*', attr => { name => "pos($name)$_" });
        unshift $b->{fn}{blocks}[0]{nodes}->@*, $p;
        $p
    } 1, 2 ] )->@*;
}

# _pos_key($subject) -> (which scalar's pos() it is, a name for it): a `my`
# scalar kept here, or the item a loop is at of a list of new scalars; () else.
sub _pos_key ($n) {
    $n = _as_read($n) if blessed($n);
    return () unless blessed($n);
    if ( $n->operation eq 'LexicalAccess' ) {
        return () unless $n->is_location && ( $n->sigil // '$' ) eq '$';
        return ( 'pos#' . $n->name . '#' . ( $n->targ // '' ), $n->name );
    }
    my ( $list, $i ) = _loop_item($n) or return ();
    return ( 'pos#' . refaddr($list) . '#' . refaddr($i), 'item' );
}

# _loop_item($place) -> (list, index phi) of the item a loop is at, itself or
# through a reference to it, where the list's scalars are new ones no other
# holds (split's): their pos() is what this pass gives them. () else.
sub _loop_item ($n) {
    $n = $n->inputs->[0]->inputs->[0]
        if $n->operation eq 'PostfixDeref' && ( $n->sigil // '' ) eq '$' && $n->inputs->[0]->operation eq 'Ref';
    return () unless $n->operation eq 'Subscript';
    my ( $list, $i ) = $n->inputs->@*;
    return () unless $list->operation eq 'AliasList' && $list->is_of_new_scalars;
    return () unless $i->operation eq 'Phi' && $i->region->operation eq 'Loop';
    return ( $list, $i );
}

# _pos_subject($node) -> the scalar whose pos() a match or a pos() reads or moves; undef else.
sub _pos_subject ($n) {
    my $op = $n->operation;
    return $n->inputs->[0] if $op =~ /\A(?:RegexMatch|Match)\z/
        ? ( $n->flags // '' ) =~ /g/ || _reads_pos( $n->can('pattern') ? $n->pattern : undef ) : $op eq 'Call' && $n->gives_match_offset;
    return undef;
}

# pos_of_items($Loop): a pass begins, its item a new scalar: no pos() yet.
sub pos_of_items ($b, $loop) {
    my %seen;
    for my $n ( grep { blessed($_) } map { _pos_subject($_) } +( $b->{fn}{own_nodes} // [] )->@* ) {
        my ( $list, $i ) = _loop_item( _as_read($n) ) or next;
        next if refaddr( $i->region ) != refaddr($loop) || $seen{ refaddr($i) }++;
        $b->emit(op => 'Store', type => 'void', inputs => [ $b->emit(op => 'Undef', type => '%Slot'), $_ ]) for $b->pos_cells($n);
    }
    return;
}

# _reads_pos($pattern) -> it holds \G, a match where pos() is (in `\\G`, a
# backslash and a G, the G is no part of an escape).
sub _reads_pos ($pat) { return ( $pat // '' ) =~ /\A(?:[^\\]|\\[^G])*\\G/s ? 1 : 0 }

# pos_reset($target): a variable written has no pos() (perl's), if it keeps one.
sub pos_reset ($b, $to) {
    my ( $key, $name ) = _pos_key($to) or return;
    return unless grep { ( ( _pos_key( _pos_subject($_) ) )[0] // '' ) eq $key } +($b->{fn}{own_nodes} // [])->@*;
    $b->emit(op => 'Store', type => 'void', inputs => [ $b->emit(op => 'Undef', type => '%Slot'), $_ ]) for $b->pos_cells($to);
}

# match_truth($match) -> whether it matched: a match's value in scalar context.
sub match_truth ($b, $m) { return $b->emit(op => 'Defined', type => 'i1', inputs => [ $b->regex_result($m) ]) }

# regex_list($match) -> an array ref of what the match gives in list context.
sub regex_list ($b, $m) {
    my $k = 'rxl' . refaddr($m);
    return $b->{fn}{memo}{$k} if $b->{fn}{memo}{$k};
    out('a regex match with code blocks') if $m->can('code_bodies') && $m->code_bodies && $m->code_bodies->@*;
    my ( $pat, $flags ) = ( $m->can('pattern') ? $m->pattern : undef, $m->flags // '' );
    my $rlits;
    if ( $m->operation eq 'Match' ) {
        my $re = $m->inputs->[1];
        if ( my ( $cp, $lits ) = _pattern_parts($re) ) { ( $pat, $rlits ) = ( $cp, $lits ) }
        else {
            out('a match in list context against a qr value made elsewhere')
                unless blessed($re) && $re->operation eq 'Constant' && ( $re->const_type // '' ) eq 'regex';
            ( $pat, $flags ) = ( $re->value // '', join '', ( $re->can('flags') ? $re->flags // '' : '' ), $flags );
        }
    }
    my @lit = map { $b->as( $b->value($_), '%Slot' ) } +($rlits // [])->@*;
    # m//g OF A SCALAR THAT KEEPS A pos() starts where it is, and leaves
    # pos() undef (its last try fails). Of another, pos() is never set: a
    # scalar m//g of it is refused (pos_cells). Audit 6, U9: un64 un65.
    my $sn = $m->inputs->[0];
    my $pos = $flags =~ /g/ && scalar( () = _pos_key($sn) );
    out('an m//gc in list context (pos() kept at its last match)') if $pos && $flags =~ /c/;
    my @from = $pos ? map { $b->emit(op => 'Load', type => '%Slot', inputs => [$_]) } $b->pos_cells($sn) : ();
    my $fn = $b->regex_fn( $pat // '', $flags, $flags =~ /g/ ? 'all' : 'list', @lit ? ( rlits => scalar @lit ) : (), $pos ? ( from => 1 ) : () );
    my $subj = $b->matched_text($sn);
    my $r = $b->{fn}{memo}{$k} = $b->emit(op => 'Call', type => '%Slot', inputs => [ $subj, @from, @lit ], attr => { fn => $fn->{name} });
    $b->emit(op => 'Store', type => 'void', inputs => [ $b->emit(op => 'Undef', type => '%Slot'), $_ ]) for $pos ? $b->pos_cells($sn) : ();
    return $r;
}

# regex_split($Call) -> an array ref of split's fields: its pattern's graph
# (the split flavor) given the subject and the limit. A pattern built at run
# time has no graph: refused.
sub regex_split ($b, $c) {
    my $k = 'rxp' . refaddr($c);
    return $b->{fn}{memo}{$k} if $b->{fn}{memo}{$k};
    my ( $pat, $subj, $limit ) = grep { blessed($_) } $c->inputs->@*;
    out('a split of no subject') unless blessed($subj);
    my $fn;
    if ( blessed($pat) && $pat->operation eq 'Constant' && ( $pat->const_type // '' ) eq 'string' && ( $pat->value // '' ) eq ' ' ) {
        $fn = $b->regex_fn( ' ', '', 'split', awk => 1 );
    }
    my @lit;
    if ( blessed($pat) && $pat->operation eq 'Constant' && ( $pat->const_type // '' ) eq 'regex' ) {
        $fn = $b->regex_fn( $pat->value // '', ( $pat->can('flags') ? $pat->flags // '' : '' ), 'split' );
    }
    elsif ( !$fn && ( my ( $cp, $lits ) = _pattern_parts($pat) ) ) {
        @lit = map { $b->as( $b->value($_), '%Slot' ) } @$lits;
        $fn = $b->regex_fn( $cp, '', 'split', @lit ? ( rlits => scalar @lit ) : () );
    }
    out('a split by a pattern built at run time') unless $fn;
    my @args = ( $b->matched_text($subj), blessed($limit) ? $b->as( $b->value($limit), '%Slot' ) : $b->as( $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }), '%Slot' ), @lit );
    return $b->{fn}{memo}{$k} = $b->emit(op => 'Call', type => '%Slot', inputs => \@args, attr => { fn => $fn->{name} });
}

# regex_subst($RegexSubst) -> the %Slot its graph (the subst flavor) gives:
# [the new string, how many it replaced], made once where it stands.
sub regex_subst ($b, $s) {
    my $k = 'rxs' . refaddr($s);
    return $b->{fn}{memo}{$k} if $b->{fn}{memo}{$k};
    out('an s/// with code blocks') if $s->can('code_bodies') && $s->code_bodies && $s->code_bodies->@*;
    out('an s/// with an empty pattern (the last pattern that matched)') if ( $s->pattern // '' ) eq '' && !$s->pattern_is_input;
    # s///ge: ITS BODY CALLED PER MATCH by the subst graph (percall), which
    # stores the match's $& $1.. where the body's captures read them.
    if ( $s->can('replacement_body') && defined( my $body = $s->replacement_body ) ) {
        my $g = $Chalk::IR::Loader::CODE_GRAPHS{$body} // out('an s///e replacement whose body B::SoN did not give');
        out('an s///e replacement holding an s///e (its matches would overwrite the captures it reads)')
            if grep { $_->operation eq 'RegexSubst' && $_->can('replacement_body') && defined $_->replacement_body }
               $g->component;
        my $sub = $b->{rxcode}{$body} //= Chalk::MOP::Sub->new( name => $body, class => undef, graph => $g, params => ['@_'], uses_args => 1 );
        my $code = $b->emit(op => 'CodeOfFn', type => '%Slot', attr => { fn => $b->func( $sub, 'rxrepl_' . scalar keys $b->{rxcode}->%* )->{name} });
        ( my $flags = $s->flags // '' ) =~ s/[er]//g;
        my $subj = $b->matched_text( $s->inputs->[0] );
        # (this s/// is a reader of a version passed too: not made again from inside itself)
        local $b->{fn}{building}{ refaddr($s) } = 1;
        return $b->{fn}{memo}{$k} = $b->subst_call( $s, $flags, { percall => 1 }, $subj, $code );
    }
    # A COMPUTED REPLACEMENT is the input after the subject (and a pattern
    # input): B::SoN makes it in the arm of a match of its own -- ONCE.
    my ($repl) = grep { blessed($_) } $s->inputs->@[ ( $s->pattern_is_input ? 2 : 1 ) .. $s->inputs->$#* ];
    my $flags = $s->flags // '';
    out('an s///g whose replacement is made per match (B::SoN computes it once)') if $repl && $flags =~ /g/;
    $flags =~ s/[er]//g;
    my @args = ( $b->matched_text( $s->inputs->[0] ) );
    push @args, $b->subst_replacement( $s, $repl ) if $repl;
    return $b->{fn}{memo}{$k} = $b->subst_call( $s, $flags, $repl ? { computed => 1 } : { replacement => $s->replacement // '' }, @args );
}

# _as_read($subject) -> it, before a Coerce to the string a match reads of it.
sub _as_read ($n) { return $n->operation eq 'Coerce' && $n->to_repr eq 'Str' ? $n->inputs->[0] : $n }

# subst_replacement($RegexSubst, $repl) -> the %Slot of a computed replacement.
# ITS CAPTURES ($1 in `s/(y)/$1/`) are of a match B::SoN gives of the subst's
# own subject and pattern: perl reads them only where the subst matched. Made
# in the arm where that match succeeded (undef in the other, never used).
sub subst_replacement ($b, $s, $repl) {
    my (%own, @todo, %seen);
    @todo = ($repl);
    while ( my $x = shift @todo ) {
        next unless blessed($x) && !$seen{ refaddr($x) }++;
        if ( $x->operation eq 'RegexCapture' ) {
            my $m = $x->inputs->[0];
            $own{ refaddr($m) } = $m
                if blessed($m) && $m->operation eq 'RegexMatch' && !( $m->can('control_in') && blessed( $m->control_in ) )
                && blessed( $m->inputs->[0] ) && refaddr( _as_read( $m->inputs->[0] ) ) == refaddr( _as_read( $s->inputs->[0] ) )
                && ( $m->pattern // '' ) eq ( $s->pattern // "\0" ) && !$s->pattern_is_input
                && ( $m->flags // '' ) =~ s/[gcer]//gr eq ( $s->flags // '' ) =~ s/[gcer]//gr;
            next;
        }
        push @todo, grep { !( $_->can('is_memory_version') && $_->is_memory_version ) } grep { blessed($_) } $x->inputs->@*
            unless $x->operation =~ /\A(?:Phi|LexicalAccess|EntryDef)\z/;
    }
    return $b->as( $b->value($repl), '%Slot' ) unless %own;
    out('an s/// whose replacement reads the captures of more than one match') if keys %own > 1;
    my ($m) = values %own;
    my $cond = $b->emit(op => 'Defined', type => 'i1', inputs => [ $b->regex_result($m) ]);
    my $from = $b->{fn}{cur};
    my $tb = $b->new_block('then');
    my $tv;
    { local $b->{fn}{memo} = { $b->{fn}{memo}->%* };
      local $b->{fn}{rx_ok} = { ( $b->{fn}{rx_ok} // {} )->%*, refaddr($m) => 1 };
      $tv = $b->as( $b->value($repl), '%Slot' ); }
    my $tend = $b->{fn}{cur};
    my $eb = $b->new_block('else');
    my $ev = $b->emit(op => 'Undef', type => '%Slot');
    my $jb = $b->new_block('join');
    $from->{term} = [ 'condbr', $cond, $tb, $eb ];
    $tend->{term} = [ 'br', $jb ];
    $eb->{term} = [ 'br', $jb ];
    return $b->emit(op => 'Phi', type => '%Slot', inputs => [ $tv, $ev ], attr => { from => [ $tend, $eb ] });
}

# subst_call($RegexSubst, $flags, \%opts, @args) -> what its subst graph gives.
# AN INTERPOLATED PATTERN (input 1) that is one of a few constant strings (a
# choice of them, concatenated: File::Temp's `X(?=X*$end)`) has a matcher for
# each, the one it is picked at run time; any other is not T2's.
sub subst_call ($b, $s, $flags, $ro, @args) {
    unless ( $s->pattern_is_input ) {
        my $fn = $b->regex_fn( $s->pattern, $flags, 'subst', %$ro );
        return $b->emit_call(op => 'Call', type => '%Slot', inputs => \@args, attr => { fn => $fn->{name} });
    }
    my $pn   = $s->inputs->[1];
    my @pats = $pn isa Chalk::IR::Node ? $pn->const_choices : ();
    out('an s/// whose pattern is made at run time of what is not a few constants') unless @pats && @pats <= 8;
    my @code = map { $b->emit(op => 'CodeOfFn', type => '%Slot', attr => { fn => $b->regex_fn( $_, $flags, 'subst', %$ro )->{name} }) } @pats;
    my $p    = $b->as( $b->value($pn), '%Str' );
    my $code = $code[-1];   # (the pattern is one of them: the choices are all it can be)
    for my $i ( reverse 0 .. $#pats - 1 ) {
        my $cmp = $b->emit(op => 'StrCmp', type => 'i64', inputs => [ $p, $b->as( $b->const_str( $pats[$i] ), '%Str' ) ]);
        my $eq  = $b->emit(op => 'Cmp', type => 'i1', inputs => [ $cmp, $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }) ], attr => { op => 'eq' });
        $code = $b->emit(op => 'Select', type => '%Slot', inputs => [ $eq, $code[$i], $code ]);
    }
    my $arr = $b->emit(op => 'NewArray', type => '%Array*');
    $b->emit(op => 'APush', type => 'void', inputs => [ $arr, $_ ]) for @args;
    return $b->emit_call(op => 'CallCode', type => '%Slot', inputs => [ $code, $arr ]);
}

# translit($Transliterate) -> the %Slot tr's graph gives: [the new string,
# how many characters it matched], made once where it stands.
sub translit ($b, $t) {
    my $k = 'rxt' . refaddr($t);
    return $b->{fn}{memo}{$k} if $b->{fn}{memo}{$k};
    my $key = join "\0", 'tr', $t->from // '', $t->to // '', $t->flags // '';
    my $sub = $b->{rxsub}{$key} //= do {
        my $w = eval { Chalk::Regex::Graph::translit( $t->from // '', $t->to // '', ( $t->flags // '' ) =~ s/r//gr ) };
        out( 'a tr: ' . ( $@ =~ s/\A(?:GAP: )?//r =~ s/\n.*//sr ) ) unless $w;
        Chalk::MOP::Sub->new( name => 'tr', class => undef, graph => $b->_branch_graph( Chalk::IR::Loader::_deserialize_graph($w) ), params => ['@_'], uses_args => 1 );
    };
    my $fn = $b->func( $sub, 'tr_' . scalar keys $b->{rxsub}->%* );
    return $b->{fn}{memo}{$k} = $b->emit(op => 'Call', type => '%Slot', inputs => [ $b->matched_text( $t->inputs->[0] ) ], attr => { fn => $fn->{name} });
}

# regex_subst_part($RegexSubst, $i) -> element i of what it gives (0 the new
# string). Where it replaced nothing, 0 is what perl leaves: in place the value
# as it was, undef or a number too; with /r its text, but undef of undef, which
# a tr///r alone makes text.
sub regex_subst_part ($b, $s, $i) {
    my $tr   = $s->operation eq 'Transliterate';
    my $arr  = $b->emit(op => 'ADeref', type => '%Array*', inputs => [ $tr ? $b->translit($s) : $b->regex_subst($s) ]);
    my $part = sub ($at) { $b->emit(op => 'AGet', type => '%Slot', inputs => [ $arr, $b->emit(op => 'Const', type => 'i64', attr => { value => $at }) ]) };
    return $part->($i) if $i || $tr && !$s->is_in_place;
    my $new  = $part->(0);
    my $was  = $b->as( $b->value( $s->inputs->[0] ), '%Slot' );
    my $kept = $s->is_in_place ? $was : $b->emit(op => 'Select', type => '%Slot', inputs => [ $b->emit(op => 'Defined', type => 'i1', inputs => [$was]), $new, $was ]);
    return $b->emit(op => 'Select', type => '%Slot', inputs => [ $b->_none_replaced( $part->(1) ), $kept, $new ]);
}

# _none_replaced($count) -> is the count of a substitution 0?
sub _none_replaced ($b, $n) {
    return $b->emit(op => 'Cmp', type => 'i1', inputs => [ $b->as( $n, 'i64' ), $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }) ], attr => { op => 'eq' });
}

# regex_subst_count($RegexSubst) -> what s/// gives in place: how many it
# replaced, or "" (perl's false) for none.
sub regex_subst_count ($b, $s) {
    my $n = $b->regex_subst_part( $s, 1 );
    return $n if $s->operation eq 'Transliterate';   # (tr's count is a number: 0 too)
    return $b->emit(op => 'Select', type => '%Slot', inputs => [ $b->_none_replaced($n), $b->as( $b->const_str(''), '%Slot' ), $n ]);
}

# substr_write($Call): substr($s, o, l, R) where it stands -- $s a `my` scalar
# kept here: its new string stored; the call's value the part it replaced.
sub substr_write ($b, $s) {
    my @a = grep { blessed($_) } $s->inputs->@*;
    out('a substr statement of other than four arguments') unless @a == 4;
    my $pad = $a[0];
    out('a four-argument substr of what is not a `my` scalar kept here')
        unless $pad->operation eq 'LexicalAccess' && ( $pad->sigil // '' ) eq '$' && $pad->is_location;
    my $old = $b->ustr($pad);
    my $off = $b->as( $b->value( $a[1] ), 'i64' );
    my $len = $b->as( $b->value( $a[2] ), 'i64' );
    my $rep = $b->ustr( $a[3] );
    # (OUTSIDE THE STRING a substr that is written dies: stopped)
    my $yes = $b->emit(op => 'Const', type => 'i1', attr => { value => 1 });
    my $part = $b->emit(op => 'Substr', type => '%Slot', inputs => [ $old, $off, $len, $yes, $yes ]);
    my $new = $b->emit(op => 'SubstrRep', type => '%Slot', inputs => [ $old, $off, $len, $rep ]);
    $b->emit(op => 'Store', type => 'void', inputs => [ $new, $b->location($pad) ]);
    $b->pos_reset($pad);
    $b->{fn}{memo}{ refaddr($s) } = $part;
}

# regex_subst_stmt($RegexSubst): an s/// where it stands -- in place (not /r):
# its new string stored into its subject, a `my` scalar kept here.
sub regex_subst_stmt ($b, $s) {
    my $subj = $s->inputs->[0];
    my $new = $b->regex_subst_part( $s, 0 );
    return unless $s->is_in_place;   # (its value is the new string: what reads it reads)
    out('an s/// or tr in place of what is not a `my` scalar kept here')
        unless $subj->operation eq 'LexicalAccess' && ( $subj->sigil // '' ) eq '$' && $subj->is_location;
    my $ptr = $b->location($subj);
    $b->emit(op => 'Store', type => 'void', inputs => [ $new, $ptr ]);
    $b->pos_reset($subj);
}

# qr_value($Constant) -> a qr// value: an object of class Regexp holding perl's
# string of it (`pattern`) and its matcher, the pattern's graph, as a code
# value (`matcher`) -- a match against the value calls it (QrMatch).
sub qr_value ($b, $c) {
    my $flags = $c->can('flags') ? $c->flags // '' : '';
    my $fn = $b->regex_fn( $c->value // '', $flags );
    my %f = map { ( $_ => 1 ) } split //, $flags;
    my $str = '(?^' . ( $f{u} ? 'u' : '' ) . join( '', grep { $f{$_} } qw(m s i x) ) . ':' . ( $c->value // '' ) . ')';
    my $h = $b->emit(op => 'HNew', type => '%Slot');
    $b->emit(op => 'HSet', type => 'void', inputs => [ $h, $b->const_str('pattern'), $b->as( $b->const_str($str), '%Slot' ) ]);
    $b->emit(op => 'HSet', type => 'void', inputs => [ $h, $b->const_str('matcher'), $b->emit(op => 'CodeOfFn', type => '%Slot', attr => { fn => $fn->{name} }) ]);
    return $b->emit(op => 'Bless', type => '%Slot', inputs => [ $h, $b->const_str('Regexp') ]);
}

# regex_fn($pattern, $flags) -> the function its graph (Chalk::Regex::Graph) is,
# one per pattern and flags (its graph is wire v2, as B::SoN's are).
sub regex_fn ($b, $pat, $flags, $flavor = undef, %o) {
    $flavor //= 'scalar';
    my $key = join "\0", $flavor, $flags, $pat, map { ( $_, $o{$_} ) } sort keys %o;
    return $b->func( $b->{rxsub}{$key}, 'regex' ) if $b->{rxsub}{$key};
    # (a program whose strings are all bytes -- no string constant past ASCII,
    # no utf8::decode: each character is a byte, \w \s \d \b past ASCII its
    # Latin-1 one's, not stopped)
    my $w = eval { Chalk::Regex::Graph::matcher( $pat, $flags, $flavor, %o, bytes => $b->past_ascii ? 0 : 1 ) };
    out( 'a regex: ' . ( $@ =~ s/\A(?:GAP: )?//r =~ s/\n.*//sr ) ) unless $w;
    my $sub = $b->{rxsub}{$key} = Chalk::MOP::Sub->new(
        name => 'regex', class => undef, graph => $b->_branch_graph( Chalk::IR::Loader::_deserialize_graph($w) ),
        params => ['@_'], uses_args => 1 );
    # (no caller frame: perl's matcher is no sub, nor is the s///e body it calls)
    local $Chalk::Target::LLVM::Builder::FRAMES = 0;
    return $b->func( $sub, 'regex_' . scalar keys $b->{rxsub}->%* );
}

# carried_capture($RegexCapture) -> $N read right after its match, whether it
# succeeded or not (undef where it did not), kept for the merge after the arm:
# neither it nor a merge of it is read but where that match is known to have
# succeeded (value).
sub carried_capture ($b, $c) {
    my $m = $c->inputs->[0];
    $b->{fn}{memo}{ refaddr($c) } = $b->capture_or_undef($c);
    $b->{fn}{carried}{ refaddr($_) } = refaddr($m) for $c, grep { $_->operation eq 'Phi' } ( $c->consumers // [] )->@*;
}

# capture_or_undef($RegexCapture) -> $N, and undef where its match failed: for what is not read there.
sub capture_or_undef ($b, $c) {
    my $m  = $c->inputs->[0];
    my $rx = $b->regex_result($m);
    my $none = $b->emit(op => 'ARef', type => '%Slot', inputs => [ $b->emit(op => 'NewArray', type => '%Array*') ]);
    local $b->{fn}{memo}{ 'rx' . refaddr($m) } = $b->emit(op => 'Select', type => '%Slot', inputs => [ $b->emit(op => 'Defined', type => 'i1', inputs => [$rx]), $rx, $none ]);
    local $b->{fn}{rx_ok} = { ( $b->{fn}{rx_ok} // {} )->%*, refaddr($m) => 1 };
    return $b->regex_capture($c);
}

# regex_capture($RegexCapture) -> $N of the match it names: undef where its
# group took no part. Read only where that match is known to have succeeded
# (an if's or ?:'s arm on it): elsewhere perl reads the last match that did.
sub regex_capture ($b, $c) {
    my $m = $c->inputs->[0];
    out('a capture of no regex match') unless blessed($m) && $m->operation =~ /\A(?:RegexMatch|Match)\z/;
    # IN AN s///e BODY (its match has no subject: the one that called it): the
    # match's $& $1.. as the subst graph stored them, undef where none took part.
    if ( $m->operation eq 'RegexMatch' && !grep { blessed($_) } $m->inputs->@* ) {
        my $caps = $b->emit(op => 'GArray', type => '%Array*', attr => { global => $b->global_named('pkgarr::T2::SubstCaps') });
        return $b->as( $b->emit(op => 'AGet', type => '%Slot', inputs => [ $caps, $b->emit(op => 'Const', type => 'i64', attr => { value => $c->n }) ]), $b->type_of($c) );
    }
    # A CAPTURE OF A MATCH THAT MAY HAVE FAILED reads, in perl, the last match
    # that succeeded (here, or in a caller): where its own match was made on
    # the way here, it is read where that succeeded, and a failed one stops
    # the program at run time -- refused there, not answered wrong.
    unless ( ( $b->{fn}{rx_ok} // {} )->{ refaddr($m) } ) {
        # (one with no place of its own, whose value nothing has wanted yet, is made here)
        my $floats = !blessed( $m->control_in ) && ( $m->flags // '' ) !~ /g/ && !( $m->can('code_bodies') && $m->code_bodies && $m->code_bodies->@* );
        my $r = $b->{fn}{memo}{ 'rx' . refaddr($m) } // ( $floats ? $b->regex_result($m) : undef )
            // out('a capture read where its match may have failed (perl reads the last match that succeeded)');
        $b->emit(op => 'StopUnless', type => 'void', inputs => [ $b->emit(op => 'Defined', type => 'i1', inputs => [$r]),
            $b->const_str("a capture read where its match failed (perl reads the last match that succeeded): stopped (chalk, T2)\n") ]);
    }
    my $n = $c->n;
    out('a capture of no group of its pattern') if $n < 0;
    # ITS MATCH MADE IN AN ARM (of an &&) is not here: made again, which is
    # the same match unless running it changes something (pos, a code block).
    out('a capture of a /g match or one with code blocks, made again in another block')
        if !blessed( $c->mem_in ) && !$b->{fn}{memo}{ 'rx' . refaddr($m) } && ( ( $m->flags // '' ) =~ /g/ || ( $m->can('code_bodies') && $m->code_bodies && $m->code_bodies->@* ) );
    my ( $rx, $str ) = blessed( $c->mem_in )
        ? map { $b->emit(op => 'Load', type => '%Slot', inputs => [$_]) } $b->kept_groups($m)
        : ( $b->regex_result($m), $b->ustr( $m->inputs->[0] ) );
    $str = $b->emit(op => 'SlotUstr', type => '%Str', inputs => [$str]) if $str->type eq '%Slot';
    my $arr = $b->emit(op => 'ADeref', type => '%Array*', inputs => [$rx]);
    my ( $s, $e ) = map { $b->as( $b->emit(op => 'AGet', type => '%Slot', inputs => [ $arr, $b->emit(op => 'Const', type => 'i64', attr => { value => 2 * $n + $_ }) ]), 'i64' ) } 0, 1;
    my $len = $b->emit(op => 'Arith', type => 'i64', inputs => [ $e, $s ], attr => { op => 'sub' });
    my $yes = $b->emit(op => 'Const', type => 'i1', attr => { value => 1 });
    my $sub = $b->emit(op => 'Substr', type => '%Slot', inputs => [ $str, $s, $len, $yes, $yes ]);
    my $none = $b->emit(op => 'Cmp', type => 'i1', inputs => [ $s, $b->emit(op => 'Const', type => 'i64', attr => { value => 0 }) ], attr => { op => 'lt' });
    # A GROUP ITS PATTERN DOES NOT HAVE is undef: `$2` after `/(c)/` is not
    # the $2 of a match before it (its result is shorter than 2n+2)
    my $past = $b->emit(op => 'Cmp', type => 'i1', inputs => [ $b->emit(op => 'ALen', type => 'i64', inputs => [$arr]),
        $b->emit(op => 'Const', type => 'i64', attr => { value => 2 * $n + 2 }) ], attr => { op => 'lt' });
    $none = $b->emit(op => 'Select', type => 'i1', inputs => [ $past, $b->emit(op => 'Const', type => 'i1', attr => { value => 1 }), $none ]);
    return $b->as( $b->emit(op => 'Select', type => '%Slot', inputs => [ $none, $b->emit(op => 'Undef', type => '%Slot'), $sub ]), $b->type_of($c) );
}

# _pattern_parts($node) -> (pattern, [nodes]): an interpolated pattern of
# constants (B::SoN folded them) and \Q$x\E pieces -- each a literal known at
# run time, a placeholder in the pattern (Chalk::Regex::Parse::$RLIT + k) and
# an argument of its graph. () when it is anything else.
sub _pattern_parts ($n) {
    my @lits;
    my $walk;
    $walk = sub ($x) {
        return undef unless blessed($x);
        my $op = $x->operation;
        return $x->value // '' if $op eq 'Constant' && ( $x->const_type // '' ) =~ /\A(?:string|integer)\z/;
        return $walk->( $x->inputs->[0] ) if $op eq 'Coerce';
        if ( $op eq 'Concat' ) {
            my @p = map { $walk->($_) } grep { blessed($_) } $x->inputs->@*;
            return undef if grep { !defined } @p;
            return join '', @p;
        }
        if ( $op eq 'Call' && $x->quotes_metacharacters ) {
            my ($arg) = grep { blessed($_) } $x->inputs->@*;
            my $c = $arg isa Chalk::IR::Node ? $arg->const_pattern : undef;
            return quotemeta $c if defined $c;    # (known here: quoted here)
            return undef if @lits >= 32;
            push @lits, $arg;
            return chr( $Chalk::Regex::Parse::RLIT + $#lits );
        }
        return undef;
    };
    my $pat = $walk->($n);
    return defined $pat ? ( $pat, \@lits ) : ();
}

# _rx_arm(\%ok, $cond, $arm) -> the matches known to have succeeded in arm
# $arm (0 the true one) of a branch on $cond: a match, or not a match.
# (and the `defined` tests known true there: `$x // return` is If(Not(Defined($x))),
# $x defined on the way that goes on)
sub _rx_arm ($ok, $cond, $arm) {
    my %ok = +($ok // {})->%*;
    if ( blessed($cond) && $cond->operation =~ /\A(?:RegexMatch|Match)\z/ ) { $ok{ refaddr($cond) } = 1 if $arm == 0 }
    # `A && B` TRUE: both held; `A || B` FALSE: neither did.
    elsif ( blessed($cond) && ( $cond->operation eq 'And' && $arm == 0 || $cond->operation eq 'Or' && $arm == 1 ) ) {
        %ok = _rx_arm( _rx_arm( \%ok, $cond->inputs->[0], $arm ), $cond->inputs->[1], $arm )->%*;
    }
    elsif ( blessed($cond) && $cond->operation eq 'Not' && blessed( $cond->inputs->[0] ) && $cond->inputs->[0]->operation =~ /\A(?:RegexMatch|Match)\z/ ) {
        $ok{ refaddr( $cond->inputs->[0] ) } = 1 if $arm == 1;
    }
    # `A && MATCH` BUILT AS A BRANCH: the merge of the match and A, where A was false.
    elsif ( blessed($cond) && $cond->operation eq 'Phi' && $arm == 0 && blessed( $cond->region ) && $cond->region->operation eq 'Region' ) {
        my @in  = $cond->inputs->@*;
        my @ctl = $cond->region->inputs->@*;
        my @m   = grep { blessed( $in[$_] ) && $in[$_]->operation =~ /\A(?:RegexMatch|Match)\z/ } 0 .. $#in;
        my $was_false = sub ($k) {
            my $p = $ctl[$k];
            return blessed($p) && $p->operation eq 'Proj' && $p->index == 1 && $p->inputs->[0]->operation eq 'If'
                && blessed( $in[$k] ) && refaddr( $p->inputs->[0]->inputs->[1] ) == refaddr( $in[$k] );
        };
        $ok{ refaddr( $in[ $m[0] ] ) } = 1 if @m == 1 && !grep { $_ != $m[0] && !$was_false->($_) } 0 .. $#in;
    }
    elsif ( blessed($cond) && $cond->operation eq 'Defined' ) { $ok{ refaddr($cond) } = 1 if $arm == 0 }
    elsif ( blessed($cond) && $cond->operation eq 'Not' && blessed( $cond->inputs->[0] ) && $cond->inputs->[0]->operation eq 'Defined' ) {
        $ok{ refaddr( $cond->inputs->[0] ) } = 1 if $arm == 1;
    }
    return \%ok;
}

1;
