# ABOUTME: A ScopeDrop (B::SoN: a scope, or a statement, gives up its hold on a value here) loads from the wire:
# ABOUTME: its operand, its place on both chains and handed_on are kept, and no two of them are one node.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::IR::Loader;

my $int = Chalk::MOP::Type->named('Int');
my $none = Chalk::MOP::Type->named('Unknown');
my $wire = { version => 2, writer => 'chalk', methods => { 'main::__PROGRAM__' => { start => 0, returns => [6], nodes => [
    { id => 0, op => 'Start',    inputs => [] },
    { id => 1, op => 'MemStart', inputs => [] },
    { id => 2, op => 'Constant', inputs => [], stamp => $int, fields => { const_type => 'integer', value => '5' } },
    { id => 3, op => 'ScopeDrop', stamp => $none, inputs => [2], control_in => 0, mem_in => 1, mem_out => true },
    { id => 4, op => 'ScopeDrop', stamp => $none, inputs => [2], control_in => 3, mem_in => 3, mem_out => true, fields => { handed_on => 1 } },
    { id => 5, op => 'ScopeDrop', stamp => $none, inputs => [],  control_in => 4, mem_in => 4, mem_out => true },
    { id => 6, op => 'Return',    inputs => [2], control_in => 5, mem_in => 5 },
] } } };

my $graphs = eval { Chalk::IR::Loader->load($wire) };
ok( $graphs, 'it loads' ) or diag $@;
if ($graphs) {
    my @drops;
    for ( my $c = $graphs->{'main::__PROGRAM__'}->returns->[0]->control_in; $c && $c->operation ne 'Start'; $c = $c->control_in ) { unshift @drops, $c }
    is( join( ' ', map { $_->operation } @drops ), 'ScopeDrop ScopeDrop ScopeDrop', 'three of them, in their places' );
    is( join( ' ', map { scalar $_->inputs->@* } @drops ), '1 1 0', 'what each gives up' );
    is( join( ' ', map { $_->handed_on ? 1 : 0 } @drops ), '0 1 0', 'which one hands it on to its caller' );
    is( $drops[0]->inputs->[0]->value, 5, 'the value itself' );
    is( join( ' ', map { $_->mem_in == ( $_->control_in->operation eq 'Start' ? $_->mem_in : $_->control_in ) ? 1 : 0 } @drops ), '1 1 1', 'each a version of memory the next reads at' );
}
done_testing;
