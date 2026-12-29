# ABOUTME: A method call may run a class's constructor (its field initialisers, its ADJUST) or a sub a glob gives a
# ABOUTME: package: a caller does not borrow across it, whatever another package's method of that name does.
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

same( 'a constructor whose ADJUST ends the value', <<'P' );
use v5.42; use feature "class"; no warnings; my $p = "ab"; our @log = ($p . "one");
package A { sub new { return 1 } }
class K { ADJUST { shift @main::log; push @main::log, $p . "new"; } }
sub f ($s) { return ref(K->new) . $s }
sub g { return f($log[0]) }
print g(), "\n";
P
same( '... with a parameter field', <<'P' );
use v5.42; use feature "class"; no warnings; my $p = "ab"; sub mk ($n) { return $p . $n . "xy" }
our %h = (k => mk(1)); package A { sub new ($c) { return 1 } } class Bx { field $x; ADJUST { $x = 1; %main::h = (); $main::z = [ map { "zz$_" } 1 .. 9 ]; } method x { return $x } } sub f ($c, $r) { my $v = $r->{k}; my $o = $c->new; return $v . ref($o) } print f("Bx", \%main::h), f("A", { k => 5 }), "\n";
P
same( '... beside a new of its own', <<'P' );
use v5.42; use feature "class"; no warnings; my $p = "ab"; our @log = ($p . "one"); package A { sub new { return 1 } } class K { field $n :param; ADJUST { shift @main::log; push @main::log, $p . "new$n"; } method n { return $n } } sub f ($c, $s) { return $s . $c->new(n => 3)->n . $s } sub g ($c) { return f($c, $log[0]) } A->new; print g("K"), " @log\n";
P
same( 'a field initialiser that ends it', <<'P' );
use v5.42; use feature "class"; no warnings; my $p = "ab"; sub mk ($n) { return $p . $n . "xy" }
our @h = (mk(1), mk(2)); package A { sub new ($c) { return 1 } } class Bx { field $x = main::clr(); method x { return $x } } sub clr { @h = (); return 5 } sub f ($c, $r) { my $v = $r->[0]; my $o = $c->new; return $v . $o->x } print A->new, f("Bx", \@h), "\n";
P
same( '... of the only element', <<'P' );
use v5.42; use feature "class"; no warnings;
our @h = ("ab" . "" . "cd");
package A { sub new { return 1 } }
class K { field $x = main::clr(); }
sub clr { @h = (); return 5 }
sub f ($c) { my $v = $h[0]; my $o = $c->new; return $v . "!" }
A->new; print f("K"), "\n";
P
same( 'a sub given by a glob', <<'P' );
use v5.42; no warnings; my $p = "ab"; our @log = ($p . "one");
package A { sub v { return 0 } }
sub loud { shift @log; push @log, $p . "two"; return 1 }
package Bx { *Bx::v = \&main::loud; }
sub f ($o) { my $v = $log[0]; return $o->v . $v }
print f("Bx"), "\n";
P
same( '... called on an object', <<'P' );
use v5.42; no warnings; my $p = "ab"; sub mk ($n) { return $p . $n . "xy" } package A { sub new ($c) { return bless {}, $c } sub v ($s) { return 0 } } package Bx { sub new ($c) { return bless {}, $c } *Bx::v = \&main::loud; } our %h = (k => mk(1)); sub loud { %h = (); our $z = [ map { "zz$_" } 1 .. 9 ]; return 1 } sub f ($o, $r) { my $v = $r->{k}; my $n = $o->v; return $v . $n } print f(Bx->new, \%h), f(A->new, { k => 1 }), "\n";
P
same( 'an anonymous sub given by a glob', <<'P' );
use v5.42; no warnings; my $p = "ab"; sub mk ($n) { return $p . $n . "xy" } package A { sub new ($c) { return bless {}, $c } sub v ($s) { return 0 } } package Bx { sub new ($c) { return bless {}, $c } } { no strict "refs"; *{"Bx::v"} = sub { %main::h = (); $main::z = [ map { "zz$_" } 1 .. 9 ]; return 1 }; } our %h = (k => mk(1)); sub f ($o, $r) { my $v = $r->{k}; my $n = $o->v; return $v . $n } print f(Bx->new, \%main::h), f(A->new, { k => 1 }), "\n";
P
done_testing;
