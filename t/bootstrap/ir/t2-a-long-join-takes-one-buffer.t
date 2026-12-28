# ABOUTME: A join of many pieces fills one buffer (T2): 60,000 lines take seconds and megabytes, not a copy of all
# ABOUTME: that went before for each line -- and joins of bytes, characters, both, one piece and none are perl's.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

for my $case (
    [ 'many lines', 'my $n = 60_000; my @l = map { "line number $_" } 1 .. $n; my $s = join "\n", @l; print length $s, substr( $s, 0, 30 ), substr( $s, -20 ), "\n";' ],
    [ 'none, one, empty ones', 'my @n; print "[", join( ",", @n ), "][", join( ",", "a" ), "][", join( ",", "", "" ), "][", join( "", "", "b", "" ), "]\n";' ],
    [ 'undef and numbers', 'no warnings; my @l = ( 1, undef, 2.5, -3 ); print join( ":", @l ), join( undef, @l ), "\n";' ],
    [ 'bytes, then characters, then bytes', 'my @l = ( "a\xe9", "\x{100}b", "\xff", "c" ); my $s = join "-", @l; print length $s, " ", join( ",", map { ord } split //, $s ), "\n";' ],
    [ 'a separator past 0xFF', 'my @l = ( "\xe9", "b", "c" ); my $s = join "\x{263a}", @l; print length $s, " ", ord( substr $s, 1, 1 ), " ", ord $s, "\n"; print length join( "\x{263a}", "\xe9" ), "\n";' ],
    [ 'a join of joins, its pieces unchanged', 'my @l = map { join "", $_, "x" } 1 .. 5; my $a = join "|", @l; my $c = join "|", $a, @l, $a; print "$a $c @l\n";' ],
) {
    my ( $name, $src ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src"; close $fh;
    my $from = time;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
    cmp_ok time - $from, '<', 10, "$name: quick" if $name eq 'many lines';
}

done_testing;
