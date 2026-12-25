# ABOUTME: `my @i = $c->op ? $r->m->@* : $s`, a branch one way of which is a list: its items, wherever a list is taken
# ABOUTME: (an array, a push, a foreach, arguments, a list assign, a literal, join, map, print), and one value of the other.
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
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; field $o :param = ""; method inputs { $i } method op { $o } } sub f ($n) { my $lit = sub ($x) { blessed($x) && $x->op eq "A" }; my $t = 0; for my $a ($n->inputs->@*) { my @i = $lit->($a) ? $a->inputs->@* : ($a); $t += @i; return "no" if grep { !blessed($_) } @i } return $t } my @r = map { R->new } 1 .. 3; print f(R->new(i => [ R->new(o => "A", i => [@r]), $r[0] ])), f(R->new(i => [5])), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; field $o :param = ""; method inputs { $i } method op { $o } } my @z = (1, 2, 3); my $r = R->new(i => \@z); sub f ($c, $r, $s) { my @i = $c->op ? $r->inputs->@* : $s; return "@i" } print f(R->new(o => 1), $r, 5), f(R->new, $r, 5), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; field $o :param = ""; method inputs { $i } method op { $o } } my @z = (1, 2, 3); my $r = R->new(i => \@z); sub f ($c, $r, $s) { my @i = $c->op ? $r->inputs->@* : $s; push @i, "p"; return "@i" } print f(R->new(o => 1), $r, 5), f(R->new, $r, 5), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; field $o :param = ""; method inputs { $i } method op { $o } } my @z = (1, 2, 3); my $r = R->new(i => \@z); sub f ($c, $r, $s) { my @i = $c->op ? $r->inputs->@* : $s; $_ .= "x" for @i; return "@i" } print f(R->new(o => 1), $r, 5), f(R->new, $r, 5), "@z\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; field $o :param = ""; method inputs { $i } method op { $o } } my @z = (1, 2, 3); my $r = R->new(i => \@z); sub f ($c, $r, $s) { my @i = ($c->op ? $r->inputs->@* : $s, 1); $_ .= "x" for @i; return "@i" } print f(R->new(o => 1), $r, 5), f(R->new, $r, 5), "@z\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; field $o :param = ""; method inputs { $i } method op { $o } } sub f ($c, $r, $s) { my @i = $c->op ? $r->inputs->@* : $s; $_ .= "x" for @i; push @i, "p"; return scalar(@i) . "@i" } my @z = (1, 2); my $r = R->new(i => \@z); my $s = "s"; print f(R->new(o => 1), $r, $s), f(R->new, $r, $s), "@z$s\n"; sub g ($c, $r) { my @i = $c->op eq "a" ? $r->inputs->@* : $c->op eq "b" ? ($c->op, 7) : (); my $n = @i; $r->inputs->[0] = 9; return "$n@i;" } print g(R->new(o => $_), $r) for qw(a b c); print "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; field $o :param = ""; method inputs { $i } method op { $o } } sub f ($c, $r) { my $t = ""; for my $x (0 .. 2) { my @i = $c->[$x]->op ? $r->inputs->@* : $c->[$x]->op . "e"; $t .= "[@i]"; push @i, $x; $t .= @i; push $r->inputs->@*, $x } return $t } print f([ R->new, R->new(o => 1), R->new(o => 1) ], R->new(i => [5])), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { return $_[0] } sub l { return $_[0] } my $r = [1, 2]; my $s = 5; sub f ($c) { my @o; push @o, t($c) ? l($r)->@* : $s; return "@o" } print f(1), f(0), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { return $_[0] } sub l { return $_[0] } my $r = [1, 2]; my $s = 5; sub f ($c) { my $o = ""; for my $x (t($c) ? l($r)->@* : $s) { $o .= "[$x]" } return $o } print f(1), f(0), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { return $_[0] } sub l { return $_[0] } my $r = [1, 2]; my $s = 5; sub j { return join ",", @_ } sub f ($c) { return "" . j(t($c) ? l($r)->@* : $s) } print f(1), f(0), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { return $_[0] } sub l { return $_[0] } my $r = [1, 2]; my $s = 5; sub f ($c) { my ($x, $y) = t($c) ? l($r)->@* : $s; return "$x-$y" } print f(1), f(0), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { return $_[0] } sub l { return $_[0] } my $r = [1, 2]; my $s = 5; sub f ($c) { my $a = [t($c) ? l($r)->@* : $s]; my %h = (t($c) ? l($r)->@* : $s, 9); return @$a . join ",", map { "$_=" . ($h{$_} // "u") } sort keys %h } print f(1), f(0), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { return $_[0] } sub l { return $_[0] } my $r = [1, 2]; my $s = 5; sub f ($c) { return join("+", t($c) ? l($r)->@* : $s) . join "", map { $_ * 2 } t($c) ? l($r)->@* : $s } print f(1), f(0), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { return $_[0] } sub l { return $_[0] } my $r = [1, 2]; my $s = 5; sub f ($c) { my $n = t($c) ? l($r)->@* : $s; my $m = (t($c) ? l($r)->@* : $s) + 1; return "$n$m" } print f(1), f(0), "\n"; print t(1) ? l($r)->@* : $s, "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { return $_[0] } sub l { return $_[0] } my $r = [1, 2]; my $s = 5; my @g = (7, 8, 9); sub f ($c) { my @i = t($c) ? @g : l($s); my @k = t($c) ? l($s) : (4, 3); my @q = t($c) ? sort(l($r)->@*) : $s; return "@i|@k|@q;" } print f(1), f(0), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
