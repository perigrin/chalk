# ABOUTME: `my @q = (4, 5); ($x, @q) = (6, 7)`: a list assignment that fills an array or hash the program already
# ABOUTME: made, in a sub, a loop and a branch; what is read after it, and a whole assign of that variable.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

for my $src (
    q{sub f { my @q = (4,5); my $x; ($x, @q) = (6,7); print "$x @q\n" } f();},
    q{my @r = (9, 9); my $x; sub g { return (1,2,3) } ($x, @r) = g(); print "$x @r\n";},
    q{sub f { my @q = (4,5); my $n = @q; my $x; ($x, @q) = (6,7,8); print "$n $x @q ", scalar(@q), "\n" } f();},
    q{sub f { my @q = (4,5); my $x; ($x, @q) = @q; print "$x @q\n" } f();},
    q{sub f { my @q = (1..5); my $s = 0; while (@q) { my $x; ($x, @q) = @q; $s += $x } print "$s ", scalar(@q), "\n" } f();},
    q{sub f ($c) { my @q = (4,5); my $x = 0; if ($c) { ($x, @q) = (6,7) } print "$x @q\n" } f(0); f(1);},
    q{sub f { my @q = (4,5); my $r = \@q; my $x; ($x, @q) = (6,7); print "$x @q @$r\n" } f();},
    q{sub f { my %h = (a => 1); my $x; ($x, %h) = (6, b => 7); print join(",", $x, map { "$_$h{$_}" } sort keys %h), "\n" } f();},
    q{sub f { my @q = (4,5); my @s = @q; my $x; ($x, @q) = (6,7); print "@s|@q\n" } f();},
    q{sub f { my @q = (4,5); my $x; push @q, 9; ($x, @q) = (6, @q); push @q, 1; print "$x @q\n" } f();},
    q{sub f { my (@a, @b); my @q = (4,5); my $x; ($x, @q) = (1); print "$x [@q]\n" } f();},
    q{sub f { my @q = (4,5); for my $i (1..2) { my $x; ($x, @q) = (@q, $i); print "$x @q\n" } } f();},
    q{sub f { my @q = (4,5); my $c = sub { "@q" }; my $x; ($x, @q) = (6,7); print $c->(), "\n" } f();},
    q{sub f { my $x = 1; my @q = ($x, 2); ($x, @q) = ($q[1], $x, $q[0]); print "$x @q\n" } f();},
    q{sub f { my @q = (4,5); my $n = (my $x, @q) = (6,7,8); print "$n $x @q\n" } f();},
    q{sub f { my @q = (4,5); my $x; $q[1] = 8; ($x, @q) = @q; print "$x $q[0] $#q\n"; @q = (1,2,3); print "@q\n"; @q = (); print scalar(@q), "\n" } f();},
    q{sub f (@l) { my @q = @l; my @o; while (@q) { my $x; ($x, @q) = @q; push @o, $x * 2 } print "@o\n" } f(1..4);},
    q{sub f { my %h = (a => 1, b => 2); my $x; ($x, %h) = (6, %h, c => 3); print join(",", $x, map { "$_$h{$_}" } sort keys %h), "\n"; %h = (z => 1); print join(",", %h), "\n" } f();},
    q{sub f ($r) { my ($c, @a) = $r->@*; print "$c @a|"; ($c, @a) = (@a, $c); print "$c @a\n"; for my $e (@a) { $e .= "!" } print "@a\n" } f([1,2,3]);},
    q{my @r = (9, 9); my $x; sub g { return "@r" } ($x, @r) = (1,2,3); print "$x @r ", g(), "\n";},
    q{sub f { my @q = (4,5); if (@q > 1) { my $x; ($x, @q) = @q; } else { @q = (7) } print "@q\n"; my @c = @q; push @q, 1; print "@c|@q\n" } f();},
    q{sub f { my @q = sort { $a <=> $b } (3,1,2); my $x; ($x, @q) = @q; print "$x|@q\n"; my @m = map { $_ + 1 } @q; print "@m\n" } f();},
    q{sub f { my @q = (1,2); my $s = "@q"; my $x; ($x, @q) = (8, 9); print "$s $x @q\n"; return @q } my @z = f(); print "@z ", scalar(f()), "\n";},
    q{sub f (@l) { my @q = map { $_ * 2 } @l; my $x; ($x, @q) = @q; print "$x|@q\n"; @q = reverse @q; print "@q\n"; @q = grep { $_ > 4 } @q; print "@q\n" } f(1..4);},
    q{my @s = map { $_ + 1 } 1..3; sub g { return "@s" } print g(), "\n"; my $x; ($x, @s) = @s; print "$x ", g(), "\n"; @s = map { $_ * 2 } @s; print g(), "\n";},
    q{sub f ($r) { my %h = $r->%*; my $x; ($x, %h) = (1, %h, z => 26); print join(",", map { "$_$h{$_}" } sort keys %h), "\n"; %h = map { $_ => 1 } "q", "r"; print join(",", sort keys %h), "\n"; print $r->{z} // "none", "\n" } f({ a => 1 });},
    q{sub f ($r) { my @q = $r->@*; my ($x, $y); ($x, $y, @q) = @q; print "$x $y @q\n"; print "$r->@*\n"; @q = $x > 1 ? (7, 8) : (9); print "@q\n" } f([1,2,3,4]); f([5,6]);},
) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; $src\n"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;
