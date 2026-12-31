# ABOUTME: tools/t2-new-probes.pl: audit probes through the LLVM builder that is being written, against
# ABOUTME: perl: its verdicts, its counts and its exit status, on 42 probes taken and one refused.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::CodeGen::Harness::LLI;
use Chalk::Test::NewPath;

my $path = Chalk::Test::NewPath->new;
plan skip_all => 'perl5-son not found at ' . $path->son . ' (set PERL5_SON_LIB)' unless -f $path->son . '/B/SoN.pm';
plan skip_all => 'no lli' unless Chalk::CodeGen::Harness::LLI->lli;

my $TOOL  = "$^X -Ilib -It/lib tools/t2-new-probes.pl";
# (forty that between them hold every kind of node that a probe taken in stage 2A holds)
my @taken = qw(ag10 ag11
    fab53 uuh37 ttg36 tth52 tth50 uuh27 vvi122 uuh36 uul28 yyg91
    tta34 yyj22 fab73 faw15 uua58 kh093 yyg89 tta36 ttf72 ttq03
    ttf73 tta45 kh100 ttf71 ttrh487 zmi71 la7 ald12 fab28 ttrn085
    uuc48 uuh25 uuh26 kh235 uug27 vvi118 tta47 ttrh488 uua55 ttrh531
);
my @lines = split /\n/, qx($TOOL --jobs 4 ag1 @taken 2>&1);
is $?, 0, 'exit 0: none broken, none wrong' or diag join "\n", @lines;
my %verdict = map { ( split /\t/ )[ 0, 1 ] } grep { /\t/ } @lines;
is $verdict{$_}, 'SAME', "$_ prints what perl prints" for @taken;
is $verdict{ag1}, 'REFUSED', 'ag1 is refused';
is_deeply [ grep { /\t/ } @lines ], [ sort grep { /\t/ } @lines ], 'sorted by name';
is scalar( grep { $_ eq 'REFUSED=1 SAME=42' } @lines ), 1, 'the counts';

qx($TOOL no-such-probe 2>&1);
isnt $?, 0, 'a probe that does not exist is an error';

done_testing;
