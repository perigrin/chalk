# ABOUTME: The self-host ratchet's parts: how many modules a t/ file loads, the baseline's
# ABOUTME: round trip, the gain and the loss against it, and one tiny test file judged end to end.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::SelfHost qw(modules_loaded compare read_baseline write_baseline run_one test_files ratchet_files work_list run_order);

my @ir = ratchet_files();
ok( @ir && !grep( { !m{^t/bootstrap/ir/} } @ir ), 'the ratchet covers t/bootstrap/ir only (for now; all of t/ later)' );
cmp_ok( scalar( my @all = test_files() ), '>', scalar @ir, '...while test_files is still every t/ file' );

my $dir = Chalk::Test::Temp->dir;
sub write_file ( $name, $src ) { open my $o, '>', "$dir/$name" or die $!; print $o $src; close $o; "$dir/$name" }

my $bare = write_file( 'bare.t',  qq{print "1..1\\nok 1\\n";\n} );
my $more = write_file( 'more.t',  qq{use List::Util qw(sum); use Data::Dumper; print "1..1\\nok 1\\n";\n} );
cmp_ok( modules_loaded($more), '>', modules_loaded($bare), 'a file that uses modules loads more of them' );
cmp_ok( modules_loaded($more), '>=', 2, '...counting every module, not only chalk\'s' );
my $late = write_file( 'late.t', qq{require List::Util; require Data::Dumper; print "1..1\\nok 1\\n";\n} );
cmp_ok( modules_loaded($late), '>', modules_loaded($bare), '...and those it loads at run time' );

my $f = "$dir/baseline.tsv";
write_baseline( { 't/a.t' => [ 'TAP_SAME', '', 3, 4.5 ], 't/b.t' => [ 'LOAD', 'GAP: x', 7, 80 ] }, $f );
is_deeply( read_baseline($f), { 't/a.t' => [ 'TAP_SAME', '', 3, 4.5 ], 't/b.t' => [ 'LOAD', 'GAP: x', 7, 80 ] }, 'the baseline round-trips, seconds too' );

my $wl = { map { ( "t/$_->[0].t" => [ $_->[1], $_->[2], 1, $_->[3] ] ) }
        [ 'one', 'T2', 'rare', 3 ], [ 'big-slow', 'LOAD', 'common', 90 ], [ 'big-fast', 'LOAD', 'common', 20 ],
        [ 'big-mid', 'LOAD', 'common', 50 ], [ 'two-a', 'SON', 'twice', 9 ], [ 'two-b', 'SON', 'twice', 8 ],
        [ 'pass', 'TAP_SAME', '', 1 ], [ 'skip', 'SKIP', 'string eval', 0 ] };
is_deeply( [ work_list($wl) ], [ 't/big-fast.t', 't/big-mid.t', 't/big-slow.t', 't/two-b.t', 't/two-a.t', 't/one.t' ],
    'the work list is the failing files, the blocker most of them share first, each blocker\'s fastest file first' );

my $prev = { 't/a.t' => [ 'LOAD', '', 1, 5 ], 't/b.t' => [ 'LOAD', '', 1, 120 ], 't/c.t' => [ 'TAP_SAME', '', 1, 30 ] };
is_deeply( [ run_order( [ 't/a.t', 't/b.t', 't/c.t', 't/new.t' ], $prev ) ], [ 't/new.t', 't/b.t', 't/c.t', 't/a.t' ],
    'a run starts the files the last baseline took longest on (a file it never timed first)' );

my $c = compare( read_baseline($f), { 't/a.t' => ['LOAD'], 't/b.t' => ['TAP_SAME'] } );
is_deeply( $c->{lost},   ['t/a.t'], 'a file that passed and no longer does is lost' );
is_deeply( $c->{gained}, ['t/b.t'], 'a file that newly passes is gained' );
is( $c->{passes}, 1, 'passes counts the files passing now, the baseline\'s where not run again' );
is( compare( read_baseline($f), {} )->{passes}, 1, '...so a run of no files keeps the baseline\'s count' );

SKIP: {
    skip 'no B::SoN (PERL5_SON_LIB)', 7 unless $ENV{PERL5_SON_LIB} && -d $ENV{PERL5_SON_LIB};
    local $ENV{CHALK_SELFHOST_CACHE} = "$dir/cache";
    my $r = run_one( $bare, $dir );
    is( $r->[0], 'TAP_SAME', 'a test file chalk compiles prints perl\'s TAP' );
    is( $r->[2], modules_loaded($bare), '...and run_one counts the modules from the same perl run' );
    cmp_ok( $r->[3], '>', 0, '...and how many seconds the file took' );

    # The wire is cached by the producer and what the file loads: spoil the
    # cached wire, and a second run must read the spoiled one.
    my $mod = write_file( 'SHMod.pm', "package SHMod; sub v { 1 } 1;\n" );
    my $uses = write_file( 'uses.t', qq{use lib '$dir'; use SHMod; print "1..1\\nok 1\\n";\n} );
    is( run_one( $uses, $dir )->[0], 'TAP_SAME', 'a file that loads a module of its own passes' );
    my @wires = glob "$dir/cache/*/*.json";
    ok( @wires >= 2, 'each run left its wire in the cache' );
    for (@wires) { open my $o, '>', $_ or die $!; print $o 'spoiled'; close $o }
    is( run_one( $uses, $dir )->[0], 'LOAD', '...and the same inputs read the cached wire again' );
    write_file( 'SHMod.pm', "package SHMod; sub v { 2 } 1;\n" );
    is( run_one( $uses, $dir )->[0], 'TAP_SAME', '...while a change to a module it loads makes a new one' );
}
done_testing;
