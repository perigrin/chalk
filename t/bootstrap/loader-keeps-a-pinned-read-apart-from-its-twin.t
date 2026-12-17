# ABOUTME: The loader keeps a read pinned on the chain as a memory version apart
# ABOUTME: from a plain read of the same content: interned, its version was lost.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;

use Scalar::Util qw(refaddr);
use Chalk::IR::Serialize::JSON;

# B::SoN reads `$n->{inputs}` three times at one memory version in WireInvariant's
# check: twice as plain reads, once pinned on the chain as a version of its own
# (mem_out). Interned by content, the pinned one became the plain one -- no
# version -- and T2 refused the read that took it as its memory.
sub wire (@order) {
    my %read = (
        plain  => { op => 'Subscript', inputs => [ 2, 3 ], mem_in => 1, fields => { kind => 'hash' } },
        pinned => { op => 'Subscript', inputs => [ 2, 3 ], mem_in => 1, control_in => 0, mem_out => 1, fields => { kind => 'hash' } },
    );
    my @nodes = (
        { id => 0, op => 'Start' },
        { id => 1, op => 'MemStart' },
        { id => 2, op => 'LexicalAccess', fields => { sigil => '%', symbol => 'h', targ => 1 } },
        { id => 3, op => 'Constant', fields => { const_type => 'string', value => 'k' } },
        map( { +{ $read{ $order[$_] }->%*, id => 4 + $_ } } 0, 1 ),
    );
    my $pin = 4 + ( $order[0] eq 'pinned' ? 0 : 1 );
    push @nodes, { id => 6, op => 'Concat', inputs => [ 4, 5 ] },
                 { id => 7, op => 'Return', inputs => [ $pin, 6 ], control_in => $pin, mem_in => $pin };
    return { nodes => \@nodes, start => 0, returns => [7] };
}

for my $order ( [qw(plain pinned)], [qw(pinned plain)] ) {
    my $g = Chalk::IR::Serialize::JSON::_deserialize_graph( wire(@$order) );
    my ($ret) = $g->returns->@*;
    my ( $a, $b ) = $ret->inputs->[1]->inputs->@*;
    my ($pinned) = grep { $_->is_pinned } $a, $b;
    my ($plain)  = grep { !$_->is_pinned } $a, $b;
    ok( $pinned && $plain && refaddr($pinned) != refaddr($plain), "@$order: two reads, one pinned" );
    ok( $pinned && $pinned->is_memory_version, "@$order: the pinned read is a memory version" );
    ok( $plain && !$plain->is_memory_version, "@$order: the plain read is none" );
}

done_testing;
