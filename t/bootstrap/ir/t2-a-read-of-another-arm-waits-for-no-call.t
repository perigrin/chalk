# ABOUTME: A read through a reference only another arm makes does not wait across a call in this one; one this way goes
# ABOUTME: on to is made before the call.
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
    q{sub a1 ($x, $y) { return undef unless defined $x && defined $y; $x + $y } sub s1 ($x, $y) { defined $x && defined $y ? $x - $y : undef } sub f ($op, $x, $y) { return [ a1( $x->[0], $y->[0] ), a1( $x->[1], $y->[1] ) ] if $op eq "A"; return [ s1( $x->[0], $y->[1] ), s1( $x->[1], $y->[0] ) ] if $op eq "S"; return [9] } print join(",", map { @$_ } f("A", [1,2], [3,4]), f("S", [1,2], [3,4]), f("M", [1], [2])), "\n";
},
    q{sub a1 ($x, $y) { return undef unless defined $x && defined $y; $x + $y } sub s1 ($x, $y) { defined $x && defined $y ? $x - $y : undef } sub g ($c, $ov) { return [ undef, s1( $ov->[1], 1 ) ] if $c eq "lt"; return [ undef, $ov->[1] ] if $c eq "le"; return [ a1( $ov->[0], 1 ), undef ] if $c eq "gt"; return [ $ov->[0], undef ] } print join(",", map { map { $_ // "u" } g($_, [4,8])->@* } qw(lt le gt x)), "\n";
},
    q{my $r = [1, 2]; sub s1 { $r->[0] = 9; $r->[1] = 8; 5 } sub g ($c, $o) { my $x; if ($c == 1) { $x = s1() } elsif ($c == 2) { $x = s1($o->[0]) } else { $x = $o->[0] } return $x . $o->[0] . $o->[1] } print g(3, $r), g(1, $r); $r->[0] = 1; $r->[1] = 2; print g(2, $r), "\n";
},
    q{my $r = {k => 1}; sub s1 { $r->{k} = 9; 5 } sub g ($c, $o) { my $s = ""; for my $i (1, 2, 3) { if ($i == $c) { s1() } else { $s .= $o->{k} } } return $s } print g(1, $r); $r->{k} = 1; print g(2, $r); $r->{k} = 1; print g(3, $r), "\n";
},
    q{my $r = {k => 1}; sub s1 { $r->{k} = 9; 5 } sub g ($c, $o) { my $v = $o->{k}; if ($c) { s1(); return $v . $o->{k} } else { return $v } } print g(1, $r); $r->{k} = 1; print g(0, $r), "\n";
},
    q{my $r = {k => 1}; sub s1 { $r->{k} = 9; 5 } sub g ($c, $o) { return s1() if $c; return $o->{k} } print g(1, $r), g(0, $r), g(1, undef), "\n"; my $q = eval { g(0, undef) }; print $q // "u", $@, "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
