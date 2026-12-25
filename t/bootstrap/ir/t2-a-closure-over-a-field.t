# ABOUTME: A closure made in a method reads and writes the object's fields: the method's object, whoever calls it.
# ABOUTME: It captures its own variables beside them.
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
    q{use v5.42; use experimental "class"; no warnings;
class C { field $n :param = 1; field @l = (3, 4); field %h; method inc { return sub ($by = 1) { $n += $by; push @l, $n; $h{$n} = 1; $n } } method n { $n } method all ($f) { return join ",", map { $f->($_) } @l } method dbl { return $self->all(sub ($x) { $x * $n }) } method show { "@l|" . join ",", sort keys %h } }
my ($a, $b) = (C->new, C->new(n => 10)); my ($i, $j) = ($a->inc, $b->inc); $i->(); $i->(5); $j->(2); print $a->n, " ", $b->n, " ", $a->dbl, " ", $b->dbl, " ", $a->show, " ", $b->show, "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
class C { field $n = 1; method nest { return sub { my $k = 2; return sub { $n += $k; $k++; $n } } } method two { my $s = 0; my $f = sub ($x) { $s += $x * $n; $s }; my $g = sub { $f->(3) + $f->(4) }; return $g->() . "/$s" } method set ($v) { $n = $v; $self } method cmp { my @r = sort { $a <=> $b } map { $_ * $n } 3, 1, 2; my $p = sub { @r }; return join ",", $p->() } }
my $o = C->new; my $m = $o->nest->(); print $m->(), $m->(), " "; $o->set(5); print $m->(), " ", $o->two, " ", $o->set(2)->cmp, "\n"; my $h = $o->nest; undef $o; print $h->()->(), "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
class C { field $d = 0; method run ($f) { my $r = eval { $f->(1); 1 }; return $r ? "ok$d" : "d$d$@" } method go { my @f = map { my $k = $_; sub ($x) { $d += $k * $x; die "stop\n" if $d > 4; $d } } 1 .. 3; return join " ", map { $self->run($_) } @f } }
print C->new->go, "\n"; my $w = C->new; print $w->go, "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
