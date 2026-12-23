# ABOUTME: splice in T2: what it removes, what it puts in, every form of offset and length, and the
# ABOUTME: element scalars it moves (a reference to a later element still names it): perl's answer or a refusal by name.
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
SAME	my @a = (1 .. 6); while (my ($c, $r) = splice @a, 0, 2) { print "$c$r " } print scalar(@a), "\n";
SAME	my @a = (1 .. 6); my @r = splice @a, 1, 2; print "@r|@a\n";
SAME	my @a = (1 .. 6); my @r = splice @a, 2; print "@r|@a\n";
SAME	my @a = (1 .. 3); my @r = splice @a; print "@r|@a|\n";
SAME	my @a = (1 .. 6); my @r = splice @a, -2; print "@r|@a\n";
SAME	my @a = (1 .. 6); my @r = splice @a, 1, -2; print "@r|@a\n";
SAME	my @a = (1 .. 6); my @r = splice @a, -4, -1; print "@r|@a\n";
SAME	my @a = (1 .. 6); my @r = splice @a, 4, -5; print scalar(@r), "|@a\n";
SAME	my @a = (1 .. 3); my @r = splice @a, 1, 99; print "@r|@a\n";
SAME	my @a = (1 .. 3); my @r = splice @a, 3, 1, 4, 5; print scalar(@r), "|@a\n";
SAME	my @a = (1 .. 6); splice @a, 1, 2, 7, 8, 9; print "@a\n";
SAME	my @a = (1 .. 6); splice @a, 1, 3, "x"; print "@a\n";
SAME	my @a = (1 .. 6); splice @a, 1, 2, 8, 9; print "@a\n";
SAME	my @a = (1 .. 4); my @b = (7, 8); splice @a, 2, 0, @b, "z"; print "@a|@b\n";
SAME	my @a = (1 .. 3); splice @a, 1, 1, @a; print "@a\n";
SAME	my $r = [1 .. 5]; my @x = splice @$r, 1, 2, "p"; print "@x|@$r\n";
SAME	my @a = (1 .. 5); my $n = 1; my $k = $n + 1; for my $e (splice @a, $n, $k) { print "$e;" } print "@a\n";
SAME	my @a = (1 .. 5); my $r = \$a[3]; splice @a, 0, 2; $$r = 9; print "@a\n";
SAME	my @a = (1 .. 5); my $r = \$a[3]; splice @a, 1, 1, 6, 7, 8; $$r = 9; print "@a\n";
SAME	my @a = (1 .. 3); my $r = \$a[0]; my $v = 5; splice @a, 1, 1, $v; $v = 6; $a[1]++; print "@a $v\n";
SAME	my @a = ([1], [2], [3]); my @r = splice @a, 1, 1, [4, 5]; print "$r[0][0] $a[1][1] $a[2][0]\n";
STOPPED	my @a = (1 .. 3); my $ok = eval { splice @a, -5, 1; 1 }; print $ok ? "y" : "n", "|@a\n";
SAME	sub f { my @t = splice @_, 0, 2; return "@t|@_" } print f(1 .. 4), "\n";
REFUSED	my @a = (1 .. 6); my $l = splice @a, 1, 2; print "$l @a\n";
EITHER	sub f { my @a = (1 .. 6); return splice @a, 1, 2 } my @r = f(); my $l = f(); print "@r $l\n";
