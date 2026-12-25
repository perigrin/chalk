# ABOUTME: A method's default made anew each call (`method m ($seen = {})`), which B::SoN computes in the body by
# ABOUTME: counting the arguments, as a sub's is: T2 lowers both.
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
    q{class N { field $i :param; method m ($seen = {}) { return 1 if $seen->{$i}++; return $i > 0 ? N->new(i => $i - 1)->m($seen) : 7 + keys %$seen } } print N->new(i => 3)->m, N->new(i => 2)->m({ 2 => 1 }), N->new(i => 0)->m, "\n";},
    q{sub d { print "d"; return 4 } class N { method m ($x, $y = main::d(), $z = $x + $y) { return "$x$y$z\n" } } my $n = N->new; print $n->m(1), $n->m(1, 2), $n->m(1, 2, 3);},
    q{class N { method m ($x = [], @r) { push @$x, 1; return scalar(@$x) . "@r" } } my $n = N->new; print $n->m, $n->m, $n->m([5, 6]), $n->m([], 8, 9), "\n";},
    q{class N { method m ($x, $y = [$x]) { return "$x$y->[0]" } } my $n = N->new; print $n->m(3), $n->m(3, [4]), eval { $n->m } // "died: $@", "\n";},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
