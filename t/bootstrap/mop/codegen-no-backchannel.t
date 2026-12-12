# ABOUTME: Tests that Target::Perl has no methods taking ($sa, $ctx) args.
# ABOUTME: Per Phase 4, the SA/Context backchannel is removed from the public codegen API.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::Bootstrap::Perl::Target::Perl;

# After Phase 4, the legacy public entry point generate_with_cfg(\$ir,
# \$sa, \$ctx) on Target::Perl must be removed. The public surface is generate(\$mop).
# Renamed internals with a leading underscore are fine.
ok(!Chalk::Bootstrap::Perl::Target::Perl->can('generate_with_cfg'),
    'Target::Perl::generate_with_cfg (public name) removed');

done_testing();
