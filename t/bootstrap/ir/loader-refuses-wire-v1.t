# ABOUTME: The loader refuses by name a wire that is not v2: one that says v1, and one that says
# ABOUTME: no version, neither upgraded nor mis-read.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::Loader;

# WHY (docs/plans/2026-11-20-wire-v2.md, stage 6; review focus 5). B::SoN
# writes wire v2 only. A v1 wire handed to this loader cannot be read as v2
# (its memory is a positional input, its Phis unflagged): it is refused by
# name, never upgraded or mis-read.
my $v1 = { version => 1, source => undef, methods => { 'main::__PROGRAM__' => { start => 0, returns => [2], nodes => [
    { id => 0, op => 'Start',    inputs => [] },
    { id => 1, op => 'Constant', inputs => [], fields => { const_type => 'integer', value => '1' }, stamp => Chalk::MOP::Type->named('Int') },
    { id => 2, op => 'Return',   inputs => [1], control_in => 0 },
] } } };
sub refused ($json) { return eval { Chalk::IR::Loader->load($json); 1 } ? '' : $@ }

like( refused($v1), qr/\AGAP: wire version 1\b/, 'a v1 wire: GAP: wire version 1' );
my $none = { $v1->%* };
delete $none->{version};
like( refused($none), qr/\AGAP: wire version none\b/, 'a wire with no version is not taken for v1' );

done_testing;
