# ABOUTME: A method with a slurpy hash or an optional parameter (`method node ($op, %a)`, `method set ($k, $v, $as =
# ABOUTME: 'Int')`), as a sub has; a hash parameter handed on as a list; the counts perl dies at.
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
    q{sub f ($x, %h) { print join(",", $x, map { "$_$h{$_}" } sort keys %h), "\n" } f(1); f(2, a => 1, b => 2);},
    q{class P { method m ($x, %h) { print join(",", $x, map { "$_$h{$_}" } sort keys %h), "\n"; return $h{a} // "u" } } my $p = P->new; print $p->m(1), "\n"; print $p->m(2, a => 1, b => 2), "\n";},
    q{sub f (%h) { $h{z} = 1; return join ",", map { "$_$h{$_}" } sort keys %h } my %g = (q => 2); print f(%g), f(), "|", join(",", %g), "\n";},
    q{sub f (%h) { return $h{in} // [] } print scalar(@{ f(in => [1,2]) }), scalar(@{ f() }), "\n";},
    q{class P { field %s; method n ($op, %a) { my $n = { op => $op, in => $a{in} // [] }; $n->{f} = $a{f} if $a{f}; push $s{n}->@*, $n; return scalar $s{n}->@* } method t ($op, %a) { my $c = $op eq "C"; return $self->n($op, %a, ($c ? (f => 7) : ())) } method all () { return join " ", map { "$_->{op}:" . ($_->{f} // "-") . ":" . scalar($_->{in}->@*) } $s{n}->@* } } my $p = P->new; $p->t("A"); $p->t("C", in => [1]); $p->t("B", f => 3); print $p->all, "\n";},
    q{sub g ($x, %h) { return $x + keys %h } sub f ($x, %h) { return g($x, %h) } print f(1, a => 1), f(2), "\n"; my $c = \&f; print $c->(3, b => 1, c => 2), "\n";},
    q{sub f ($x, @l) { return "$x:@l" } print f(1), f(1,2,3), "\n"; class P { method m ($x, @l) { push @l, 9; return "$x:@l" } } print P->new->m(1), P->new->m(1,2), "\n";},
    q{class P { field %v; method set ($k, $x, $as = 'Int') { $v{$k} = "$x:$as"; return $self } method all () { return join ",", map { "$_=$v{$_}" } sort keys %v } } my $p = P->new; $p->set(a => 1); $p->set(b => 2, 'Str'); $p->set(c => 3, undef); print $p->all, "\n";},
    q{class P { method m ($x, $y //= 7, $z ||= 8) { return "$x$y$z" } } my $p = P->new; print $p->m(1), " ", $p->m(1, undef, 0), " ", $p->m(1, 2, 3), "\n";},
    q{class P { method m ($x, $y = 5, %h) { return "$x$y" . join "", map { "$_$h{$_}" } sort keys %h } method r ($n, $t = 'x') { return $n ? $self->r($n - 1, "$t$n") : $t } } my $p = P->new; print $p->m(1), " ", $p->m(1, 2), " ", $p->m(1, 2, k => 3), " ", $p->r(3), "\n";},
    q{class P { method m ($x, $y = 5) { return "$x$y" } } my $p = P->new; for my $a ([], [1], [1, 2], [1, 2, 3]) { my $r = eval { $p->m($a->@*) }; print $r // "died: $@", "\n" }},
    q{class P { method m ($x, %h) { return join ",", $x, %h } } my $p = P->new; my $m = 'm'; print $p->$m(1, a => 2), "\n"; my @l = (1, b => 3); print $p->m(@l), "\n"; print eval { $p->m() } // "died: $@", "\n";},
    q{sub f ($x, $y = 5, %h) { return "$x$y" . join "", map { "$_$h{$_}" } sort keys %h } print f(1), " ", f(1, 2), " ", f(1, 2, k => 3), "\n";},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

# AN ODD COUNT INTO THE HASH, where perl dies: stopped, never answered.
{
    my $r = tap(q{class P { method m ($x, %h) { return scalar keys %h } } print P->new->m(1, 2), "\n";});
    isnt $r->{verdict}, 'SAME', 'an odd count into a method\'s slurpy hash is no answer of ours';
    is $r->{llvm}{out} // '', '', '... nothing printed' or diag explain $r;
}

done_testing;
