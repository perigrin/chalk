# ABOUTME: `if (A) { 1 } elsif (B) { 2 } else { die }` is the value of the arm taken, made on that arm's way alone; and a
# ABOUTME: value the graph wants where some way does not pass it is refused by name, never made again there.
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
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.t');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}
my $g = 'use v5.42; sub g ($x) { print "g$x "; $x } ';
for my $src (
    q{sub f ($t) { if ( $t eq "a" ) { g(1) } elsif ( $t eq "b" ) { g(2) } else { die "no $t\n" } } f("a"); f("b"); print "\n"; my $v = f("b"); print "$v\n";},
    q{sub f ($t) { if ( $t == 1 ) { "a" } elsif ( $t == 2 ) { my $z = g(6); $z } elsif ( $t == 3 ) { "c" } else { die "no\n" } } print f(1), f(2), f(3), "\n"; eval { f(4) }; print $@;},
    q{sub f ($t) { if ( $t == 1 ) { if ( $t > 5 ) { die "x\n" } else { g(7) } } else { g(3) } } print f(1), f(3), "\n";},
    q{sub f ($t) { my @v = $t == 1 ? g(1) : $t == 2 ? ( g(2), 9 ) : die "no\n"; "v@v" } print f(1), f(2), "\n";},
    q{sub f ($t) { if ( $t eq "a" ) { g(1) } elsif ( $t eq "b" ) { for my $i ( 1, 2 ) { g($i) } } else { die "no $t\n" } } f("a"); f("b"); print "\n";},
) {
    my $r = tap( $g . $src );
    is $r->{verdict}, 'SAME', $src or diag $r->{why};
}

done_testing;
