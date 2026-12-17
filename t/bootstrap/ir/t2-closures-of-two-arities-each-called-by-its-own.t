# ABOUTME: closures of different arities, each kept in a variable and called through it, are each
# ABOUTME: checked only against the calls that may reach them -- not refused for another's count.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (loader-checks-a-place.t, Chalk::IR::Serialize::
# WireInvariant::check: `$gap` takes three, `$say` and `$memphi` one):
# code_call refused "a call of a code value that may be closure ..., of a
# count perl checks against its signature" for every call of another
# arity, though each is read from a variable only ever holding another.

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.36; sub f () { my $two = sub ($p, $q) { $p + $q }; my $one = sub ($x) { $two->($x, 1) }; my $k = sub ($y) { $one->($y) * 10 }; return $k->(2) + $two->(3, 4) } print f(), "\n";},
      'closures of one and two parameters, each called through its own variable' ],
    [ q{use v5.36; sub f ($l) { my %by = map { ( $_ => 1 ) } @$l; my $gap = sub ($r, $n, $w) { die "$r $n $w\n" }; my $say = sub ($id) { $by{$id} ? "y$id" : "n$id" }; my $v = sub ($id) { $say->($id) }; my @o = map { $v->($_) } qw(a b); $gap->("L1", 2, "x") if @o > 5; return "@o" } print f([qw(a)]), "\n";},
      'WireInvariant::check\'s shape: a three-parameter $gap beside one-parameter closures' ],
    # (one passed out -- `$self->_rethrow_edges(..., $gap)` -- is called there
    # through a parameter, any closure; a closure never passed out is not it)
    [ q{use v5.36; sub g ($cb) { return $cb->(1, 2, 3) } sub f () { my $three = sub ($p, $q, $r) { $p + $q + $r }; my $one = sub ($x) { $x * 10 }; my $k = sub ($y) { $one->($y) }; return g($three) + $k->(5) } print f(), "\n";},
      'a closure passed out beside one only ever called through its variable' ],
);

for my $case (@same) {
    my ($src, $name) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

# (A COPY may carry the closure anywhere: its calls stay checked -- perl dies
# "Too few arguments" here)
my $r = tap(q{use v5.36; sub f () { my $two = sub ($p, $q) { $p + $q }; my $c = $two; my $k = sub ($y) { $c->($y) }; return $k->(1) } print eval { f() } // "died", "\n";} . "\n");
is $r->{verdict}, 'REFUSED', 'a closure copied to another variable is checked against its calls'
    or diag $r->{why} // explain $r;

done_testing;
