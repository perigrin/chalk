# ABOUTME: A sub or an if whose ways give an array or a hash reference each (`return [0, 0] if $x; return [$a, $b]`):
# ABOUTME: the reference of the way taken, the same array.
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
    q{sub a1 ($x, $y) { return undef unless defined $x && defined $y; $x + $y } sub s1 ($x, $y) { defined $x && defined $y ? $x - $y : undef } sub cn ($x, $xs, $y, $ys) { return [ 0, 0 ] if ( defined $x && $x == 0 ) || ( defined $y && $y == 0 ); my $sx = defined $x ? ( $x < 0 ? -1 : 1 ) : $xs; my $sy = defined $y ? ( $y < 0 ? -1 : 1 ) : $ys; return [ a1( $x, $y ), $sx * $sy ] } print join(",", map { @$_ } cn(0,1,2,1), cn(-1,1,2,1), cn(3,1,2,1)), "\n";
},
    q{sub a1 ($x, $y) { return undef unless defined $x && defined $y; $x + $y } sub s1 ($x, $y) { defined $x && defined $y ? $x - $y : undef } sub cn ($x, $y) { return [ 0, 0 ] if $x == 0; return [ a1( $x, $y ), 5 ] } print join(",", map { @$_ } cn(0,1), cn(1,2)), "\n";
},
    q{sub a1 ($x, $y) { return undef unless defined $x && defined $y; $x + $y } sub g ($c, $ov) { return [ undef, a1( $ov->[1], 1 ) ] if $c; return [ $ov->[1], undef ] } print join(",", map { map { $_ // "u" } g($_, [4,8])->@* } 0, 1), "\n";
},
    q{sub op ($c, $x) { return { a => 1 } if $c == 0; return { a => 2, b => $x } if $c == 1; my $r = []; for (1 .. $c) { $r = [$r, $_] } return $r } print op(0,0)->{a}, op(1,4)->{b}, scalar(op(3,0)->@*), op(3,0)->[0][1], "\n";
},
    q{sub op ($c, $x) { my $r = $c ? [1] : undef; my $l; if ($c > 1) { $l = [4, $c] } else { $l = $x } push @$l, 9; return ($r ? "r" : "u") . "@$l" } my $q = [3]; print op(2,$q), op(1,$q), op(0,$q), "@$q\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
