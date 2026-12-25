# ABOUTME: `my ($x, $y) = @$r`, of an array, a reference's, a choice of them, a field: each variable the element by its
# ABOUTME: place as it was there, whatever is stored after, on every way the sub goes on.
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
    q{sub op ($x, $g) { my ( $lo, $hi ) = @$x; $lo = 5 if $g; return "$lo$hi" } print op([1,2],1), op([1,2],0), "\n";
},
    q{sub op ($x, $g) { my ( $lo, $hi ) = @$x; $lo = $g->[0] if $g; return "$lo$hi" } print op([1,2],[5]), op([1,2],0), "\n";
},
    q{sub a1 ($x, $y) { return undef unless defined $x && defined $y; $x + $y } sub op ($x, $g) { my ( $lo, $hi ) = @$x; $lo = $g->[0] if defined $g->[0]; return [ $lo, $hi ] } print join(",", map { @$_ } op([1,2],[3]), op([1,2],[])), "\n";
},
    q{sub op ($x, $g) { my ( $lo, $hi ) = @$x; my $z = "$lo$hi"; $lo = $g->[0] if $g->[0]; return "$z$lo$hi" } print op([1,2],[5]), op([1,2],[]), "\n";
},
    q{sub op ($x, $g) { my ( $lo, $hi ) = @$x; return "$lo$hi" } print op([1,2],1), "\n";
},
    q{sub op ($x) { my @a = @$x; my ( $lo, $hi ) = @a; return "$lo$hi" } print op([1,2]), "\n";
},
    q{sub op ($x) { my ( $lo, $hi ) = $x->{l}->@*; return "$lo$hi" } print op({l => [2,1]}), "\n";
},
    q{sub op ($x) { my ( $lo, $hi ) = $x ? @$x : (); return $lo // "u" } print op([2,1]), op(0), "\n";
},
    q{sub op ($x) { my ( $lo, $hi ) = (0, @$x); return "$lo$hi" } print op([2,1]), "\n";
},
    q{sub op ($x) { my ( $a, $b ) = @$x; $x->[0] = 9; push @$x, 4; shift @$x; return "$a$b@$x" } print op([1,2]), "\n";
},
    q{sub op ($x) { my @l = @$x; my ( $a, $b ) = @l; @l = (7, 8); $l[1] = 3; return "$a$b@l" } print op([1,2]), "\n";
},
    q{sub op ($x) { my @l = @$x; my ( $a, $b ) = @l; my $s = "@l"; push @l, 5; $l[0] = 6; return "$a$b$s@l" } print op([1,2]), "\n";
},
    q{sub m { $_[0][0] = 9 } sub op ($x, $c) { my ( $a, $b ) = $c ? @$x : (3); m($x); return $a . ($b // "u") . $x->[0] } print op([1,2],1), op([1,2],0), "\n";
},
    q{sub op ($x, $c) { my ( $a, $b ) = (0, @$x); if ($c) { $x->[0] = 5; $a = 7 } return "$a$b$x->[0]" } print op([1,2],1), op([1,2],0), "\n";
},
    q{sub op ($x, $c) { if ($c) { my ( $a, $b ) = @$x; $x->[1] = 4; return "$a$b" if $a > 1; } return "n$x->[1]" } print op([1,2],1), op([3,2],1), op([1,2],0), "\n";
},
    q{sub op ($x) { my $n = ( my ( $a, $b ) = @$x ); return "$n$a$b" } print op([5,6,7]), "\n";
},
    q{sub op ($x) { my ( $a, undef, $b ) = @$x; my ($c) = @$x; my $r = eval { my ($p, $q) = @$x; die "x\n" if $q > 6; $p }; return "$a$b$c" . ($r // "d") } print op([5,6,7]), op([5,7,8]), "\n";
},
    q{sub op ($x) { my ( $a, $b ) = @$x; for my $i (1 .. 2) { $a += $i; $x->[1]++ } return "$a$b" } print op([5,6]), "\n"; my ($p, $q) = @{[3, 4]}; my $f = sub { $p++ }; $f->(); print "$p$q\n";
},
    q{use experimental "class"; class R { field @k = (1,2); field %h = (a => 1); method m { my ($a, $b) = @k; push @k, 3; $k[0] = 7; my ($c) = @k; return "$a$b$c" } method h { my ($k, $v) = %h; $h{a} = 5; "$k$v" } } my $o = R->new; print $o->m, $o->h, "\n";
},
    q{sub a1 ($x, $y) { return undef unless defined $x && defined $y; $x + $y } sub s1 ($x, $y) { defined $x && defined $y ? $x - $y : undef } sub iv ($x) { $x ? [1, 9] : undef } sub gd ($x) { $x > 1 ? [3, undef] : undef } sub op ($x) { my $iv = iv($x) // return undef; my $g = gd($x) // return $iv; return $iv unless $x > 2; my ( $lo, $hi ) = @$iv; $lo = $g->[0] if defined $g->[0] && ( !defined $lo || $g->[0] > $lo ); $hi = $g->[1] if defined $g->[1] && ( !defined $hi || $g->[1] < $hi ); return [ $lo, $hi ] } print join(",", map { defined $_ ? @$_ : "u" } map { op($_) } 0 .. 3), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
