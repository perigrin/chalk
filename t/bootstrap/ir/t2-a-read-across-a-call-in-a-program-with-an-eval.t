# ABOUTME: A read through a reference before a call is made before it, in a program that has an eval too (where a call
# ABOUTME: ends its block).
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
class R { field $p :param; field $c :param = undef; field $n = 0; method op { $n++; push @$c, 9 if $c; "op$n" } method si { push @$c, 7 if $c; "in" } method ch { return join("|", $self->op, "p=$p", ( $c ? "code=" . join(",", @$c) : () ), $self->si) } } print R->new(p => 1)->ch, " ", R->new(p => 2, c => [1, 2])->ch, "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $r :param; method each_ { 0 } method es { push @$r, 5; $r->[1]++; $r } method g ($t) { return ref $t && $r->[0] == $t->[0] && $t->[1] && $self->each_ == 0 && $r->[1] + 1 == $self->es->[1] } method r { "@$r" } } my $o = R->new(r => [1, 2]); print $o->g([1, 0]) ? 1 : 0, $o->g([1, 1]) ? 1 : 0, $o->g([2, 1]) ? 1 : 0, $o->g(0) ? 1 : 0, $o->r, "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my $r = [1, 2]; sub mv { $r->[0]++; $r->[1] += 7; die "no\n" if $r->[0] > 6; 5 } sub f ($c) { mv(); return ($c ? "c$r->[0]" : "n") . "$r->[1]," . mv() . $r->[0] } print f(1), " ", f(0) // "", "\n"; print eval { f(1) } // "d$@", "@$r\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
class G { field $k :param; method kids { $k } method op { "x" } method p { undef } } sub walk ($r) { my %s; my @o; my @q = ($r); while (defined(my $n = shift @q)) { next unless ref $n; next if $s{ builtin::refaddr($n) }++; push @o, $n; my $op = $n->op; push @q, grep { builtin::blessed($_) } ( $n->kids->@*, ( $n->can("p") ? $n->p : () ), ( $n->can("zz") ? $n->zz : () ) ); next unless $op =~ /x/; push @q, map { $_ } $n->kids->@* } return scalar @o } my $a = G->new(k => []); print walk(G->new(k => [$a, G->new(k => [$a, 3])])), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
