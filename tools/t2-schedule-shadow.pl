#!/usr/bin/perl
# ABOUTME: T2's schedule beside T2: every floating node of each graph with no legal place to stand, and every read T2
# ABOUTME: itself makes where its memory version is no longer the current one. Changes nothing T2 writes.
#
#   perl -Ilib -It/lib tools/t2-schedule-shadow.pl WIRE [SUB ...]     (the arguments of tools/t2-refusals.pl)
#
# Prints, tab separated: `no place`, why, op, sub; `T2 late`, the op of what T2
# had passed since the read's version, the read's op, the op that makes what
# is read (a PostfixDeref or a Subscript: another name may store it), sub; and
# tools/t2-refusals.pl's own lines after `refused`. Then the counts.
use v5.42.0;
use Chalk::Target::LLVM::Lower;
use Chalk::Target::LLVM::Schedule;

my ( %n, %seen, @in );
my $note = sub (@c) { $n{ join "\t", $c[0] eq 'T2 late' ? @c[ 0, 3 ] : @c[ 0 .. 1 ] }++; say join "\t", @c };

no strict 'refs';
no warnings 'redefine';
my $B = 'Chalk::Target::LLVM::Builder';
my ( $func, $value ) = map { \&{"${B}::$_"} } qw(func value);

*{"${B}::func"} = sub ( $b, $sub, $name, @o ) {
    unless ( $seen{ refaddr($sub) }++ ) {
        my @nodes = $sub->graph->component;
        my $s = Chalk::Target::LLVM::Schedule->new( nodes => \@nodes );
        $n{graphs}++;
        $n{'floating reads'} += grep { $_->memory_operand } $s->floating;
        $note->( 'no place', $_->[1], $_->[0]->operation, $name ) for $s->problems;
    }
    push @in, $name;
    my @r = eval { scalar $func->( $b, $sub, $name, @o ) };
    my $err = $@;
    pop @in;
    die $err unless @r;
    return $r[0];
};

# _changes($version) -> the version $version is of what is stored: past the
# reads placed as versions, and the merges and loops of one version, which
# store nothing. (Binding $_ to an item stores only $_: told to a read of it.)
sub _changes ( $v, $read ) {
    my $still = $read->operation eq 'EntryDef' ? qr/\A(?:Subscript|Exists|PostfixDeref)\z/ : qr/\A(?:Subscript|Exists|PostfixDeref|LocalAlias)\z/;
    my ( %seen, %from );
    my @up = $v;
    while ( defined( my $m = shift @up ) ) {
        next if !blessed($m) || $seen{ refaddr($m) }++;
        if    ( $m->operation =~ $still && $m->is_pinned ) { push @up, $m->mem_in }
        elsif ( $m->operation eq 'Phi' ) { push @up, $m->inputs->@* }
        else                             { $from{ refaddr($m) } = $m }
    }
    return keys %from == 1 ? ( values %from )[0] : $v;    # (else a merge of several)
}

*{"${B}::value"} = sub ( $b, $v ) {
    if ( @in && blessed($v) && !$v->is_pinned && $v->memory_operand && !$b->{fn}{memo}{ refaddr($v) } ) {
        $n{'reads T2 made'}++;
        my ($now) = grep { blessed($_) && $_->is_memory_version } reverse( ( $b->{fn}{passed} // [] )->@* );
        my ( $has, $wants ) = map { _changes( $_, $v ) } $now, $v->memory_operand;
        $note->( 'T2 late', $has->operation, $v->operation, ( map { blessed($_) ? $_->operation : '-' } $v->inputs->[0] ), $in[-1] )
            if blessed($has) && refaddr($has) != refaddr($wants) && !( $has->operation eq 'MemStart' && $wants->operation eq 'MemStart' );
    }
    return $value->( $b, $v );
};

END { say "$n{$_}\t$_" for sort { $n{$b} <=> $n{$a} || $a cmp $b } keys %n }
do './tools/t2-refusals.pl';
print STDERR $@ if $@ && $@ ne "surveyed\n";
