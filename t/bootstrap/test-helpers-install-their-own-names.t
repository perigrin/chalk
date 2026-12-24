# ABOUTME: Chalk's test helpers each have their own import, lexical and without Exporter: it installs
# ABOUTME: the names asked for, refuses one it does not have, and Test::Chalk loads no Exporter at all.
use 5.42.0;
use lib 'lib', 't/lib', 't/bootstrap/lib';
use Test::Chalk;

# run($code) -> what a program of $code prints, STDERR too
sub run ($code) {
    open my $h, '-|', $^X, '-Ilib', '-It/lib', '-It/bootstrap/lib', '-e', "use 5.42.0; BEGIN { open STDERR, '>&', \\*STDOUT } $code" or die $!;
    return join '', <$h>;
}

is( run(q{use Test::Chalk; print $INC{'Exporter.pm'} ? 'loaded' : 'not loaded', "\n"; ok(1, 'a')}), "not loaded\nok 1 - a\n",
    'Test::Chalk gives its names without Exporter' );
is( run(q{use Test::Chalk; package Other; ok(1, 'a')}), "ok 1 - a\n", 'to the rest of the file, whatever the package' );

my %one = (
    'Chalk::CodeGen::Harness::AuditProbe' => [ 'run_probe', '$DIR' ],
    'Chalk::CodeGen::Harness::Rooted'     => [ 'rooted' ],
    'Chalk::CodeGen::Harness::SelfHost'   => [ 'run_one', '$BASELINE' ],
    'Chalk::CodeGen::Harness::Deviation'  => [ 'judge' ],
    'Chalk::CodeGen::Harness::T2Case'     => [ 'run_case' ],
    'Chalk::Test::ConformanceParts'       => [ 'part_files' ],
    'TestXSHelpers'                       => [ 'fork_test' ],
    'OracleCache'                         => [ 'cache_dir' ],
    'PrecedenceSpecHelpers'               => [ 'shape_of' ],
    'TestPipeline'                        => [ 'parse_ir' ],
);
for my $m ( sort keys %one ) {
    my $refs = join ', ', map { /\A\$/ ? "\\$_" : "\\&$_" } $one{$m}->@*;
    my $own  = join ', ', map { /\A\$(.*)/ ? "\\\$${m}::$1" : "\\&${m}::$_" } $one{$m}->@*;
    is( run("use $m qw($one{$m}->@*); print join( ',', $refs ) eq join( ',', $own ) ? 'its own' : 'other'"),
        'its own', "$m gives the names asked for" );
    like( run("use $m qw(no_such);"), qr/no_such is not exported by \Q$m\E/, "$m refuses a name it does not have" );
}
done_testing;
