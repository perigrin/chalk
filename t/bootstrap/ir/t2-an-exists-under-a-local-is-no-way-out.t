# ABOUTME: An `exists $m->{$k}` or `my ($x, @y) = @in` while a `local` holds, in a program with an eval, lowers:
# ABOUTME: T2 has no die for either, so the way out B::SoN gives it is never taken.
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
same( 'under a local, in an eval', <<'P' );
sub f ($b, $m, $k) { local $b->{memo} = 5; my $n = 0; if ( exists $m->{$k} ) { $n = $m->{$k} } return $n + $b->{memo} }
my $b = { memo => 1 };
print eval { f($b, { a => 2 }, "a") } // "died", " ", eval { f($b, {}, "a") } // "died", " $b->{memo}\n";
P
same( 'a list assign under a local, in an eval', <<'P' );
sub f ($b, $m) { local $b->{memo} = 5; my @in = $m->@*; if ( @in > 1 ) { my ( $x, @y ) = @in; return $x + @y + $b->{memo} } return $b->{memo} }
sub g ($b, $m, $d) { local $b->{memo} = 5; if ( $m > 1 ) { my ( $x, @y ) = ( 8 / $d, 3 ); return $x + @y + $b->{memo} } return $b->{memo} }
my $b = { memo => 1 };
print eval { f($b, [2, 3, 4]) } // "died", " ", eval { f($b, [1]) } // "died", " $b->{memo}\n";
print eval { g($b, 2, 2) } // "died", " $b->{memo} ", eval { g($b, 2, 0) } // "died", " $b->{memo}\n";
P
same( 'a push of a call\'s list under a local', <<'P' );
sub g ($n) { return $n->{k} }
sub f ($b, $r) { local $b->{memo} = 5; my @q = ($r); my $t = 0; while ( my $n = shift @q ) { if ( $n->{v} ) { $t += $n->{v} } else { push @q, g($n)->@* } } return $t + $b->{memo} }
my $b = { memo => 1 };
print eval { f( $b, { k => [ { v => 1 }, { v => 2 } ] } ) } // "died", " $b->{memo}\n";
P
same( 'a die at a dereference puts the local back', <<'P' );
sub f ($b, $r) { local $b->{memo} = 5; my $n = $r->{in}->@*; my %h = map { $_ => 1 } $r->{in}->@*; return $n + $b->{memo} + keys %h }
my $b = { memo => 1 };
print eval { f( $b, { in => [ 1, 2 ] } ) } // "died", " $b->{memo} ", eval { f( $b, { in => "abc" } ) } // "died", " $b->{memo}\n";
P
done_testing;
