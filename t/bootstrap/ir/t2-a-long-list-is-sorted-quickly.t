# ABOUTME: A plain sort is a merge sort (T2): 20,000 items in no order in well under a second, where moving each back
# ABOUTME: past every greater one took four. Items that compare equal keep their order, as perl's do, either way round.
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
    [ 'none, one, two, three', 'my @n; my @o = (4); my @t = ( 2, 1 ); my @r = ( 3, 1, 2 ); print scalar( my @z = sort @n ), "|", join( ",", sort @o ), "|", join( ",", sort @t ), "|", join( ",", sort @r ), "\n";' ],
    [ 'each length to 20', 'for my $n ( 1 .. 20 ) { my @a = map { ( $_ * 7 ) % 23 } 1 .. $n; print join( ",", sort { $a <=> $b } @a ), " ", join( ",", sort { $b <=> $a } @a ), " ", join( ",", sort @a ), "\n" }' ],
    [ 'equal items keep their order', 'my @a = ( "1.0", "2", "1", "01", "2.0", "1.00", "02" ); print join( ",", sort { $a <=> $b } @a ), " ", join( ",", sort { $b <=> $a } @a ), "\n";' ],
    [ 'the elements themselves', 'my @a = ( 5, 3, 9, 1 ); $_ *= 2 for sort { $a <=> $b } @a; print "@a\n";' ],
    [ 'undef, and strings past 0xFF', 'no warnings; my @a = ( "b", undef, "\x{2014}", "a", "" ); print join( ",", map { defined $_ ? length $_ : "u" } sort @a ), "\n";' ],
    [ '20,000 items', 'my $n = 20000; my @a = map { ( $_ * 7919 ) % $n } 1 .. $n; my @s = sort @a; my @t = sort { $a <=> $b } @a; print "$s[1] $s[-1] $t[1] $t[-1]\n";' ],
) {
    my ( $name, $src ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src"; close $fh;
    my $from = time;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
    cmp_ok time - $from, '<', 5, "$name: quick" if $name =~ /items\z/;
}

done_testing;
