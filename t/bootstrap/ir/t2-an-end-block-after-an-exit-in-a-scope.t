# ABOUTME: perl undoes a `local` and lets the callers' objects go before an END block runs, at an exit or a die inside.
# ABOUTME: T2 does not: where an END block could see it, the program stops by name. Where none could, it is perl's answer.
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

my $G = 'package G { sub new ($c, $n) { return bless { n => $n }, $c } sub DESTROY ($s) { print "-$s->{n} " } } ';
same 'a local over at the end' => 'our $x = 1; END { print "x$x\n" } sub f { local $x = 2; print $x } f(); print "ok$x ";';
same 'a local no END reads'    => 'our $x = 1; our $y = 1; END { print "y$y\n" } sub f { local $x = 2; exit 3 } f();';
same 'objects of its own'      => $G . 'my $t = G->new(1); { my $u = G->new(2); exit 0 } END { print "END\n" }';
same 'no END block'            => $G . 'sub f { my $h = G->new(2); g() } sub g { my $k = G->new(3); exit 3 } f();';
same 'exit in a DESTROY'       => 'package X { sub DESTROY { print "X "; exit 5 } } { my $x = bless {}, "X"; }';
same 'blessed again in it'     => 'package L { sub DESTROY ($s) { print "L " } } package K { sub DESTROY ($s) { print "K "; bless $s, "L" } } { my $k = bless {}, "K"; } print "a ";';
same 'and kept'                => 'our $kept; package L { sub DESTROY ($s) { print "L " } } package M { sub DESTROY ($s) { print "M "; bless $s, "L"; $main::kept = $s } } { my $m = bless [], "M"; } print "b "; undef $kept; print "c ";';
same 'into its own class'      => 'package N { sub DESTROY ($s) { print "N "; bless $s, "N" } } { my $n = bless [], "N"; } print "d ";';

for my $case (
    [ 'a local, exit'    => qr/inside a `local`/, 'our $x = 1; END { print "x$x\n" } sub f { local $x = 2; exit 0 } f();' ],
    [ 'a local, a die'   => qr/inside a `local`/, 'our $x = 1; END { print "x$x\n" } sub g { die "n\n" } sub f { local $x = 2; g() } f();' ],
    [ 'an element'       => qr/inside a `local`/, 'our %h = (a => 1); END { print "h$h{a}\n" } sub f { local $h{a} = 2; exit 3 } f();' ],
    [ 'callers\' objects' => qr/with objects to DESTROY/, $G . 'sub f { my $h = G->new(2); g() } sub g { my $k = G->new(3); exit 3 } END { print "END\n" } f();' ],
    [ 'and a die'        => qr/with objects to DESTROY/, $G . 'sub f { my $h = G->new(2); g() } sub g { die "no\n" } END { print "END\n" } f();' ],
    [ 'a DESTROY given late' => qr/a DESTROY given to a class as the program runs/, 'package Z { sub new ($c) { return bless {}, $c } } *Z::DESTROY = sub { print "Z " }; { my $z = Z->new; } print "end\n";' ],
) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; no warnings;\n$case->[2]\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    like( ( $r->{why} // '' ) . ( $r->{llvm}{err} // '' ), $case->[1], "$case->[0]: a named stop" );
}
done_testing;
