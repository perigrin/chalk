# ABOUTME: The self-host ratchet's parts: how many modules a t/ file loads, the baseline's
# ABOUTME: round trip, the gain and the loss against it, and one tiny test file judged end to end.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::SelfHost qw(modules_loaded compare read_baseline write_baseline run_one test_files ratchet_files);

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
write_baseline( { 't/a.t' => [ 'TAP_SAME', '', 3 ], 't/b.t' => [ 'LOAD', 'GAP: x', 7 ] }, $f );
is_deeply( read_baseline($f), { 't/a.t' => [ 'TAP_SAME', '', 3 ], 't/b.t' => [ 'LOAD', 'GAP: x', 7 ] }, 'the baseline round-trips' );

my $c = compare( read_baseline($f), { 't/a.t' => ['LOAD'], 't/b.t' => ['TAP_SAME'] } );
is_deeply( $c->{lost},   ['t/a.t'], 'a file that passed and no longer does is lost' );
is_deeply( $c->{gained}, ['t/b.t'], 'a file that newly passes is gained' );
is( $c->{passes}, 1, 'passes counts the files passing now, the baseline\'s where not run again' );
is( compare( read_baseline($f), {} )->{passes}, 1, '...so a run of no files keeps the baseline\'s count' );

SKIP: {
    skip 'no B::SoN (PERL5_SON_LIB)', 1 unless $ENV{PERL5_SON_LIB} && -d $ENV{PERL5_SON_LIB};
    is( run_one( $bare, $dir )->[0], 'TAP_SAME', 'a test file chalk compiles prints perl\'s TAP' );
}
done_testing;
