# ABOUTME: A list assigned to a class's fields (`($file, $line) = ($f, $l)`): each scalar one its value by place, an
# ABOUTME: array or hash one the rest; every value made before any store.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class'; no warnings; $src\n"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{class N { field $f; field $l; method set ($x, $y, $p = undef) { ($f, $l) = ($x, $y); return } method g () { return "$f$l" } } my $n = N->new; $n->set(1, 2); print $n->g, "\n"; $n->set(3); print $n->g, "\n";},
    q{class N { field $k; field @r; method set (@x) { ($k, @r) = @x; return } method g () { return "$k(@r)" } } my $n = N->new; $n->set(1, 2, 3); print $n->g, "\n"; $n->set(4); print $n->g, "\n";},
    q{class N { field $k; field %h; method set (@x) { ($k, %h) = @x; return } method g () { return $k . join ",", map { "$_$h{$_}" } sort keys %h } } my $n = N->new; $n->set(1, a => 3, b => 4); print $n->g, "\n"; $n->set(1, a => 5); print $n->g, "\n";},
    q{class N { field $a = 1; field $b = 2; method swap () { my $o = $a; ($a, $b) = ($b, $a); return "$o$a$b" } } my $n = N->new; print $n->swap, $n->swap, "\n";},
    q{class N { field $a = 1; field @l = (5, 6); method m () { my ($x, $y); ($x, $a, $y) = @l; my $z = $a; ($a, @l) = (@l, $a); return "$x$a$z" . ($y // "u") . "@l" } } print N->new->m, "\n";},
    q{class N { field @l = (5, 6, 7); method m () { my ($x) = @l; my ($p, $q) = @l; push @l, 8; $l[0] = 9; my $n = () = @l; return "$x$p$q$n" } } print N->new->m, "\n";},
    q{class N { field $a; field $b; method m (@l) { my $n = (($a, $b) = @l); return "$n$a$b" } } print N->new->m(7, 8, 9), "\n";},
    q{class N { field $a = 0; method m ($r) { for my $p ($r->@*) { my $k; ($k, $a) = $p->@*; print "$k$a " } return $a } } print N->new->m([[1, 2], [3, 4]]), "\n";},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
