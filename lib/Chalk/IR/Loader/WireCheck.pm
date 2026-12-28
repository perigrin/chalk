# ABOUTME: Checks a B::SoN wire before it is loaded for what chalk would lower wrong -- a read at no
# ABOUTME: memory version beside a write, a DESTROY, an argument a closure captured -- refused here, by name.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Grammar::Perl::BuiltinTable;
use Chalk::Grammar::Perl::TypeLibrary;

# WHY THE WIRE AND NOT THE GRAPH (docs: the IR audit of 2026-11-19). The
# loader drops what control does not reach, so a write B::SoN left floating
# is gone from the loaded graph, and a checker over that graph says "ok" of a
# program whose store was never made. Every rule here is a STOPGAP for a gap
# in the producer or the wire format: it refuses, it never repairs.
#
# AN EFFECT ON NO CONTROL CHAIN, and a division that may die floating, were
# refused here until wire v2 stage 6: on v2 the loader's invariant
# (WireInvariant) refuses a memory version off the chain, and B::SoN pins a
# division that may fault; with both rules off no audit probe changed.
# A DIE SKIPPING A `local`, a store in an eval that dies, and a die of a
# reference were refused here until wire v2 stage 8: on its `eval` profile a
# die's way out (Exc) carries the restores, $@ is stored from the exception
# in flight, and a die outside an eval puts its locals back before it. W6, a
# call or fault dying under a `local` in a sub with no eval, went with design
# B1: its way out is a rethrow edge (Exc, restores, Unwind marked rethrow),
# held by the loader's invariant (WireInvariant L7).
#
#   Chalk::IR::Loader::WireCheck->new( methods => \%wire_graphs, defined => \%every_graph )->check;
#
# `methods` is the wire's graphs the program may run (name => { nodes => [...] });
# `defined` holds every sub the program's own file defines, run or not (not a
# module's it loads: Config's DESTROY is of an object no program here makes).
# check() returns nothing, or dies "GAP: ...\n" at the first rule broken.
class Chalk::IR::Loader::WireCheck {
    field $methods :param;
    field $defined :param = {};    # every sub the program's own file defines (run or not): name => wire graph
    field %index;    # graph name => { by => { id => node }, cons => { id => [[consumer, slot], ...] } }

    # A store that is a node of its own (each takes memory as an input), a
    # print and a die: never off the chain.
    my %EFFECT_OP = map { $_ => 1 } qw(EntryWrite CellWrite Delete ElemRestore ScopeDrop LocalAlias Print Unwind);
    # A change in place of its first operand.
    my %IN_PLACE = map { $_ => 1 } qw(Assign CompoundAssign RegexSubst Transliterate Chomp);

    method _gap($why) { die "GAP: $why\n" }

    method _graph($name) {
        return $index{$name} //= do {
            my $ns = ( $methods->{$name} // $defined->{$name} // {} )->{nodes} // [];
            my @nodes = ref $ns eq 'HASH' ? values $ns->%* : $ns->@*;
            my ( %by, %cons );
            for my $n (@nodes) {
                $by{ $n->{id} } = $n;
                my $slot = 0;
                for my $in ( $self->_inputs($n) ) {
                    push $cons{$in}->@*, [ $n, $slot ] if defined $in;
                    $slot++;
                }
                # A READ AT A VERSION uses it (slot -1: no value slot). What
                # only follows it on the chain -- a Return, a die, a store, a
                # sub call -- does not.
                push $cons{ $n->{mem_in} }->@*, [ $n, -1 ]
                    if defined $n->{mem_in} && !$self->_follows_memory($n);
            }
            { nodes => [ sort { $a->{id} <=> $b->{id} } @nodes ], by => \%by, cons => \%cons };
        };
    }

    method _inputs($n) { return map { ref $_ ? $_->@* : $_ } ( $n->{inputs} // [] )->@* }
    # What a node is made from: its values and the memory version it reads.
    method _deps($n) { return ( $self->_inputs($n), $n->{mem_in} // () ) }
    # A node whose mem_in is where it stands on the chain, not what it reads.
    method _follows_memory($n) {
        return 1 if $n->{op} =~ /\A(?:Return|Unwind|Assign)\z/;
        return $self->_is_sub_call($n);
    }
    method _f( $n, $key ) { return ( $n->{fields} // {} )->{$key} }
    method _pinned($n) { return defined $n->{control_in} ? 1 : 0 }

    method _is_sub_call($n) { return $n->{op} eq 'Call' && ( $self->_f( $n, 'dispatch_kind' ) // '' ) ne 'builtin' ? 1 : 0 }

    method _builtin_fact( $n, $column ) {
        return undef unless $n->{op} eq 'Call' && ( $self->_f( $n, 'dispatch_kind' ) // '' ) eq 'builtin';
        return Chalk::Grammar::Perl::BuiltinTable::fact( $self->_f( $n, 'name' ), $column );
    }
    method _is_bless($n)   { return ( $self->_builtin_fact( $n, 'kind' ) // '' ) eq 'blesses' ? 1 : 0 }

    method _inert($name) {
        my $g = $self->_graph($name);
        for my $n ( $g->{nodes}->@* ) {
            return 0 if $self->_pinned($n) && $n->{op} ne 'Return';
            return 0 if $n->{op} eq 'MemStart' && grep { $_->[0]{op} ne 'Return' } ( $g->{cons}{ $n->{id} } // [] )->@*;
            return 0 if $n->{op} eq 'Call' || $EFFECT_OP{ $n->{op} } || $IN_PLACE{ $n->{op} };
        }
        return 1;
    }

    # ------------------------------------------------------------------
    # W10. A `my` ARRAY OR HASH A SUB ALSO REACHES (B::SoN's `shared`),
    # flattened beside a sub call -- in one list, one call's arguments, one
    # join: the call may change it, and T2 reads such an aggregate where the
    # list is made, after the call -- `(@a, f())` with f pushing onto @a gave
    # `1 2 0` for `1 0`.
    # ------------------------------------------------------------------
    method _shared_aggregate_read_before_a_call($name) {
        my $g = $self->_graph($name);
        my $call = sub ($id) {
            my $c = $g->{by}{ $id // '' } // return 0;
            $c = $g->{by}{ ( $self->_inputs($c) )[0] // '' } // return 0 while $c->{op} eq 'Coerce';
            return $c->{op} eq 'Call' && ( $self->_f( $c, 'dispatch_kind' ) // '' ) ne 'builtin';
        };
        my $agg = sub ($id) {
            my $n = $g->{by}{ $id // '' } // return 0;
            return $n->{op} eq 'LexicalAccess' && $self->_f( $n, 'shared' ) && ( $self->_f( $n, 'sigil' ) // '' ) =~ /\A[\@%]\z/;
        };
        # NOT WHERE THE CALL CANNOT REACH IT (audit 8, R9): a sub, and every
        # sub it calls by name, names no aggregate of its sigil and name, and
        # makes no call T2 cannot follow. (One a call only stores into,
        # B::SoN reads as a slice of its elements then, at a version after.)
        my $call_of = sub ($id) {
            my $c = $g->{by}{ $id // '' } // return undef;
            $c = $g->{by}{ ( $self->_inputs($c) )[0] // '' } // return undef while $c->{op} eq 'Coerce';
            return $c;
        };
        for my $n ( $g->{nodes}->@* ) {
            my @in = grep { defined } $self->_inputs($n);
            # (AN ELEMENT's container, read, asked for or deleted, is not flattened: perl runs its key's
            # call, then looks it up in the aggregate as it is -- as T2 does.
            # Harness::LLI's `$version_of{ $class->path } //= ...`)
            # (nor is the array a push, an unshift or a splice changes: the call, then the change)
            my $place = $n->{op} =~ /\A(?:Subscript|Exists|Delete)\z/ || ( $self->_builtin_fact( $n, 'kind' ) // '' ) =~ /\A(?:adds_last|adds_first|spliced)\z/;
            for my $i ( grep { $agg->( $in[$_] ) && !( $place && $_ == 0 ) } 0 .. $#in ) {
                my $a = $g->{by}{ $in[$i] };
                my $key = ( $self->_f( $a, 'sigil' ) // '' ) . ( $self->_f( $a, 'symbol' ) // '' );
                $self->_gap("a `my` aggregate a sub also reaches, flattened beside a call that may change it (in $name)")
                    if grep { $self->_may_reach( $call_of->( $in[$_] ), $key, {} ) }
                       grep { $call->( $in[$_] ) } $i + 1 .. $#in;
            }
        }
        return;
    }

    # _may_reach($call, '@x', \%seen) -> the call may reach the `my`
    # aggregate @x: a call of no sub the wire holds, or a sub that names an
    # aggregate of that sigil and name or makes such a call. (A string eval,
    # a require or a do FILE names what it likes.)
    method _may_reach( $c, $key, $seen ) {
        return 1 unless ( $self->_f( $c, 'dispatch_kind' ) // '' ) eq 'direct';
        my $sub = $self->_f( $c, 'name' ) // return 1;
        return 0 if $seen->{$sub}++;
        my $m = $methods->{$sub} // $defined->{$sub} // return 1;
        my $ns = $m->{nodes} // return 1;
        for my $n ( ref $ns eq 'HASH' ? values $ns->%* : $ns->@* ) {
            return 1 if ( ( $self->_f( $n, 'sigil' ) // '' ) . ( $self->_f( $n, 'symbol' ) // '' ) ) eq $key;
            next unless $n->{op} eq 'Call';
            my $k = $self->_f( $n, 'dispatch_kind' ) // '';
            if ( $k eq 'builtin' ) {
                return 1 if ( $self->_f( $n, 'name' ) // '' ) =~ /\A(?:eval|entereval|require|dofile|do)\z/ || $self->_f( $n, 'string_eval' );
                next;
            }
            return 1 if $self->_may_reach( $n, $key, $seen );
        }
        return 0;
    }

    # ------------------------------------------------------------------
    # W9. A READ THROUGH AN ELEMENT THAT IS NOT THERE makes it in perl
    # (`$h->{b}{c}` leaves $h->{b} a hash); T2's read makes nothing.
    # Refused where B::SoN knows the element is missing (its stamp, Undef).
    # ------------------------------------------------------------------
    method _autovivifying_reads($name) {
        my $g = $self->_graph($name);
        for my $n ( grep { $_->{op} eq 'Subscript' && defined $_->{mem_in} } $g->{nodes}->@* ) {
            my $c = $g->{by}{ ( $self->_inputs($n) )[0] // '' } // next;
            next unless $c->{op} eq 'Subscript' && $c->{stamp} && $c->{stamp}->is('Undef');
            # (a store through it made it: `$r->{a}{b} = 3; print $r->{a}{b}`)
            next if grep { $_->[1] == 0 && ( $_->[0]{op} eq 'Assign' || $_->[0]{op} eq 'Subscript' && !defined $_->[0]{mem_in} ) } ( $g->{cons}{ $c->{id} } // [] )->@*;
            $self->_gap("a read through an element that is not there, which perl makes (autovivification) (in $name)");
        }
        return;
    }



    # A dereference pinned where it may die (of undef, under strict refs)
    # that nothing reads is not made by T2, and neither is its copy:
    # `my @l = @$r` of an undef $r, @l unused, did not die.
    method _unread_derefs($name) {
        my $g = $self->_graph($name);
        my @derefs = grep { $_->{op} eq 'PostfixDeref' && ( $self->_f( $_, 'sigil' ) // '' ) =~ /\A[\@%]\z/ } $g->{nodes}->@*;
        for my $n ( grep { $self->_pinned($_) && !( $g->{cons}{ $_->{id} } // [] )->@* } @derefs ) {
            my ($c) = $self->_inputs($n);
            my $of = $g->{by}{ $c // '' };
            next if defined $of && $of->{stamp} && $of->{stamp}->is(qw(ArrayRef HashRef));
            # (OF A KIND PERL DIES ON, B::SoN's deref stands where it dies and
            # T2 makes it there -- audit 8 R1, ttri0512: a `bless` its operand's kind.
            # Of a reference only: a Str stamp may still be undef, `$ENV{K}`)
            $of = $g->{by}{ ( $self->_inputs($of) )[0] // '' } // $of
                while defined $of && $of->{op} eq 'Call' && ( $self->_f( $of, 'name' ) // '' ) eq 'bless' && ( $self->_f( $of, 'dispatch_kind' ) // '' ) eq 'builtin' && ( $self->_inputs($of) )[0] && $g->{by}{ ( $self->_inputs($of) )[0] } != $of;
            next if defined $of && Chalk::Grammar::Perl::TypeLibrary::deref_dies_of( $self->_f( $n, q{sigil} ), $of->{stamp} ? $of->{stamp}->name : undef, 0 );
            next if grep { $_->{id} != $n->{id} && ( ( $self->_inputs($_) )[0] // -1 ) == ( $c // -2 ) && ( $g->{cons}{ $_->{id} } // [] )->@* } @derefs;
            $self->_gap("a dereference nothing reads, which may still die (of undef, under strict refs) (in $name)");
        }
        return;
    }

    # ------------------------------------------------------------------
    # PROGRAM-WIDE RULES.
    # ------------------------------------------------------------------
    method _all_nodes() { return map { my $name = $_; map { [ $name, $_ ] } $self->_graph($name)->{nodes}->@* } sort keys $methods->%* }

    # W5. `$_[N]` IS THE CALLER'S VARIABLE. T2 hands a captured variable to
    # a call by value, so a sub that writes its argument wrote a copy.
    method _captured_arguments_written() {
        my @writers = grep {
            my $g = $self->_graph($_);
            grep {
                my $t = $g->{by}{ ( $self->_inputs($_) )[0] // '' };
                $IN_PLACE{ $_->{op} } && defined $t && $t->{op} eq 'Subscript'
                    && ( ( $g->{by}{ ( $self->_inputs($t) )[0] // '' } // {} )->{op} // '' ) eq 'ArgsSource'
            } $g->{nodes}->@*
        } sort keys $methods->%* or return;
        my %writer = map { ( $_ => 1 ) } @writers;
        for my $e ( grep { $self->_is_sub_call( $_->[1] ) } $self->_all_nodes ) {
            my ( $name, $n ) = $e->@*;
            my $g = $self->_graph($name);
            next unless grep { ( ( $g->{by}{ $_ // '' } // {} )->{op} // '' ) eq 'CellRead' } $self->_inputs($n);
            my $callee = $self->_f( $n, 'name' ) // '';
            next if ( $self->_f( $n, 'dispatch_kind' ) // '' ) eq 'direct' && exists $methods->{$callee} && !$writer{$callee};
            $self->_gap("a captured variable passed to a sub that writes its argument (\$_[N] is the caller's variable; the closure would not see the write) (the call in $name)");
        }
        return;
    }

    # _two_readings($g, $return) -> its list and its scalar are the two merges
    # of one place (`return if ...; f()`): each way's one value read by both.
    method _two_readings( $g, $return ) {
        my @p = map { $g->{by}{ $_ // '' } } $self->_inputs($return);
        return @p == 2 && 2 == ( grep { defined && $_->{op} eq 'Phi' && !$self->_f( $_, 'memory' ) } @p )
            && ( $self->_f( $p[0], 'region' ) // -1 ) == ( $self->_f( $p[1], 'region' ) // -2 );
    }

    # A VALUE MADE IN ITS CALLER'S CONTEXT (`want: caller`) is a sub's value:
    # in a sub, and read only by its Return, or by a merge or a choice that is
    # so read (producer docs/research/2026-12-05-list-assign-targets-and-the-
    # caller-s-context.md, part 2, its V15). Chalk makes it by the context the
    # caller set; read by anything else it would be made in no context.
    method _caller_context_values($name) {
        my $g = $self->_graph($name);
        # (what follows it in control or in memory, or takes its way out when it
        # dies, reads no value of it)
        my $CONTROL = qr/\A(?:Region|Loop|If|Proj|Exc)\z/;
        my %ok;
        my $to_return;
        $to_return = sub ( $id, $seen ) {
            return $ok{$id} if exists $ok{$id};
            return 1 if $seen->{$id}++;    # (a loop of merges: its way out decides)
            my @c = grep { $_->[1] >= 0 && $_->[0]{op} !~ $CONTROL && !( $_->[0]{op} eq 'Phi' && $self->_f( $_->[0], 'memory' ) ) } ( $g->{cons}{$id} // [] )->@*;
            return $ok{$id} = @c && !grep {
                my ( $c, $i ) = @$_;
                !( $c->{op} eq 'Return' && ( $i == 0 || $self->_two_readings( $g, $c ) )
                   || ( $c->{op} eq 'Phi' && !$self->_f( $c, 'memory' ) || $c->{op} =~ /\A(?:And|Or|DefinedOr|TernaryExpr)\z/ )
                      && $to_return->( $c->{id}, $seen ) )
            } @c;
        };
        for my $n ( grep { ( $self->_f( $_, 'want' ) // '' ) eq 'caller' } $g->{nodes}->@* ) {
            $self->_gap("a value made in its caller's context in the program, which has no caller ($n->{op}#$n->{id} in $name)")
                if $name =~ /::__PROGRAM__\z/;
            $self->_gap( "a value made in its caller's context read by other than the sub's value ($n->{op}#$n->{id} in $name: "
                    . join( ', ', map { "$_->[0]{op}#$_->[0]{id}" } grep { $_->[1] >= 0 && $_->[0]{op} ne 'Return' && $_->[0]{op} !~ $CONTROL && !( $_->[0]{op} eq 'Phi' && $self->_f( $_->[0], 'memory' ) ) } ( $g->{cons}{ $n->{id} } // [] )->@* ) . ')' )
                unless $to_return->( $n->{id}, {} );
        }
        return;
    }

    method check() {
        # W8. A DESTROY runs where the wire says values go (ScopeDrop): refused
        # in a wire that says it nowhere,
        # where the program may bless into the DESTROY's package (a class
        # it names there, or one made at run time).
        # ANY CLASS MAY REACH IT: by @ISA, or through an AUTOLOAD perl calls
        # for DESTROY -- the match on the bless's own class name missed both
        # (audit 2026-11-22, W8). So any bless, in a program with either.
        my $says = grep { $_->[1]{op} eq 'ScopeDrop' } $self->_all_nodes;
        for my $d ( grep { /::AUTOLOAD\z/ || !$says && /::DESTROY\z/ } sort keys $defined->%* ) {
            # (one that does nothing -- Config's `sub DESTROY { }` -- is not missed)
            next if $self->_inert($d);
            next unless grep { $self->_is_bless( $_->[1] ) } $self->_all_nodes;
            $self->_gap("a DESTROY method ($d), or an AUTOLOAD perl calls for one: nothing on the wire says where an object goes, so it would never run");
        }
        for my $name ( sort keys $methods->%* ) {
            $self->_shared_aggregate_read_before_a_call($name);
            $self->_autovivifying_reads($name);
            $self->_unread_derefs($name);
            $self->_caller_context_values($name);
        }
        $self->_captured_arguments_written;
        return;
    }
}

1;
