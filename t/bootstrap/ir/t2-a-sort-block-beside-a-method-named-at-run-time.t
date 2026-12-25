# ABOUTME: `sort { $a->id cmp $b->id }` in a program that also calls `$obj->$name($v)`: a sort block has no name, so
# ABOUTME: no such call reaches it, and it takes no arguments.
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
    q{use v5.42; use experimental 'class'; no warnings;
package P { sub new { bless {}, shift } sub bump { $_[1] .= "!"; 1 } } my $m = @ARGV ? "x" : "bump"; my $v = "a"; P->new->$m($v); class N { field $i :param; method id () { $i } } my @n = map { N->new(i => $_) } qw(c a b); print join(",", map { $_->id } sort { $a->id cmp $b->id } @n), " $v\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class N { field $i :param; method id { $i } } class G { field @n; method add ($x) { push @n, $x; $self } method s { my %m = map { $_->id => $_ } @n; my @o; for my $r (sort { $a->id() cmp $b->id() } values %m) { push @o, $r->id } return "@o" } } my $g = G->new; $g->add(N->new(i => $_)) for qw(b c a); print $g->s, "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
