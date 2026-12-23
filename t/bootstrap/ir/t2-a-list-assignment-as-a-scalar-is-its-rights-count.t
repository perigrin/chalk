# ABOUTME: A list assignment read as a scalar -- a condition, a count -- is how many items were on its
# ABOUTME: right, whatever its targets took; as a sub's last value in a list it is its targets (refused or perl's).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::LLI;
use Chalk::CodeGen::Harness::TapDiff;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

while ( my $line = <DATA> ) {
    chomp $line;
    my ( $want, $src ) = split /\t/, $line, 2;
    my ( $fh, $pl ) = Chalk::Test::Temp->file(".pl");
    print $fh "$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    # (STOPPED: compiled, and stopped by name when it runs)
    my $got = $r->{verdict} eq "DIFFERS" && ( $r->{llvm}{err} // "" ) =~ /chalk: refused at run time/ ? "STOPPED" : $r->{verdict};
    $want = $got if $want eq "EITHER" && $got =~ m{\A(?:SAME|REFUSED|STOPPED)\z};   # (EITHER: never a wrong answer)
    is $got, $want, $src or diag $r->{why} // "", " perl=$r->{perl}{out} chalk=", $r->{llvm}{out} // "";
}
done_testing;
__DATA__
SAME	my @l = (1, 2, 3); if (my ($p, $q) = @l) { print "$p$q\n" } else { print "none\n" }
EITHER	my @l; if (my ($p, $q) = @l) { print "some\n" } else { print "none\n" }
SAME	my @l = (0); print "one\n" if my ($z) = @l;
SAME	my @l = (1, 2, 3); print "none\n" unless my ($z) = grep { $_ > 5 } @l;
SAME	my @l = (1, 2, 3); my $c = (my ($x, $y) = @l); print "$c $x$y\n";
SAME	my %h = (a => 1); while (my ($k, $v) = each %h) { print "$k$v\n" }
SAME	my @l = (1, 2, 3); my $n = 0; while (my ($x) = splice @l, 0, 1) { $n += $x } print "$n\n";
EITHER	sub f { my ($a, $b) = @_ } my @r = f(1, 2, 3); my $n = f(1, 2, 3); print scalar(@r), "$n\n";
EITHER	sub f { return my ($a, $b) = @_ } my @r = f(1, 2, 3); print "@r\n";
EITHER	my @l = (1, 2, 3); print((my ($x, $y) = @l), "\n");
