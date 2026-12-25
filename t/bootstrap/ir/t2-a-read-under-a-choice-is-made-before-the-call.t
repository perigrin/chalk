# ABOUTME: A read through a reference under a `?:` or an `&&`, a list's items among them, is made before a call that
# ABOUTME: may change it, and only where the choice is taken.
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
    q{class R { field $code :param = undef; field $p = "x"; method op { "o" } method _s { "s" } method h { return join("|", $self->op(), "pattern=$p", "flags=$p", ( $code ? "code=" . join(",", @$code) : () ), $self->_s()); } } print R->new->h, R->new(code => [1,2])->h, "\n";
},
    q{class M { field $i :param = []; field $t :param = undef; method inputs { $i } method mem_in { undef } method consumers { undef } method operation { "Call" } method target { $t } } sub pn ($ret) { my (%seen, @all); my @q = ($ret); while (defined(my $n = shift @q)) { next unless builtin::blessed($n) && !$seen{ builtin::refaddr($n) }++; push @all, $n; push @q, grep { builtin::blessed($_) } $n->inputs->@*, ($n->can("mem_in") ? $n->mem_in : ()), ($n->consumers // [])->@*; } return @all } my $a = M->new; print scalar(my @x = pn(M->new(i => [$a, $a]))), "\n";
},
    q{my $r = {l => 5}; sub g { $r->{l} = 7; "g" } sub f ($x, $c) { return join("|", ($c ? $x->{l} : "n"), g()) } print f($r, 1), f(undef, 0), "\n";
},
    q{my $r = {l => 5}; sub g { $r->{l} = 7; "g" } sub f ($x, $c) { my $v = $c ? "<$x->{l}>" : "n"; g(); return $v } print f($r, 1), f(undef, 0), "\n";
},
    q{my $r = {l => 5}; sub g { $r->{l} = 7; "g" } sub f ($x, $c) { my $v = $c && "<$x->{l}>"; my $w = $x && $x->{l}; g(); return "$v$w" } print f($r, 1), f(undef, 0), "\n";
},
    q{my $r = {l => 5}; sub g { $r->{l} = 7; "g" } sub f ($x, $c, $d) { my $v = $c ? ($d ? "<$x->{l}>" : "m") : "n"; g(); return $v } print f($r, 1, 1), f(undef, 1, 0), f(undef, 0, 1), "\n";
},
    q{my $r = {l => 5}; sub g { $r->{l} = 7; "g" } sub f ($x, $c, $d) { my $v; if ($d) { $v = $c ? "<$x->{l}>" : "n"; } else { $v = 4; } g(); return $v } print f($r, 1, 1), f(undef, 1, 0), f(undef, 0, 1), "\n";
},
    q{class M { field $i :param = [1,2]; method inputs { $i } method grow { push $i->@*, 9; $i->[0] = 5; 4 } } sub pn ($n) { my @q; push @q, grep { $_ } $n->inputs->@*, $n->grow, ($n->grow // 0); return "@q" } print pn(M->new), "\n";
},
    q{class M { field $i :param = [1,2]; method inputs { $i } method grow { push $i->@*, 9; $i->[0] = 5; 4 } method push { push $i->@*, 9; 4 } } sub pn ($n) { my @q; push @q, $n->inputs->@*, $n->push; return "@q" } print pn(M->new), "\n";
},
    q{class M { field $i :param = [1,2]; method inputs { $i } method grow { push $i->@*, 9; $i->[0] = 5; 4 } method push { push $i->@*, 9; 4 } } sub pn ($n) { my @q; for my $x ($n->inputs->@*, $n->push) { push @q, $x } return "@q" } print pn(M->new), "\n";
},
    q{class M { field $i :param = [1,2]; method inputs { $i } method grow { push $i->@*, 9; $i->[0] = 5; 4 } method push { push $i->@*, 9; 4 } } sub pn ($n) { my @q = map { $_ + 1 } $n->inputs->@*, $n->push; return "@q" } print pn(M->new), "\n";
},
    q{class M { field $i :param = [1,2]; method inputs { $i } method push { push $i->@*, 9; 4 } method set { $i->[0] = 8; $i = [7]; 3 } } sub pn ($n, $c) { my @q; for my $x (($c ? $n->inputs->@* : ()), $n->push) { push @q, $x } return "@q" } print pn(M->new, 1), pn(M->new, 0), "\n";
},
    q{class M { field $i :param = [1,2]; method inputs { $i } method push { push $i->@*, 9; 4 } method set { $i->[0] = 8; $i = [7]; 3 } } sub pn ($n, $c) { my @q = grep { $_ } ($c ? $n->inputs->@* : 6), $n->set; return "@q" } print pn(M->new, 1), pn(M->new, 0), "\n";
},
    q{class M { field $i :param = [1,2]; method inputs { $i } method push { push $i->@*, 9; 4 } method set { $i->[0] = 8; $i = [7]; 3 } } sub pn ($n, $r) { my $i = $n->inputs; return join(",", ($r ? $r->{a} : $i->[1]), $n->set, $i->[0]) } print pn(M->new, {a => 3}), pn(M->new, undef), "\n";
},
    q{class R { field @k; method add ($k) { push @k, $k; $self } method kids { \@k } method ex { @k ? undef : 7 } method walk ($cb, %o) { my $rev = $o{reverse}; my @st = ($self); while (@st) { my $n = pop @st; my $f = $n->ex(); if (defined $f) { my $r = $cb->($n); return $r if defined $r; next } my @kids = $n->kids()->@*; @kids = reverse @kids unless $rev; push @st, @kids } return undef } } print R->new->add(R->new)->add(R->new)->walk(sub ($n) { $n->ex }), "\n";
},
    q{class R { field @k; method add ($k) { push @k, $k; $self } method kids { [@k] } method ex { @k ? undef : 7 } method walk ($cb, %o) { my $rev = $o{reverse}; my @st = ($self); while (@st) { my $n = pop @st; my $f = $n->ex(); if (defined $f) { my $r = $cb->($n); return $r if defined $r; next } my @kids = $n->kids()->@*; @kids = reverse @kids unless $rev; push @st, @kids } return undef } } print R->new->add(R->new)->add(R->new)->walk(sub ($n) { $n->ex }), "\n";
},
    q{sub kids ($n) { $n->{k} } sub walk ($t, $rev) { my @o; my @st = ($t); while (@st) { my $n = pop @st; push @o, $n->{v}; my @kids = kids($n)->@*; @kids = reverse @kids unless $rev; push @st, @kids } return "@o" } print walk({v => 1, k => [{v => 2, k => []}, {v => 3, k => []}]}, $_), "\n" for 0, 1;
},
    q{class T { field $v :param; field $k :param = []; method v { $v } method k { $k } } sub walk ($t, $rev) { my @o; my @st = ($t); while (@st) { my $n = pop @st; push @o, $n->v; my @kids = $n->k->@*; @kids = reverse @kids unless $rev; push @st, @kids } return "@o" } print walk(T->new(v => 1, k => [T->new(v => 2), T->new(v => 3)]), $_), "\n" for 0, 1;
},
    q{class T { field $op :param; field $in :param = []; field $c :param = undef; method operation { $op } method inputs { $in } method const_type { $c } method each { 0 } } sub al ($s) { my $t = $s->inputs->[0]; my $g = ref($t) && $t->operation eq "TernaryExpr" && ref($t->inputs->[2]) && $t->inputs->[2]->operation eq "Constant" && ($t->inputs->[2]->const_type // "") eq "undef"; my $r = $g ? $t->inputs->[1] : $t; return undef unless ref($r) && $r->operation eq "Ref" && !$r->each; return $r->operation } my $u = T->new(op => "Constant", c => "undef"); my $f = T->new(op => "Ref"); print al(T->new(op => "D", in => [$f])), al(T->new(op => "D", in => [T->new(op => "TernaryExpr", in => [1, $f, $u])])), al(T->new(op => "D", in => [$u])) // "u", "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
