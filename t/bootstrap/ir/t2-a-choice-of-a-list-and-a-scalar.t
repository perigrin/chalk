# ABOUTME: `my @i = $c ? $r->@* : $r`: the list's items or the scalar, never the list's count.
# ABOUTME: In a list, an argument, a foreach, a return.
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
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub r ($n, $t) { my $lit = sub ($x) { ref $x eq "ARRAY" && @$x < 3 }; my @arms = $t->@[1, 2]; return 0 unless grep { $lit->($_) } @arms; for my $a (@arms) { my @items = $lit->($a) ? $a->@* : ($a); return 0 if grep { !$_ } @items } return 1 } print r(1, [0, [1, 2], 5]), r(1, [0, 3, 5]), r(1, [0, [1, 0], 5]), r(1, [0, [1], 0]), r(1, [0, [1], [4,5,6]]), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub r ($c, $a) { my @i = $c ? $a->@* : ($a); return 0 if grep { !$_ } @i; return 1 } print r(1, [1, 0]), r(1, [1, 1]), r(0, 0), r(0, 4), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub r ($c, $a) { my @i = $c ? $a->@* : ($a); my $n = 0; for my $x (@i) { $n++ if !$x } return "$n/" . @i . "@i" } print r(1, [1, 0]), "|", r(0, 0), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub r ($a) { my @i = $a->@*; return 0 if grep { !$_ } @i; return 1 } print r([1, 0]), r([1, 1]), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub r ($c, $a) { my @i = $c ? $a->@* : ($a); my $n = grep { !$_ } @i; return $n } print r(1, [1, 0]), r(1, [1, 1]), r(0, 0), r(0, 4), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub r ($c, $t) { for my $a (@$t) { my @i = $c ? $a->@* : ($a); return 0 if grep { !$_ } @i } return 1 } print r(1, [[1, 0], [1, 1]]), r(1, [[1, 1], [1,0]]), r(1, [[1,1]]), r(0, [0, 3]), "\n";
},
    q{use v5.42; no warnings;
sub r ($c, $a) { my @i = $c ? $a->@* : ($a); return "@i" } print r(1, [1, 0]), "|", r(0, 5), "\n";
},
    q{use v5.42; no warnings;
sub r ($c, $a) { my @i = $c ? $a->@* : ($a, 7); return "@i" } print r(1, [1, 0]), "|", r(0, 5), "\n";
},
    q{use v5.42; no warnings;
sub r ($c, $a) { my @i = ($c ? @$a : $a); return "@i" } print r(1, [1, 0]), "|", r(0, 5), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub g { return wantarray ? (4, 5) : 6 } sub r ($c, $a, %o) { my @i = $c ? $a->@* : $a; my $n = $c ? $a->@* : 5; my @k = (1, $c ? %o : "z"); my ($x, $y) = $c ? @$a : 3; my $z = [$c ? @$a : 9]; my %h = (q => 1, $c ? %o : ()); return join(",", @i, "/", $n, "/", scalar(@k), "/", $x, $y // "u", "/", @$z, "/", %h == 1 ? 1 : 2) } sub q ($c) { my @m = $c ? g() : 8; my $s = $c ? g() : 8; "@m $s" } print r(1, [1, 0], w => 2), "|", r(0, 5, w => 3), q(0), q(1), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my @I = (1,2); print 1 ? @I : 5, "|", (@ARGV ? 5 : @I) > 1, "\n"; for my $v (@ARGV ? 1 : (3, 4)) { print $v } my ($c, @w) = (1, 7, 8); for my $v ($c ? @w : $c) { print $v } print join("-", map { $_ + 1 } $c ? @w : $c), "\n";
},
    # (`my @n = @{...}` is a check and a copy: an && reading both the array and its count stands after the check)
    q{use v5.42; sub f ($r) { my $kind = $r->{k}; my @n = ( $r->{w} // [] )->@*;
my $s = $kind eq "S" && @n == 2 && $n[1] >= 0 && $n[1] < @n ? [ scalar @n, $n[1] ] : undef; return $s ? "@$s" : "u" } print f({ w => [5, 1], k => "S" }), f({ k => "T" }), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
