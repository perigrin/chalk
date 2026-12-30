# ABOUTME: The LLVM target's T2 entry: lower_program checks a program is T2's, builds it (Builder),
# ABOUTME: prints it (Printer).
use 5.42.0;
use utf8;

package Chalk::Target::LLVM::Lower;

use Chalk::Target::LLVM::Builder;
use Chalk::Target::LLVM::Ownership;
use Chalk::Target::LLVM::Printer;
use Chalk::IR::ReferenceFlow;   # may a reference's value reach a deref: T1's question

# _own($builder): the counts, in each function it built.
sub _own ($bld) {
    my @fns = ( $bld->{fn}, values +( $bld->{funcs} // {} )->%* );
    my $borrows = $bld->may_borrow;
    for my $fn (@fns) {
        Chalk::Target::LLVM::Ownership->new( blocks => $fn->{blocks}, borrows => $borrows )->place if $fn->{blocks} && $fn->{blocks}->@*;
    }
    return;
}

# lower_program($return_node) -> the module's text, or undef when T2 refuses
# the program.
# $PATH: what the last lower_program did -- { path => 't2' }, or
# { path => 'refused', why => T2's reason } -- read by whoever lowered (the
# pipeline puts it on its unit; Chalk::Target::LLVM::lower dies with the reason).
our $PATH;
sub lower_program ($class, $ret, %opt) {
    my $b = bless { fn => { blocks => [], memo => {} }, strs => {}, mop => $opt{mop} }, 'Chalk::Target::LLVM::Builder';
    if ( $ENV{CHALK_T2_CHECK_TYPES} ) {
        # (T1 has no type for a node that no value of the program is made from: T2 may make one, and nothing reads it)
        my %unread = map { ( refaddr($_) => 1 ) } Chalk::IR::Graph::own_nodes($ret);
        delete $unread{ refaddr($_) } for Chalk::IR::Graph->new( returns => [$ret] )->component;
        $b->{unread}      = \%unread;
        $b->{check_types} = 1;
    }
    # AN EVAL OR A TRY anywhere in the program (the whole program: a sub's own
    # nodes do not show its caller's try)
    $b->{has_eval} = scalar grep { $_->can('eval_id') && defined $_->eval_id || $_->operation eq 'TryCatch' }
        Chalk::Target::LLVM::Builder::_all_nodes($opt{mop}, $ret);
    # (a DESTROY's die comes back to what gave the object up)
    $b->{has_eval} ||= 1 if $b->destroys;

    # caller ANYWHERE: each call of a sub pushes its site, for caller to read.
    local $Chalk::Target::LLVM::Builder::FRAMES = scalar grep {
        $_->operation eq 'Call' && $_->reads_call_stack
    } Chalk::Target::LLVM::Builder::_all_nodes($opt{mop}, $ret);
    my $ok = eval {
        # THE MOP IS READ SEALED: an unsealed one may still change under the reader.
        Chalk::Target::LLVM::Builder::out('an unsealed MOP') if $opt{mop} && !$opt{mop}->is_sealed;
        # T2'S PASSES OVER T1: its choices branches, which values are lists.
        $b->_branch_choices($ret);
        # (nothing changes the program's nodes after: listed once)
        local $Chalk::Target::LLVM::Builder::NODES = {};
        local $Chalk::IR::Node::PostfixDeref::RESHAPED = {};
        # A LIST ASSIGN TO AN ARRAY OR HASH (which takes the rest of the list)
        # is list_assign's: on wire v2 an Assign is a record or on both chains
        # (the loader's L5), and one on both is placed, its reads at its
        # version or after. A RECORD of one (off both chains: nothing runs it)
        # is not T2's: one B::SoN left floating was never made, and its array
        # read empty (`my ($f, @rest) = (1, 2, 3)`: "1 " for "1 2 3").
        # AND ONE INTO SCALARS FROM A `my` ARRAY OR HASH KEPT IN MEMORY (one
        # B::SoN does not stamp Array or Hash): B::SoN bound its scalars by
        # place, the first to the array itself, on the chain or not (`my ($f,
        # $s) = @r`: "2 " for "2 3"; `my ($f) = @r` read after a pop: the count).
        {
            my @list_assigns = grep {
                $_->operation eq 'Assign' && $_->can('targets') && defined $_->targets
                    # (`my ($c, @x) = @_` is T2's: the arguments, taken by place)
                    && !( blessed( $_->inputs->[-1] ) && $_->inputs->[-1]->operation eq 'ArgsSource' )
            } Chalk::Target::LLVM::Builder::_all_nodes($opt{mop}, $ret);

            for my $a (@list_assigns) {
                my @in = $a->inputs->@*;
                my @t = splice @in, 0, $a->targets;
                my @agg = grep { blessed($_) && ( $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) =~ /\A[\@%]\z/
                                                  || $_->operation =~ /\A(?:ArrayLiteral|HashLiteral|EntryDef)\z/ && ( $_->can('sigil') ? $_->sigil // '' : '' ) ne '$' ) } @t;
                Chalk::Target::LLVM::Builder::out('a list assignment to an array or hash')
                    if @agg && $a->record;
                Chalk::Target::LLVM::Builder::out('a list assignment into scalars from an array or hash kept in memory')
                    if ( grep { blessed($_) && $_->operation eq 'LexicalAccess' && ( $_->sigil // '' ) eq '$' } @t )
                    && grep { blessed($_) && ( $_->is_my_array || $_->is_my_hash ) && !$_->stamp_is(qw(Array Hash)) } @in;
            }
        }
        # A SCALAR DEREF A REFERENCE T2 DOES NOT MAKE MAY REACH (a glob's, a
        # field's): refused, not read wrong at run time. T2 makes one to a `my`
        # scalar kept in memory, a literal (read-only), a choice of such, an
        # array or a hash (`\(@a)` and `\$_[0]` among them), an array's or a
        # hash's element, a named sub (\&name: a code value, tag 8 -- a scalar
        # deref of it dies as perl's). Whether one's value MAY REACH the
        # deref is T1's question (Chalk::IR::ReferenceFlow): through stores,
        # calls and returns, conservatively -- not merely that both are in the
        # program (Symbol::gensym's `\*{...}`, loaded by File::Temp, refused
        # every program that loaded it).
        {
            my @all = Chalk::Target::LLVM::Builder::_all_nodes($opt{mop}, $ret);
            my @unmade = grep { $_->operation eq 'Ref' && !( $_->stamp_is(qw(ArrayRef HashRef))
                          || defined $_->lvalue || $_->is_alias_ref || $_->is_element_ref || $_->is_hash_element_ref || $_->anon
                          || blessed( $_->inputs->[0] ) && $_->inputs->[0]->operation eq 'Constant' && ( $_->inputs->[0]->const_type // '' ) eq 'code'
                          # (one a name is only bound by, `local`'s restore: never a value)
                          || !grep( { blessed($_) && !( $_->operation eq 'EntryWrite' && $_->binds ) } $_->consumers->@* )
                          || Chalk::Target::LLVM::Builder::_scalar_ref_of( $_->inputs->[0] ) ) } @all;
            # (the walk is asked only where both are there)
            Chalk::Target::LLVM::Builder::out('a scalar deref where a reference T2 does not make may reach it')
                if @unmade && ( grep { $_->operation eq 'PostfixDeref' && ( $_->sigil // '' ) eq '$' && !$_->alias_element } @all )
                && defined Chalk::IR::ReferenceFlow->new( nodes => \@all, mop => $opt{mop} )->scalar_deref_reached(@unmade);
        }
        $b->build($ret); 1 };
    unless ($ok) { $PATH = { path => 'refused', why => ( $@ =~ s/\n.*//sr ) }; return undef }
    # A PRINTING FAILURE (a conversion T2 lacks) is a refusal too, by its reason:
    # it once escaped as a bare death (pvm 140).
    my $ir = eval { _own($b); Chalk::Target::LLVM::Printer::print_module($b) };
    $PATH = defined $ir ? { path => 't2' } : { path => 'refused', why => 'T2 printing: ' . ( $@ =~ s/\n.*//sr ) };
    return $ir;
}

# lower_library(mop => $mop, class => $name) -> the functions of one class's
# subs (its constructor too), with no program: chalk's runtime part for a
# container's metaclass (Chalk::Impl::*), compiled once when chalk is built.
# Undef when T2 refuses it ($PATH says why).
sub lower_library ($class, %opt) {
    my $b = bless { fn => { blocks => [], memo => {} }, strs => {}, mop => $opt{mop}, library => $opt{class} }, 'Chalk::Target::LLVM::Builder';
    # (ANY PROGRAM MAY CALL IT, one with an eval among them: a die in it unwinds)
    $b->{has_eval} = 1;

    local $Chalk::Target::LLVM::Builder::FRAMES = 0;
    my @fns;
    my $ok = eval {
        Chalk::Target::LLVM::Builder::out('an unsealed MOP') if $opt{mop} && !$opt{mop}->is_sealed;
        $b->_branch_choices(undef);
        my $cls = $opt{mop} && $opt{mop}->for_class( $opt{class} )
            or Chalk::Target::LLVM::Builder::out("a library of $opt{class}, a class the MOP does not hold");
        my %sub = map { ( $_->name => $_ ) } grep { $_->graph } ( $cls->subs, $cls->methods );
        # ITS ROOTS (roots => [names]: what the runtime calls) and the subs of
        # the class those call by name; every sub where none are given.
        my %want = map { ( $_ => 1 ) } $opt{roots} ? $opt{roots}->@* : ( keys %sub, 'new' );
        my @work = grep { $sub{$_} } keys %want;
        while ( defined( my $n = shift @work ) ) {
            for my $c ( grep { $_->operation eq 'Call' && defined $_->name } $sub{$n}->graph->component ) {
                next if $want{ $c->name }++ || !$sub{ $c->name };
                push @work, $c->name;
            }
        }
        push @fns, [ $_, $b->func( $sub{$_}, $cls->name . '::' . $_ )->{name} ] for grep { $sub{$_} } sort keys %want;
        if ( $want{new} && $cls->constructor ) {
            my $fn = $b->func( $cls->constructor, $cls->name . '::new' );
            # (a program calls it as new_by_wire does: @_ as one list)
            Chalk::Target::LLVM::Builder::out('a constructor not taking @_ as a list') unless $fn->{list};
            push @fns, [ 'new', $fn->{name} ];
        }
        1 };
    unless ($ok) { $PATH = { path => 'refused', why => ( $@ =~ s/\n.*//sr ) }; return undef }
    my $ir = eval { _own($b); Chalk::Target::LLVM::Printer::print_library($b) };
    # (functions: [sub name, function] for each sub the runtime registers)
    $PATH = defined $ir ? { path => 't2', functions => \@fns } : { path => 'refused', why => 'T2 printing: ' . ( $@ =~ s/\n.*//sr ) };
    return $ir;
}

1;
