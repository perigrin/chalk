# ABOUTME: A way out of a sub (its locals put back, its objects gone, when a call in it dies) is that sub's own:
# ABOUTME: its calls were taken for the main program's, and `print $o->n, $o->n` printed ARRAY(0x...).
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

my $G = 'package G { sub new ($c, $n) { return bless [$n], $c } sub n ($s) { return $s->[0] } sub two ($s) { return ( $s->[0], 7 ) } ';
same 'two methods, a local, an eval'   => $G . '} sub f ($o) { local $_ = 1; print $o->n, "-", $o->n, "\n" } eval { f( G->new(1) ); 1 } or print "died";';
same 'two methods, an object going'    => $G . 'sub DESTROY ($s) { print "-$s->[0] " } } sub f ($x) { print $x->n, "-", $x->n, " " } f( G->new(1) ); print "end\n";';
same 'say, and a list each'            => $G . 'sub DESTROY ($s) { print "-$s->[0] " } } sub f ($x) { say $x->two, "-", $x->two, "-", $x->n } f( G->new(1) ); print "end\n";';
same 'to STDOUT by name'               => $G . 'sub DESTROY ($s) { print "-$s->[0] " } } sub f ($x) { print STDOUT $x->n, $x->two, "\n" } f( G->new(1) );';
same 'the first of them dies'          => $G . 'sub no ($s) { die "no\n" } sub DESTROY ($s) { print "-$s->[0] " } } sub f ($x) { print $x->n, $x->no, $x->n } eval { f( G->new(1) ); 1 } or print "caught $@";';
done_testing;
