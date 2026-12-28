# ABOUTME: A program lowered with CHALK_T2_CHECK_HEAP=1 and run with CHALK_T2_HEAP_REPORT=1 says at its
# ABOUTME: end, on STDERR, how many blocks of each kind it made and their bytes; else it says nothing.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Target::LLVM::Runtime;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;

# lowered($src, $check) -> the .ll file of the program (a process each: the mode is read once in one)
sub lowered ( $src, $check ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    local $ENV{CHALK_T2_CHECK_HEAP} = $check;
    my $ll = qx($^X -Ilib -It/lib -MChalk::CodeGen::Harness::TapDiff -e 'local ( \@ARGV, \$/ ) = Chalk::CodeGen::Harness::TapDiff->ll_of(\$ARGV[0]); print <>' $pl);
    my ( $out, $path ) = Chalk::Test::Temp->file('.ll');
    print $out $ll;
    close $out;
    return $path;
}

# said($ll, $report) -> (STDERR, { kind => [ blocks, bytes ] })
sub said ( $ll, $report ) {
    local $ENV{CHALK_T2_HEAP_REPORT} = $report;
    my $err = qx($LLI $ll 2>&1 >/dev/null);
    return ( $err, { map { /\Aheap: (.+) blocks (\d+) bytes (\d+)\z/ ? ( $1 => [ $2, $3 ] ) : () } split /\n/, $err } );
}

# (a package array: a `my` one is freed after its last use)
my $ARRAYS = 'use v5.42; our @k; for my $i (1 .. %d) { push @k, [ $i ] } print scalar @k, "\n"; %s';
my $few    = lowered( sprintf( $ARRAYS, 5, '' ), 1 );
my ( undef, $five ) = said( $few, 1 );
for my $end ( '', 'exit 3;', 'die "x\n";' ) {
    my ( undef, $many ) = said( lowered( sprintf( $ARRAYS, 15, $end ), 1 ), 1 );
    my $more = ( $many->{array}[0] // 0 ) - ( $five->{array}[0] // 0 );
    ok( $more >= 10, "ten more arrays are ten more blocks, ending by '$end': $more" );
    ok( ( $many->{array}[1] // 0 ) - ( $five->{array}[1] // 0 ) >= 10 * 56, '...and their bytes' );
}
is( ( said( $few, 0 ) )[0], '', 'without CHALK_T2_HEAP_REPORT it says nothing' );
is( ( said( lowered( sprintf( $ARRAYS, 5, '' ), 0 ), 1 ) )[0], '', 'nor does a program lowered without the check' );

done_testing;
