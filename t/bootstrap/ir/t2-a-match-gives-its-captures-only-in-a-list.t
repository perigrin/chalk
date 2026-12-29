# ABOUTME: A match gives its captures in list context and its truth in scalar context, whatever takes the value after.
# ABOUTME: T2 guessed from what takes it: `my $r = $x =~ /(b)/; print $r` printed the capture.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

my $x = 'use v5.42; my $x = "ab"; ';
same 'kept, then printed'       => $x . 'my $r = $x =~ /(b)/; print $r, "\n";';
same 'kept, then joined'        => $x . 'my $r = $x =~ /(b)/; print join(",", $r, 5), "\n";';
same 'kept, then an item'       => $x . 'my $r = $x =~ /(b)/; my @a = ($r); print "@a\n";';
same 'an assignment as an item' => $x . 'my @a = (my $r = $x =~ /(b)/); print "@a\n";';
same 'kept, then returned'      => $x . 'sub g { my $r = $x =~ /(b)/; return $r } my @l = g(); print "@l ", scalar(g()), "\n";';
same 'kept in a map block'      => $x . 'my @l = map { my $r = /(b)/; $r } qw(ab b); print "@l\n";';
same 'a pattern made at run time, both ways' => $x . 'my $p = qr/(b)/; my $r = $x =~ $p; my @a = ($r); print "@a\n"; my @b = $x =~ /(b)/; print "@b\n";';
same 'scalar() printed'         => $x . 'print scalar($x =~ /(b)/), "\n";';
same 'scalar() joined'          => $x . 'print join(",", scalar($x =~ /(b)/), 5), "\n";';
same 'scalar() an item'         => $x . 'my @a = (scalar($x =~ /(b)/), 5); print "@a\n";';
same 'scalar() an argument'     => $x . 'sub f { "@_" } print f(scalar($x =~ /(b)/)), "\n";';
same 'scalar() a hash value'    => $x . 'my %h = (k => scalar($x =~ /(b)/)); print $h{k}, "\n";';
same 'scalar() list-assigned'   => $x . 'my ($p, $q) = (scalar($x =~ /(b)/), 5); print "$p$q\n";';
same 'scalar() in brackets'     => $x . 'my $r = [scalar($x =~ /(b)/)]; print "@$r\n";';
same 'scalar() returned'        => $x . 'sub g { return scalar($x =~ /(b)/) } print g(), "\n"; my @l = g(); print "@l\n";';
same 'one pattern, both ways in one list' => $x . 'my @a = (scalar($x =~ /(b)/), $x =~ /(b)/, scalar($x =~ /(b)/)); print "@a\n";';
same 'an arm of a choice in a list' => $x . 'my @l = ($x eq "ab" ? $x =~ /(a)/ : 0, 1 ? $x =~ /(b)/ : 0); print "@l\n";';
same 'an arm that does not match'   => $x . 'my @l = ($x eq "ab" ? $x =~ /(z)/ : 0, 9); print "@l\n";';
same 'the last of && in a list' => $x . 'my @l = ($x && $x =~ /(b)/, 9); print "@l\n";';
same 'returned after another'   => $x . 'sub g { return (1, $x =~ /(b)/) } my @l = g(); print "@l ", scalar(g()), "\n";';
same 'returned, matching nothing' => $x . 'sub g { return $x =~ /(z)/ } my @l = g(); print scalar(@l), "[", scalar(g()), "]\n";';
same 'returned behind &&'       => $x . 'sub g ($c) { return $c && $x =~ /(b)/ } my @l = g(1); print "@l ", scalar(g(1)), "\n";';
same 'returned, an arm'         => $x . 'sub g ($c) { return $c ? $x =~ /(b)/ : 7 } my @l = g(1); print "@l ", scalar(g(1)), "\n";';
same 'returned before ||'       => $x . 'sub g { return $x =~ /(z)/ || 5 } my @l = g(); print "@l ", scalar(g()), "\n";';
same 'a do block'               => $x . 'my @l = do { $x =~ /(b)/ }; print "@l\n"; my $s = do { $x =~ /(b)/ }; print "$s\n";';
same 'a grep and a sort'        => $x . 'my @l = grep { /(b)/ } qw(ab b c); print "@l\n"; my @m = sort { $a =~ /(b)/ <=> $b =~ /(b)/ } qw(b a); print "@m\n";';
same 'a test'                   => $x . 'my $n = 0; $n++ if $x =~ /(b)/; $n += 2 unless $x =~ /(z)/; print $n, !!($x =~ /(b)/), "\n";';
same 'counted'                  => $x . 'my $n = () = $x =~ /(a)(b)/; my $m = () = $x =~ /(z)/; print "$n$m\n";';
same 'a loop over it'           => $x . 'for my $e ($x =~ /(a)(b)/) { print $e } print "\n"; my $r = $x =~ /(b)/; for my $e ($r, 2) { print $e } print "\n";';
same 'pushed'                   => $x . 'my @a; push @a, $x =~ /(a)(b)/; push @a, scalar($x =~ /(a)/); print "@a\n";';
done_testing;
