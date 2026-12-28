# ABOUTME: Chalk::Target::LLVM::Ownership: where a built function gives up each string it owns -- after its last
# ABOUTME: use, on every way out -- and where a string takes a count. It adds Dup and Drop nodes, nothing else.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::Target::LLVM::Node ();

# THE CONVENTION: an operand is borrowed for the op it is given to; a result is
# its taker's to give up. Which ops keep to it is said here, op by op: they are
# facts of T2's runtime (Runtime.pm), read there. AN OP NOT NAMED HERE KEEPS
# WHAT IT IS GIVEN, and its result is never given up: a leak, never a free too
# many. So far a string alone has a count (t2_dup: another value is let be).
class Chalk::Target::LLVM::Ownership {
    field $blocks :param;    # a function's: { label, nodes, term }, the first its entry
    field %unknown;          # op -> how many times one not named here was given an owned string

    # A NEW STRING, or a value holding one.
    my %MAKES = map { ( $_ => 1 ) } qw(
        Concat ConcatS Join JoinS SlotUstr Stringify SlotKey StrCase QuoteMeta Substr SubstrRep Chr ConstUtf8
        PackC PackQ PackDouble StrRev Repeat Fmt FormField ChopChar UnpackHex Qx LocalTime FhReadline
        BitOp BitOpMade SlotNeg SlotStep DieMsg KindOfRef ReferentType OvBinop
        Call CallCode MCall
    );
    # ONE OF ITS OPERANDS, or a piece of one: it takes a count as it is made.
    my %ALIASES = map { ( $_ => 1 ) } qw(Select RTrim Chomp);
    # THESE ONLY READ their operands (HSet its key: _takes).
    my %READS = map { ( $_ => 1 ) } qw(
        Convert Concat ConcatS StrCmp StrCmpS SlotUstr Stringify SlotKey StrCase QuoteMeta IsAscii StrLen SlotLength
        Join JoinS Substr SubstrRep Index PackC PackQ Chr Ord StrRev Repeat Fmt FormField RTrim Chomp ChompN ChopChar
        UnpackFloat UnpackInt UnpackHex UnpackC SlotNumCmp SlotArith SlotStep SlotMod SlotDiv Numify IntOf Rand AbsOf Pow
        BitOp BitNumeric BitSigned BitNumified BitOpMade Shift SlotNeg SlotNegInteger SlotIV Defined Truth HexOct Select
        DieMsg OvBinop ClassOf IsaOp RefType KindOfRef ReferentType ReferentAddress HGet HExists HDelete HSet
        Print FhPrint PrintSel StopUnless ArgsArity FtDir FtFile FtExec FtIs FtSize Call
    );
    # THESE KEEP a value they are given, in a variable or a container.
    my %KEEPS = map { ( $_ => 1 ) } qw(Convert HSet Store GStore APush AUnshift ASet MopStore SStore AliasStore Fresh);

    method unknown () { return \%unknown }

    # _counted($node) -> true where its value may hold a string.
    sub _counted ($n) { return $n->type eq '%Slot' || $n->type eq '%Str' }

    # _makes($node) -> true where its value is its taker's to give up.
    sub _makes ($n) {
        return 0 unless _counted($n);
        # (a number, a truth but a string's: perl's false is one, "")
        return $n->type eq '%Str' || $n->attr->{from} eq '%Str' || $n->attr->{from} eq 'i1' if $n->op eq 'Convert';
        return $n->attr->{ll} eq 'i8*' if $n->op eq 'NativeCall';
        return $MAKES{ $n->op } || $ALIASES{ $n->op } || 0;
    }

    # _takes($node, $i) -> true where $node keeps its operand $i.
    method _takes ( $n, $i ) {
        my $op = $n->op;
        return $n->type eq '%Slot' if $op eq 'Convert';    # (%Str>%Slot: the box is the bytes' owner)
        return $i == 2             if $op eq 'HSet';
        return $n->attr->{args}[$i] eq '%Slot' if $op eq 'NativeCall';
        return 0 if $READS{$op};
        $unknown{$op}++ unless $KEEPS{$op};
        return 1;
    }

    # _next($blk) -> the blocks its end may go to.
    sub _next ($blk) {
        my $t = $blk->{term} // return ();
        return $t->[0] eq 'br' ? ( $t->[1] ) : $t->[0] ne 'condbr' ? () : $t->[2] == $t->[3] ? ( $t->[2] ) : ( $t->[2], $t->[3] );
    }

    sub _count ( $op, $n ) { return Chalk::Target::LLVM::Node::_n( op => $op, type => 'void', inputs => [$n] ) }

    # place() -> the blocks changed in place.
    method place () {
        # THE BLOCKS THE ENTRY REACHES, and the ways into each. (One it does not
        # is never run: left as it is.)
        my %in;    # refaddr of a block -> the blocks that go to it
        my %seen = ( refaddr( $blocks->[0] ) => 1 );
        my @reached = ( $blocks->[0] );
        for ( my $i = 0; $i < @reached; $i++ ) {
            for my $to ( _next( $reached[$i] ) ) {
                push $in{ refaddr($to) }->@*, $reached[$i];
                push @reached, $to unless $seen{ refaddr($to) }++;
            }
        }

        # WHAT IS OWNED: what is made, and a merge any way into which is.
        my %at;       # refaddr of a node -> the block it is made in
        my %owned;    # refaddr of a node -> its number (from 1, as found: the order counts are put in)
        my @phis;
        for my $blk (@reached) {
            for my $n ( $blk->{nodes}->@* ) {
                $at{ refaddr($n) } = $blk;
                $owned{ refaddr($n) } = 1 + %owned if _makes($n);
                push @phis, $n if $n->op eq 'Phi' && _counted($n);
            }
        }
        for ( my $more = 1; $more; ) {
            $more = 0;
            for my $p ( grep { !$owned{ refaddr($_) } } @phis ) {
                next unless grep { $owned{ refaddr($_) } } $p->inputs->@*;
                $owned{ refaddr($p) } = 1 + %owned;
                $more = 1;
            }
        }

        # WHERE EACH IS LIVE as a block begins: up from each use to where it is made.
        my %live;    # refaddr of a block -> { refaddr of a node => node }
        my $live_from = sub ( $n, $blk ) {
            my @up = ($blk);
            while ( my $b = shift @up ) {
                next if refaddr($b) == refaddr( $at{ refaddr($n) } ) || $live{ refaddr($b) }{ refaddr($n) };
                $live{ refaddr($b) }{ refaddr($n) } = $n;
                push @up, +( $in{ refaddr($b) } // [] )->@*;
            }
        };
        my %merged;    # refaddr of a block -> refaddr of one it goes to -> [ what that one's merges take from it ]
        for my $blk (@reached) {
            for my $n ( $blk->{nodes}->@* ) {
                if ( $n->op eq 'Phi' ) {
                    next unless $owned{ refaddr($n) };
                    for my $i ( 0 .. $n->inputs->$#* ) {
                        my ( $v, $from ) = ( $n->inputs->[$i], $n->attr->{from}[$i] );
                        next unless $seen{ refaddr($from) };
                        push $merged{ refaddr($from) }{ refaddr($blk) }->@*, $v;
                        $live_from->( $v, $from ) if $owned{ refaddr($v) };
                    }
                    next;
                }
                $live_from->( $_, $blk ) for grep { $owned{ refaddr($_) } } $n->inputs->@*;
            }
            my $t = $blk->{term} // [];
            $live_from->( $t->[1], $blk ) if ( $t->[0] // '' ) eq 'retval' && $owned{ refaddr( $t->[1] ) };
        }

        $self->_in_block( $_, \%owned, \%live, \%merged ) for @reached;
        $self->_on_ways( $_, \%live, \%merged, \%in, \%owned ) for @reached;
        return;
    }

    # _leaves($blk, $live, $merged) -> { refaddr => 1 } of what is still wanted
    # as $blk ends: by a block after it, or by a merge there.
    sub _leaves ( $blk, $live, $merged ) {
        my %out;
        for my $to ( _next($blk) ) {
            $out{$_} = 1 for keys +( $live->{ refaddr($to) } // {} )->%*;
            $out{ refaddr($_) } = 1 for +( $merged->{ refaddr($blk) }{ refaddr($to) } // [] )->@*;
        }
        return \%out;
    }

    # _in_block: a count for each value kept, unless it is the last use of one
    # owned: that hands over its own. One read last is given up after.
    method _in_block ( $blk, $owned, $live, $merged ) {
        my $out   = _leaves( $blk, $live, $merged );
        my @nodes = $blk->{nodes}->@*;
        my $ret   = ( $blk->{term} // [''] )->[0] eq 'retval' ? $blk->{term}[1] : undef;
        my %last;    # refaddr of a value -> the index of the last node that uses it here
        for my $i ( 0 .. $#nodes ) {
            next if $nodes[$i]->op eq 'Phi';
            $last{ refaddr($_) } = $i for $nodes[$i]->inputs->@*;
        }
        my ( @made, @unused );
        for my $i ( 0 .. $#nodes ) {
            my $n = $nodes[$i];
            if ( $n->op eq 'Phi' ) {
                push @made, $n;
                push @unused, $n if $owned->{ refaddr($n) } && !defined $last{ refaddr($n) } && !$out->{ refaddr($n) } && !( $ret && $ret == $n );
                next;
            }
            push @made, map { _count( 'Drop', $_ ) } splice @unused;    # (after the merges, which come first)
            my ( %used, %kept, @use );
            for my $j ( 0 .. $n->inputs->$#* ) {
                my $v = $n->inputs->[$j];
                next unless _counted($v);
                push @use, $v unless $used{ refaddr($v) }++;
                $kept{ refaddr($v) }++ if $self->_wanted( $n, $j, $owned );
            }
            my @drop;
            for my $v (@use) {
                my $k    = refaddr($v);
                my $keep = $kept{$k} // 0;
                my $ends = $owned->{$k} && $last{$k} == $i && !$out->{$k} && !( $ret && $ret == $v );
                # (one both read and kept here is given up after: its count is kept)
                my $hand = $ends && $keep && $keep == $used{$k};
                push @made, map { _count( 'Dup', $v ) } 1 .. $keep - ( $hand ? 1 : 0 );
                push @drop, _count( 'Drop', $v ) if $ends && !$hand;
            }
            push @made, $n;
            push @made, _count( 'Dup', $n ) if $ALIASES{ $n->op } && _counted($n);
            push @made, @drop;
            push @made, _count( 'Drop', $n )
                if $owned->{ refaddr($n) } && !defined $last{ refaddr($n) } && !$out->{ refaddr($n) } && !( $ret && $ret == $n );
        }
        push @made, map { _count( 'Drop', $_ ) } @unused;
        # (a sub's value is its caller's to give up)
        push @made, _count( 'Dup', $ret ) if $ret && !$owned->{ refaddr($ret) };
        $blk->{nodes}->@* = @made;
        return;
    }

    # _wanted($n, $j, $owned) -> true where $n keeps its operand $j; asked only
    # of a value that may have a count (a constant's never changes).
    method _wanted ( $n, $j, $owned ) {
        my $v = $n->inputs->[$j];
        return 0 if $v->op =~ /\A(?:Const|ConstStr|ConstBox|ConstUV|Undef)\z/;
        return 0 if $v->op eq 'Convert' && !$owned->{ refaddr($v) };    # (a number)
        return $self->_takes( $n, $j );
    }

    # _on_ways: what a merge takes on each way out of $blk, and what is wanted on
    # another way only, given up on this one. At $blk's end where it has one way
    # out, at the next one's start where that has one way in, else in a block between.
    method _on_ways ( $blk, $live, $merged, $in, $owned ) {
        my @to = _next($blk);
        return unless @to;
        my %out;    # what leaves $blk owned
        my @leaves;
        for my $to (@to) {
            my $l = $live->{ refaddr($to) } // {};
            for my $v ( ( map { $l->{$_} } sort { $owned->{$a} <=> $owned->{$b} } keys %$l ), +( $merged->{ refaddr($blk) }{ refaddr($to) } // [] )->@* ) {
                push @leaves, $v if $owned->{ refaddr($v) } && !$out{ refaddr($v) }++;
            }
        }
        for my $to (@to) {
            my $l = $live->{ refaddr($to) } // {};
            my ( %want, @want );
            for my $v ( +( $merged->{ refaddr($blk) }{ refaddr($to) } // [] )->@* ) { push @want, $v unless $want{ refaddr($v) }++ }
            my @do;
            for my $v (@want) {
                next if $v->op =~ /\A(?:Const|ConstStr|ConstBox|ConstUV|Undef)\z/;
                my $k = refaddr($v);
                push @do, map { _count( 'Dup', $v ) } 1 .. $want{$k} - ( $owned->{$k} && !$l->{$k} ? 1 : 0 );
            }
            push @do, map { _count( 'Drop', $_ ) } grep { !$l->{ refaddr($_) } && !$want{ refaddr($_) } } @leaves;
            next unless @do;
            if ( @to == 1 ) { push $blk->{nodes}->@*, @do; next }
            if ( $in->{ refaddr($to) }->@* == 1 ) {
                my $k = 0;
                $k++ while $k < $to->{nodes}->@* && $to->{nodes}[$k]->op eq 'Phi';
                splice $to->{nodes}->@*, $k, 0, @do;
                next;
            }
            my $between = { label => 'way' . scalar(@$blocks), nodes => \@do, term => [ 'br', $to ] };
            push @$blocks, $between;
            $blk->{term}[$_] = $between for grep { refaddr( $blk->{term}[$_] ) == refaddr($to) } 2, 3;
            for my $p ( grep { $_->op eq 'Phi' } $to->{nodes}->@* ) {
                my $from = $p->attr->{from};
                $from->[$_] = $between for grep { refaddr( $from->[$_] ) == refaddr($blk) } 0 .. $#$from;
            }
        }
        return;
    }
}

1;
