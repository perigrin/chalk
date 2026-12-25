# ABOUTME: `$h{a}{b} = 1`, `push $h{a}->@*, 1`, `$r->@* = LIST`, `$h{a}->%* = LIST`: into the container the element holds,
# ABOUTME: made where it is undef; the assign's value by its caller's context.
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
sub cp (@p) { my @q = $p[0]{passed}->@*; my $n = @q; for my $q (@p) { my $i = 0; $i++ while $i < $n && $i < $q->{passed}->@* && builtin::refaddr($q->{passed}[$i]) == builtin::refaddr($q[$i]); $n = $i } return [ @q[0 .. $n - 1] ] } my ($a, $b, $c) = ([1], [2], [3]); print scalar cp({ passed => [$a, $b, $c] }, { passed => [$a, $b] }, { passed => [$a, $b, $c] })->@*, "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my %F = (s => { f => { c => "cf", r => "int", args => ["int", "str"] }, g => { r => "str", args => [] } }); my %T = (int => { ll => "i64", k => 1 }, str => { ll => "i8*" }); sub sig ($n) { my $s = $F{s}{$n} or return undef; return { c => $s->{c} // $n, $T{ $s->{r} }->%*, args => [ map { $T{$_}{ll} } $s->{args}->@* ] } } for my $n (qw(f g h)) { my $s = sig($n); print $s ? join(",", (map { "$_=" . (ref $s->{$_} ? "@{$s->{$_}}" : $s->{$_}) } sort keys %$s)) : "u", "\n" }
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
class G { field %st; field $n = 0; method node ($k) { $n++; "$k$n" } method if_ ($c, $then, $else = undef) { my $I = $self->node("If$c"); my %before = $st{var}->%*; my @end; for my $arm ([0, $then], [1, $else]) { $st{var} = {%before}; my $pj = $st{ctl} = $self->node("P$arm->[0]"); $arm->[1]->() if $arm->[1]; push @end, [$pj, $st{ctl}, { $st{var}->%* }] } return join ";", map { my $e = $_; "$e->[0],$e->[1]," . join "", map { "$_$e->[2]{$_}" } sort keys $e->[2]->%* } @end } method set ($k, $v) { $st{var}{$k} = $v } } my $g = G->new; $g->set(a => 1); print $g->if_("c", sub { $g->set(b => 2) }, sub { $g->set(a => 3) }), "|", $g->if_("d", sub { $g->set(q => 2) }), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($c, $n) { $c->@* = grep { $_ != $n } $c->@*; } my $a1 = [1, 2, 3, 2]; f($a1, 2); print "$a1->@*\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
use feature "class"; class C { field $c :param = []; field $h = {}; field @l; method r ($n) { $c->@* = grep { $_ != $n } $c->@* } method k ($n) { my $x = $n + 1; $c->@* = map { $_ * $x } $c->@*; return scalar $c->@* } method s () { "$c->@*" } method h (@p) { $h->%* = (@p, z => 1); return join ",", map { "$_$h->{$_}" } sort keys $h->%* } } package main; my $o = C->new(c => [1, 2, 3, 2]); $o->r(2); print $o->s, "|", $o->k(2), "|", $o->s, "|", $o->h(a => 1), $o->h(b => 2), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($c) { $c->@* = (1, 2); return } my $a1 = [5]; f($a1); my $u; $u->@* = (3, 4); my $h = {}; $h->%* = (a => 1); my %x = (k => []); $x{k}->@* = (7, 8); $x{n}->@* = (9); print "$a1->@* $u->@* $h->{a} $x{k}->@* $x{n}->@*\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($r, @l) { return $r->@* = @l } sub h ($r, @l) { $r->%* = @l } my $x = [9]; my $n = f($x, 5, 6, 7); my @l = f($x, 1, 2); my $y = { z => 1 }; my $m = h($y, a => 1, b => 2, a => 3); my %k = h($y, c => 4); print "$n @l $m ", join(",", %k), " $x->@* ", join(",", $y->%*), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my $u; $u->@* = (3, 4); print "$u->@*\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my %x = (k => []); $x{k}->@* = (7, 8); $x{n}->@* = (9); print "$x{k}->@* $x{n}->@*\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my $u = []; my $h = {}; $u->@* = (3, 4); $h->%* = (a => 1); print "$u->@* $h->{a}\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
