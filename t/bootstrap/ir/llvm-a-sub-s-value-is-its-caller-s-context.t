# ABOUTME: A sub's value is computed in its caller's context, threaded in: an early return beside
# ABOUTME: keys, a match, caller, a call, an empty block, an eval that dies; wantarray reads the same.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R11 R15 R16 R23 (producer docs/research/
# 2026-12-05-list-assign-targets-and-the-caller-s-context.md, part 2).
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}
my @src = (
    q{my %e; sub r { my $x = shift; return "t" if $x; keys %e } my @a = r(0); print scalar(@a), "\n";},   # trs184
    q{my %e = (a => 1); sub r { my $x = shift; return "t" if $x; keys %e } my @a = r(0); print scalar(@a), "@a\n";},   # trs185
    q{my %e = (a => 1); sub r { my $x = shift; if ($x) { return "t" } return keys %e } my @a = r(0); print scalar(@a), "@a\n";},   # trs189
    q{my $s = "ab"; sub r { my $x = shift; return "t" if $x; $s =~ /(a)(b)/ } my @a = r(0); print scalar(@a), "@a\n";},   # trs195
    q{sub r { my $x = shift; return "t" if $x; caller } sub w { r(0) } my @a = w(); print scalar(@a), "\n";},   # trs200
    q{package P; sub w { caller() } package main; print scalar(P::w()), "\n";},   # trl099
    q{my @e; my %eh; my @two = (7, 8); my %one = (k => 1); my $er = []; my $eo = {l => []}; sub e0 { () } sub e1 { e0() } sub x2 { (4, 5) } my $cr = \&e0; sub c1 { my $x = shift; return "t" if $x; keys %eh } my @a = c1(0); print scalar(@a), ":", join(",", map { $_ // "u" } @a), "\n";},   # trd0346
    q{my @e; my %eh; my @two = (7, 8); my %one = (k => 1); my $er = []; my $eo = {l => []}; sub e0 { () } sub e1 { e0() } sub x2 { (4, 5) } my $cr = \&e0; sub c1 { my $x = shift; return "t" if $x; keys %eh } my $n = () = c1(0); print "$n\n";},   # trd0348
    q{my @e; my %eh; my @two = (7, 8); my %one = (k => 1); my $er = []; my $eo = {l => []}; sub e0 { () } sub e1 { e0() } sub x2 { (4, 5) } my $cr = \&e0; sub c1 { my $x = shift; return "t" if $x; keys %eh } print "[", join(",", map { $_ // "u" } c1(0), c1(1)), "]\n";},   # trd0349
    q{my @e; my %eh; my @two = (7, 8); my %one = (k => 1); my $er = []; my $eo = {l => []}; sub e0 { () } sub e1 { e0() } sub x2 { (4, 5) } my $cr = \&e0; sub c1 { my $x = shift; return "t" if $x; values %eh } print "[", join(",", map { $_ // "u" } c1(0), c1(1)), "]\n";},   # trd0364
    q{sub t { my ($f, $x) = @_; $x ? "n" : $f->() } my @a = t(sub { () }, 0); my @b = t(sub { () }, 1); print scalar(@a), scalar(@b), "\n";},   # trj068
    q{sub t { my $x = shift; return "n" if $x > 2; $x ? t($x - 1) : () } my @a = t(2); my @b = t(3); print scalar(@a), scalar(@b), "\n";},   # trj075
    q{my $t; $t = sub { my $x = shift; return "n" if $x > 5; $x ? $t->($x - 1) : () }; my @a = $t->(2); print scalar(@a), "\n";},   # trj079
    q{sub t { my ($f, $x) = @_; $x ? "n" : $f->() } my @a = t(sub { () }, 0); print scalar(@a), "\n";},   # trs338
    q{sub c1 { my $x = shift; if ($x) { } } my @a = c1(0); my @b = c1(1); print scalar(@a), scalar(@b), "\n";},   # trs303
    q{sub c1 { my $x = shift; unless ($x) { } } my @a = c1(0); my @b = c1(1); print scalar(@a), scalar(@b), "\n";},   # trs305
    q{sub c1 { my $x = shift; eval { die "x\n" } } my @a = c1(0); my $s = c1(0); print scalar(@a), defined $s ? "d" : "u", "\n";},   # trs312
    q{my @e; my %eh; my @two = (7, 8); my %one = (k => 1); my $er = []; my $eo = {l => []}; sub e0 { () } sub e1 { e0() } sub x2 { (4, 5) } my $cr = \&e0; sub c1 { my $x = shift; eval { e0() } } my @a = c1(0); print scalar(@a), ":", join(",", map { $_ // "u" } @a), "\n";},   # trd1143
    q{my @e; my %eh; my @two = (7, 8); my %one = (k => 1); my $er = []; my $eo = {l => []}; sub e0 { () } sub e1 { e0() } sub x2 { (4, 5) } my $cr = \&e0; sub c1 { my $x = shift; return "t" if $x; eval { die "x\n" } } my @a = c1(0); print scalar(@a), ":", join(",", map { $_ // "u" } @a), "\n";},   # trd1168
    q{my @e; my %eh; my @two = (7, 8); my %one = (k => 1); my $er = []; my $eo = {l => []}; sub e0 { () } sub e1 { e0() } sub x2 { (4, 5) } my $cr = \&e0; sub c1 { my $x = shift; return "t" if $x; eval { die "x\n" } } print "[", join(",", map { $_ // "u" } c1(0), c1(1)), "]\n";},   # trd1171
    # wantarray: a read of the same context, in each call
    q{sub w { wantarray ? "l" : defined(wantarray) ? "s" : "v" } my @a = w(); my $s = w(); my $v; sub r { $v = w() } print $a[0], $s, "\n";},
    q{sub w { print wantarray ? "l" : defined(wantarray) ? "s" : "v"; 1 } my @a = w(); my $s = w(); w(); print "\n";},
    q{my $c = sub { print wantarray ? "l" : defined(wantarray) ? "s" : "v"; 1 }; my @a = $c->(); my $s = $c->(); $c->(); print "\n";},
    q{package P; sub new { bless {}, shift } sub m { print wantarray ? "l" : defined(wantarray) ? "s" : "v"; 1 } package main; my $o = P->new; my @a = $o->m; my $s = $o->m; $o->m; print "\n";},
    q{sub w { wantarray ? (1, 2) : "s" } sub t { w() } my @a = t(); my $s = t(); print scalar(@a), $s, "\n";},
    # (an eval that may die as a way of the merge returned: where it died, the empty list or undef -- trd1138 trd1141)
    q{sub e0 { () } sub d { die "x\n" } sub c1 { my $x = shift; return "t" if $x; eval { e0() } } sub c2 { my $x = shift; return "t" if $x; eval { d() } } my @a = c1(0); my @b = c2(0); my $s = c2(0); print scalar(@a), scalar(@b), defined $s ? "d" : "u", "[", join(",", map { $_ // "u" } c1(0), c1(1)), "]\n";},
    # (a call's list result flattened into another call's arguments -- trr04)
    q{sub ack { my ($m, $n) = @_; $m == 0 ? $n + 1 : $n == 0 ? ack($m - 1, 1) : ack($m - 1, ack($m, $n - 1)) } print ack(2, 3), "\n";},
    q{sub two { (7, 8) } sub none { () } sub f { my ($a, $b, $c) = @_; join ",", map { $_ // "u" } $a, $b, $c } print f(two(), 9), "|", f(none(), 1), "|", f(1, two()), "\n";},
    # (a sub that only hands its context on, by a tail call or a return of one -- trl102)
    q{sub w { wantarray ? "l" : "s" } sub v { w() } sub u { return w() } my @l = (v(), u()); my $s = v() . u(); print "@l $s\n";},
    # (a builtin made in a stated context, then returned: its scalar -- trs365, trs370)
    q{sub w { my $p = caller(); $p } sub z { my $p = caller(0); $p } print w(), z(), "\n";},
    # (a `[]` among a returned merge's ways is one value, a reference: not a list made in the caller's context)
    q{sub f { my ($v) = @_; my $r = defined $v ? $v : []; return ref $r ? "ref(" . scalar(@$r) . ")" : $r } my @l = f(0); print f(undef), "|", f(0), "|@l\n";},
    # (a ?:'s condition is not a way returned; each arm is made only where it is
    # chosen: a capture where its match held, a call perl does not make never made)
    q{sub c { my ($x, $re) = @_; return $x =~ $re ? "<$1>" : "none" } print c("ab12", qr/(\d+)/), c("ab12", qr/(z)/), "\n";},
    q{sub c { my ($x, $re) = @_; return $x =~ $re ? "<$1>" : () } my @a = c("ab12", qr/(z)/); my @b = c("ab12", qr/(\d)/); print scalar(@a), "@b\n";},
    q{sub g { print "g\n"; () } sub c { my ($x) = @_; return $x ? g() : 7 } my @a = c(0); my @b = c(1); print scalar(@a), scalar(@b), "\n";},
    # (a returned call beside a merge of scalars, Test::Chalk's isa_ok: that merge one value)
    q{sub g { $_[0] ? 3 : 4 } sub f { my ($x) = @_; return g($x) if $x > 5; return 1 if $x > 2; print "z\n"; return 0 } my @a = (f(9), f(3), f(1)); my $s = f(9) . f(3) . f(0); print "@a|$s\n";},
);
for my $src (@src) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

# A ?: OR && WHOSE OTHER WAY IS A LIST (`@r ? @r : ()`): the list is made in
# the caller's context too -- not one value (it gave @r's count; ttc44, f8 merge).
for my $src (
    q{sub c1 { my @r = @_; @r ? @r : () } my @a = c1(1, 2); print scalar(@a), "|@a\n";},
    q{sub c1 { my @r; for (@_) { push @r, $_ if $_ } @r ? @r : () } my @a = (c1(0), c1(1, 2)); print scalar(@a), "\n";},   # ttc44
    q{sub c1 { my @r = @_; @r ? () : @r } my @a = c1(1, 2); my @b = c1(); print scalar(@a), scalar(@b), "\n";},
    # (the scalar face of a returned ?: of lists: the arm's last item, not its count -- zmi42)
    q{sub f { return wantarray ? (1,2) : "s" } my @a=(f(), scalar(f())); print "@a\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /returns a choice of a list and a value/, "perl's answer or refused by name: $src" )
        or diag "$v $why";
}
# (and where the arms are lists of constants, the scalar reading is the
# comma's last item or undef: perl's answer -- ttc13, zmi42)
for my $src (
    q{sub c1 { my $x = shift; return $x ? ("t", "u") : () } my @a = (c1(0), c1(1), c1(0)); print scalar(@a), "\n";},   # ttc13
    q{sub c1 { my $x = shift; return $x ? ("t", "u") : () } my $s = c1(1); my $u = c1(0); print $s, defined $u ? "d" : "u", "\n";},
    q{sub f { return wantarray ? (1,2) : "s" } my @a=(f(), scalar(f())); print "@a\n";},   # zmi42
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# (a sub returning a list in a program that reads wantarray nowhere: the
# context only picks how the value is held -- ttn123, ttre13)
for my $src (
    q{use v5.38; use experimental 'class'; class P { method m { "p" } method n { $self->m } } class Q :isa(P) { method m { "q" } } class R :isa(Q) { } say P->new->n, Q->new->n, R->new->n, ref(R->new);},
    q{use v5.38; use experimental 'class'; class P { method m { $self->n } method n { __CLASS__ } } class Q :isa(P) { } say P->new->m, Q->new->m;},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

# A CALL OF A SUB THAT READS wantarray is made in the context B::SoN states
# (`want`), not one guessed from its uses (uuc94); where the wire states none
# and the caller does not hand its own on -- one call, two faces of a
# returned list -- it is refused by name (uuc103).
is( verdict(q{sub f { wantarray ? "l" : "s" } my $x = 1; my $v = $x ? f() : 0; my @w = $x ? f() : 0; print "$v@w\n";})->[0],
    'SAME', "a call in a ?: arm is in the context the wire states (uuc94)" );
# (`want: caller`: the last item of a returned list is in the sub's own caller's context)
is( verdict(q{my @x = (1, 2); sub w { wantarray ? "l" : "s" } sub r { (@x, w()) } my $s = r(); my @l = r(); print "$s @l\n";})->[0],
    'SAME', "a want: caller call is made in the context the sub was called in" );
{
    my ( $v, $why ) = verdict(q{sub f { wantarray ? "l" : "s" } return_test(); sub return_test { my @a = inner(); my $s = inner(); print "@a$s\n" } sub inner { return (f(), f()) }})->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /reads wantarray, in a context the wire does not state/, "uuc103: perl's answer or refused by name" )
        or diag "$v $why";
}

done_testing;
