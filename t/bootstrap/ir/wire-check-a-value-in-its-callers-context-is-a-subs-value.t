# ABOUTME: the loader's wire check refuses a value marked as made in its caller's context
# ABOUTME: (`want: caller`) in the program, or read by other than its sub's value.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::Serialize::WireCheck;

# producer docs/research/2026-12-05-list-assign-targets-and-the-caller-s-context.md,
# part 2 (its V15): a node of `want: caller` is a sub's value, reaching its
# Return only through merges (value Phis) and choices. Chalk makes it by the
# context its caller set; read by anything else it would be made in no context.
sub check (%methods) {
    my $ok = eval { Chalk::IR::Serialize::WireCheck->new( methods => \%methods )->check; 1 };
    return $ok ? 'ok' : $@;
}
my $call = { id => 2, op => 'Call', inputs => [], fields => { dispatch_kind => 'builtin', name => 'keys', want => 'caller' } };
my @tail = ( { id => 0, op => 'Start', inputs => [] }, { id => 1, op => 'Constant', inputs => [] }, $call );

is( check( 'main::w' => { nodes => [ @tail, { id => 3, op => 'Phi', inputs => [ 1, 2 ], fields => { region => 9 } },
                                     { id => 4, op => 'Return', inputs => [3] } ] } ),
    'ok', 'a way of the merge the sub returns' );
is( check( 'main::w' => { nodes => [ @tail, { id => 3, op => 'TernaryExpr', inputs => [ 1, 2, 1 ] }, { id => 4, op => 'Return', inputs => [3] } ] } ),
    'ok', 'an arm of the choice the sub returns' );
like( check( 'main::__PROGRAM__' => { nodes => [ @tail, { id => 4, op => 'Return', inputs => [2] } ] } ),
    qr/\AGAP: a value made in its caller's context in the program, which has no caller \(Call#2 in main::__PROGRAM__\)/,
    'refused in the program' );
like( check( 'main::w' => { nodes => [ @tail, { id => 3, op => 'Print', inputs => [2] }, { id => 4, op => 'Return', inputs => [2] } ] } ),
    qr/\AGAP: a value made in its caller's context read by other than the sub's value \(Call#2 in main::w: Print#3\)/,
    'refused where something else reads it' );

done_testing;
