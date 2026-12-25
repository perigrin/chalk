# ABOUTME: A closure in a closure, and one over a file's variables: one variable for all that name it, and each closure
# ABOUTME: its own body, two on one line too.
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
class S { field %st; method run ($f, @a) { $f->(@a); return } method pop_ { my $r = $st{n}++; return $r } method set ($k, $v) { $st{$k} = $v } method bt { $self->run(sub { my $v = $self->pop_; my $c = $self->pop_; $self->set(c => $c); $self->run(sub { $self->set(pc => $c); $self->set(pos => $v) }, 1); $self->run(sub { $self->run(sub ($j) { $self->set("k$j" => $v) }, 7) }); delete $st{c} }) } method show { join ",", map { "$_$st{$_}" } sort keys %st } } my $s = S->new; $s->bt; $s->bt; print $s->show, "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub w ($c, $b) { while ($c->()) { $b->() } } my %s = (n => 0); w(sub { $s{n} < 3 }, sub { my $v = $s{n}++; my $d = $v * 2; my $f = sub { $s{"k$v"} = $d; $d++ }; $f->(); $f->(); $s{l} .= $d }); print join(",", map { "$_$s{$_}" } sort keys %s), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub mk ($n) { my @l = ($n); return sub { return sub { $n++; push @l, $n; "$n@l" } } } my $a = mk(1); my ($p, $q) = ($a->(), $a->()); $p->(); print $q->(), "|", mk(5)->()->(), "|", $p->(), "\n"; my $x = 1; my $o = sub { my $i = sub { my $j = sub { $x *= 3 }; $j->(); $x }; $i->() . $x }; print $o->(), $x, "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub mk ($n) { my @l = ($n); my %h = (a => $n); return sub { return sub { $n++; push @l, $n; $h{$n} = 1; "$n@l" . join "", sort keys %h } } } my $a = mk(1); my ($p, $q) = ($a->(), $a->()); $p->(); print $q->(), "|", mk(5)->()->(), "|", $p->(), "\n"; sub mm ($n) { my @l = ($n); my $o = sub { push @l, "o"; my $i = sub { push @l, "i"; $n++ }; return $i }; my $i = $o->(); $i->(); $o->(); $i->(); "@l$n" } print mm(1), mm(2), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my $C = qr/\Ac\z/; my $n = 7; sub f ($x) { my $g; $g = sub ($k) { return $k =~ $C ? 2 : length $k > 1 ? $g->(chop $k) : $n }; return $g->($x) } print f("a"), f("c"), f("dc"), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my $t = 1; my @l = (1); my %h = (k => 2); sub f ($x) { my $g = sub ($k) { $t += $k; push @l, $k; $h{$k} = 1; return $t }; $g->($x); $g->($x + 1); return $t } print f(2), $t, "@l", scalar(keys %h); $t = 10; print f(1), "\n"; sub m2 { my $i = sub { my $j = sub { return ++$t }; $j->() + $j->() }; $i->() } print m2(), $t, "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my $t = 1; sub m2 { my $i = sub { my $j = sub { return ++$t }; $j->() + $j->() }; $i->() } print m2(), $t, "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub m2 { my $t = 1; my $i = sub { my $j = sub { return ++$t }; $j->() + $j->() }; $i->() . $t } print m2(), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub m1 ($t) { my $i = sub { my $j = sub { return $t . "a" }; $j->() }; $i->() } sub m2 ($t) { my $i = sub { my $j = sub { return $t . "b" }; $j->() }; $i->() } print m1(1), m2(2), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub m1 ($t) { my $f = sub { my $j = sub { return $t . "a" }; my $k = $j; $k->() }; my $g = sub { my $j = sub { return $t . "b" }; my $k = $j; $k->() }; $f->() . $g->() } print m1(1), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub m1 { my $i = sub { my $j = sub { return "a" }; $j->() }; $i->() } sub m2 { my $i = sub { my $j = sub { return "b" }; $j->() }; $i->() } print m1(), m2(), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
