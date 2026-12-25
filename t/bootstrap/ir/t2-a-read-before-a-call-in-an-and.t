# ABOUTME: `$c && f($c->m->[0]) == f($r->m->[0])`: an element read before a call in a branch is made before it, and one only
# ABOUTME: another arm reads is not taken as read there.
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
class R { field $i :param = []; method inputs { $i } } my $x = R->new; my $r = R->new(i => [$x, 5]); sub g ($c, $r) { return refaddr($c->inputs->[0]) == refaddr($r->inputs->[0]) ? 1 : 0 } print g(R->new(i => [$x]), $r), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; method inputs { $i } } my $x = R->new; my $r = R->new(i => [$x, 5]); sub g ($c, $r) { return $c && refaddr($c->inputs->[0]) == refaddr($r->inputs->[0]) ? 1 : 0 } print g(R->new(i => [$x]), $r), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; method inputs { $i } } my $x = R->new; my $r = R->new(i => [$x, 5]); sub g ($c, $r) { return blessed($c->inputs->[0]) && blessed($r->inputs->[0]) ? 1 : 0 } print g(R->new(i => [$x]), $r), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $i :param = []; method inputs { $i } } my $x = R->new; my $r = R->new(i => [$x, 5]); sub g ($c, $r) { return blessed($c->inputs->[0]) && blessed($c->inputs->[1]) && refaddr($c->inputs->[0]) == 5 ? 1 : 0 } print g(R->new(i => [$x]), $r), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class R { field $c :param = undef; field $i :param = []; method inputs { $i } method op { $c } } sub g ($t, $r) { return 0 unless $t->op eq "T"; my ($c, $then) = $t->inputs->@*; return blessed($then) && refaddr($then) == refaddr($r) && blessed($c) && blessed($c->inputs->[0]) && blessed($c->inputs->[1]) && refaddr($c->inputs->[0]) == refaddr($r->inputs->[0]) && refaddr($c->inputs->[1]) == refaddr($r->inputs->[1]) ? 1 : 0 } my $x = R->new; my $r = R->new(i => [$x, $x]); print g(R->new(c => "T", i => [ R->new(i => [$x, $x]), $r ]), $r), g(R->new(c => "T", i => [ R->new(i => [$x, $r]), $r ]), $r), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
my @o; sub ins (@i) { push @o, scalar(@i); $#o } sub e ($n) { my $t = $n->{t}; if ($t eq "seq") { e($_) for $n->{items}->@*; return } if ($t eq "set") { ins("set", $n); return } if ($t eq "rlit") { ins("rlit", $n->{k}); return } } e({ t => "seq", items => [ { t => "rlit", k => 5 }, { t => "set" } ] }); print "@o\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
my @o; sub ins (@i) { push @o, scalar(@i); $#o } sub e ($n) { my $t = $n->{t}; if ($t eq "seq") { e($_) for $n->{items}->@*; return } if ($t eq "rlit") { ins("rlit", $n->{k}); return } } e({ t => "seq", items => [ { t => "rlit", k => 5 }, { t => "set" } ] }); print "@o\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub up ($h) { $h->{a}++; 10 } sub f ($h, $c) { my $x = 0; if ($c) { $x = $h->{a} + up($h) + $h->{a} } else { $x = up($h) + ($h->{a} // 0) } return $x } my $h = { a => 1 }; print f($h, 1), " ", f($h, 0), " ", f($h, 1), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub up ($h) { $h->{a}++; 10 } sub f ($h, $c) { return $c && ($h->{a} ? $h->{b} : 7) + up($h) + $h->{a} } my $h = { b => 3 }; print f($h, 1), " ", f($h, 0), " ", f($h, 1), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class G { field %state; field $o = ""; ADJUST { $state{prog} = [] } method ins (@i) { push $state{prog}->@*, [@i]; return $state{prog}->$#* } method here { scalar $state{prog}->@* } method o { join " ", map { join(":", map { $_ // "u" } $_->@*) } $state{prog}->@* } method emit ($n) { my $t = $n->{t}; if ($t eq "q") { my ($min, $max, $gr, $body) = $n->@{qw(min max gr body)}; $self->emit($body) for 1 .. $min; if (!defined $max) { my $e = $body->{e}; my $m = $e ? $state{ns}++ : undef; my $L = $self->ins("split", undef, undef); my $B = $self->here; $self->ins("save", $m) if $e; $self->emit($body); $self->ins("check", $m) if $e; $self->ins("jmp", $L); my $E = $self->here; $state{prog}[$L]->@[1, 2] = $gr ? ($B, $E) : ($E, $B); return } my @s; for (1 .. $max - $min) { push @s, $self->ins("split", undef, undef); $state{prog}[$s[-1]][1] = $self->here; $self->emit($body) } my $E = $self->here; for my $sp (@s) { my $B = $state{prog}[$sp][1]; $state{prog}[$sp]->@[1, 2] = $gr ? ($B, $E) : ($E, $B) } return } $self->ins($t); return } } for my $c ([1, undef, 1, 0], [0, 2, 0, 0], [0, undef, 0, 1]) { my $g = G->new; $g->emit({ t => "q", min => $c->[0], max => $c->[1], gr => $c->[2], body => { t => "x", e => $c->[3] } }); print $g->o, "\n" }
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
