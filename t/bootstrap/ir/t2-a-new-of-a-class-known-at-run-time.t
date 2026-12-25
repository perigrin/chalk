# ABOUTME: `$class->new(...)` where the class is known only when it runs: that class's constructor.
# ABOUTME: (Its name from a list, a choice, a parameter.)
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
class A { field $x :param = 0; method v { "A$x" } } class B2 :isa(A) { field $y :param; method v { "B$y" } } sub mk ($c, %a) { my $class = "$c"; return $class->new(%a) } print mk("A", x => 3)->v, mk("B2", y => 4)->v, mk("A")->v; print eval { mk("Nope"); 1 } ? "ok" : $@; print eval { mk("A", z => 1); 1 } ? "ok" : $@;
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
class A { field $x :param = 0; method v { "A$x" } } class C2 :isa(A) { } package P { sub new ($c, @a) { bless [@a], $c } sub v ($s) { "P@$s" } } my $m = "new"; print A->$m(x => 2)->v; my $f = A->can("new"); print $f ? "can" : "no"; print P->can("new") ? "can" : "no"; for my $c (qw(A C2 P)) { print $c->new(x => 5)->v } my $o = A->new; print eval { $o->new; 1 } ? "ok" : $@;
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
