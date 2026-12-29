# ABOUTME: A method of a class called on the class itself (`P->m`), or by its full name on something else, dies as
# ABOUTME: perl says: `Cannot invoke method "m" on a non-instance`. T2 ran the body with no object.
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

my $p = 'use v5.42; use experimental "class"; class P { field $x = 1; method m { $x } method k { 1 } method a ($n) { $x + $n } } class C :isa(P) { method q { $self->m } } class Q { method q { 1 } } ';
same 'a class by name'          => $p . 'my $r = eval { P->k; 1 }; print $r ? "ok\n" : "died: $@";';
same 'a class in a variable'    => $p . 'my $c = "P"; my $r = eval { $c->m; 1 }; print $r ? "ok\n" : "died: $@";';
same 'by its full name, a string' => $p . 'my $r = eval { P::m("P"); 1 }; print $r ? "ok\n" : "died: $@";';
same 'by its full name, undef'  => $p . 'my $r = eval { P::m(undef); 1 }; print $r ? "ok\n" : "died: $@";';
same 'by its full name, an array' => $p . 'my $r = eval { P::m([]); 1 }; print $r ? "ok\n" : "died: $@";';
same 'an object of another class' => $p . 'my $r = eval { P::m(Q->new); 1 }; print $r ? "ok\n" : "died: $@";';
same 'its own object'           => $p . 'print P::m(P->new), P->new->m, "\n";';
same 'an object of a class below' => $p . 'print P::m(C->new), C->new->q, "\n";';
same 'an inherited method, on the class' => $p . 'my $r = eval { C->m; 1 }; print $r ? "ok\n" : "died: $@";';
same 'a method named at run time' => $p . 'my $n = "m"; my $r = eval { P->$n; 1 }; print $r ? "ok\n" : "died: $@"; print P->new->$n, "\n";';
same 'outside an eval'          => $p . 'print "a\n"; P->m; print "b\n";';
same 'with a signature, an object' => $p . 'print P->new->a(2), "\n";';
same 'after its arguments'      => $p . 'sub f { print "f\n"; 2 } my $r = eval { P->k(f()); 1 }; print $r ? "ok\n" : "died\n";';
same 'by its full name, undef, outside an eval' => $p . 'print "a\n"; P::m(undef); print "b\n";';

# (perl's line is the method's own, which the wire does not say)
{
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$p" . 'my $r = eval { P->a(2); 1 }; print $r ? "ok\n" : "died\n";' . "\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    like( "$r->{why}$r->{llvm}{err}", qr/a method of a class called on no instance/, 'with a signature, the class: stopped by name' );
}
done_testing;
