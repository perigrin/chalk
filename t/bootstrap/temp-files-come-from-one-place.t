# ABOUTME: Every test makes its temporary files through Chalk::Test::Temp, under $CHALK_TEST_TMP
# ABOUTME: (the harness's per-run directory, which it removes); no test file loads File::Temp.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Find;

use Chalk::Test::Temp;
my $T = 'Chalk::Test::Temp';

# WHY. Chalk compiles its own t/**, and a test that loads File::Temp makes
# chalk follow File::Temp, Carp, Symbol and File::Spec -- code outside chalk's
# subset (heredocs, globs, string-built symbols), refused and refused again.
# A class of chalk's own does the one thing the tests need. Its files are
# not removed by the test: the harness removes the run's directory.

my $root = "t/tmp-temp-$$";
{
    local $ENV{CHALK_TEST_TMP} = $root;
    is( $T->root, $root, 'the run directory: $CHALK_TEST_TMP' );

    my ( $fh, $path ) = $T->file('.pl');
    like( $path, qr/\A\Q$root\E\/[^\/]+\.pl\z/, 'a file: in the run directory, with its suffix' );
    print $fh "print 42;\n";
    close $fh;
    open my $in, '<', $path or die "$path: $!";
    is( do { local $/; <$in> }, "print 42;\n", 'written through its handle' );

    my ( undef, $other ) = $T->file('.pl');
    isnt( $other, $path, 'a second file: another name' );
    my ( undef, $bare ) = $T->file;
    like( $bare, qr/\A\Q$root\E\/[^\/.]+\z/, 'no suffix: none' );

    my $d = $T->dir;
    ok( -d $d, 'a directory: made' );
    like( $d, qr/\A\Q$root\E\//, '... in the run directory' );
    isnt( $T->dir, $d, 'a second directory: another' );

    # A NAME ALREADY THERE: the run removes nothing until it ends, pids come
    # round again over thousands of probes, and a harness seeds rand the same
    # each time -- the audit probes lost 3371 answers to "File exists". The
    # name taken next is made here first; the class takes another.
    my ($k) = $T->dir =~ /-(\d+)-\d+\z/;
    srand(7); my $r = int( rand 1e9 );
    mkdir "$root/t$$-" . ( $k + 1 ) . "-$r" or die $!;
    srand(7);
    my $taken = $T->dir;
    ok( -d $taken, 'the next name already there: a directory made all the same' );
    isnt( $taken, "$root/t$$-" . ( $k + 1 ) . "-$r", '... under another name' );
    open my $was, '>', "$root/t$$-" . ( $k + 2 ) . "-$r.pl" or die $!;
    print $was "kept\n"; close $was;
    srand(7);
    my ( undef, $p ) = $T->file('.pl');
    isnt( $p, "$root/t$$-" . ( $k + 2 ) . "-$r.pl", 'a file the same: another name, the old one left as it was' );
}
{
    local $ENV{CHALK_TEST_TMP};
    delete $ENV{CHALK_TEST_TMP};
    local $ENV{TMPDIR} = $root;
    is( $T->root, "$root/chalk-test-$<", 'no run directory: one per user under $TMPDIR' );
}
system( 'rm', '-rf', $root );

# ONE PLACE: no test file loads File::Temp.
# (the name built from pieces, so this file does not match itself)
my $ft = join "::", "File", "Temp";
my $loads = qr/^\s*(?:use|require)\s+\Q$ft\E\b|\Q$ft\E(?:::|->)/;
my @uses;
find( { no_chdir => 1, wanted => sub {
    return unless /\.(?:t|pm|pl)\z/ && -f;
    open my $fh, '<', $_ or return;
    while ( my $l = <$fh> ) {
        push @uses, "$File::Find::name:$." if $l =~ $loads;
    }
} }, 't' );
is_deeply( \@uses, [], 'no test file loads File::Temp' ) or diag( scalar(@uses) . " uses" );

# NOR Test2: tests use Test::Chalk, which chalk compiles. Only the test that
# holds Test::Chalk to Test::More and Test2's output loads them (its oracle).
my $t2 = join "", "Test", "2";
my @t2;
find( { no_chdir => 1, wanted => sub {
    return unless /\.(?:t|pm|pl)\z/ && -f && !m{test-chalk-under-perl\.t\z|lib/Test/Chalk\.pm\z};
    open my $fh, "<", $_ or return;
    while ( my $l = <$fh> ) { push @t2, "$File::Find::name:$." if $l =~ /^\s*use\s+\Q$t2\E::/ }
} }, "t" );
is_deeply( \@t2, [], "no test file loads Test2" );

done_testing;
