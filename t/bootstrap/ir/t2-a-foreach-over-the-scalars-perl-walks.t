# ABOUTME: a foreach whose callee may keep a reference to the iterator, delete from the hash sliced, move the list, or store
# ABOUTME: the topic: it walks the scalars perl pushed, and `$_` read after a call is the global the pass aliased.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();


sub same ( $src, $name ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // '', "\n", $r->{llvm}{out} // '', "want\n", $r->{perl}{out} // '';
}

same( <<'EOP', q{a hash slice, a callee that deletes} );
use v5.42; my %h = (a => 1, b => 2); my %o = (x => 1); sub drop ($k) { delete $o{$k}; return } for my $v (@h{ sort keys %h }) { drop("x"); $v .= "!"; } print join(",", map { "$_$h{$_}" } sort keys %h), scalar(keys %o), "\n";
EOP

same( <<'EOP', q{constants handed to a call whose value is kept} );
use v5.42; sub way ($o, $c, $i) { return $i ? $o : $c } sub f ($o, $c, $yes, $no) { my @v; for my $i (0, 1) { my $m = way($o, $c, $i); push @v, $i ? "$no$m" : "$yes$m" } return "@v" } print f("o", "c", "y", "n"), "\n";
EOP

same( <<'EOP', q{qw(...) beside a map} );
use v5.42; sub g ($i) { my %h = (a1 => 1, k0 => 2, k1 => 3, b => 4); for ( qw(a1 b), map {"k$_"} 0 .. $i ) { delete $h{$_} } return join ",", sort keys %h } print g(0), " ", g(1), "\n";
EOP

same( <<'EOP', q{the topic after a method call} );
use v5.42; package E { sub new { bless [], shift } sub emit ($s, %o) { push @$s, 1; join "", $o{in}->@* } } sub f ($b, @v) { my @p; push @p, "<$_>" for @v; my $l = @p ? shift @p : ""; $l = $b->emit(in => [ $l, $_ ]) for @p; return $l } print f(E->new, 1, 2, 3), "\n";
EOP

same( <<'EOP', q{a list its body grows} );
use v5.42; my $r; $r = [ sub { push @$r, sub { print "late\n" } if @$r < 3 }, sub { print "two\n" } ]; sub f ($st) { $_->() for $st->@* } f($r);
EOP

same( <<'EOP', q{a callee storing the topic} );
use v5.42; our @w = (1, 2); my $c = sub { $_ .= "x" }; sub f ($r, $k) { $k->() for $r->@*; return "@$r" } print f(\@w, $c), "\n";
EOP

same( <<'EOP', q{the topic after a call that shifts the list} );
use v5.42; no strict; no warnings; @main::w = ("a", "b", "c"); my $c = sub { shift @main::w if @w == 3; "" }; sub f ($r, $k) { my $o = ""; for ($r->@*) { $o .= $k->(); $o .= $_ } return $o } print f(\@main::w, $c), "\n";
EOP

same( <<'EOP', q{the topic after a call that stores the next element} );
use v5.42; no strict; no warnings; @main::w = ("a", "b", "c"); my $c = sub { $main::w[1] = "z"; "" }; sub f ($r, $k) { my $o = ""; for ($r->@*) { $o .= $_; $o .= $k->(); $o .= $_ } return $o } print f(\@main::w, $c), "\n";
EOP

same( <<'EOP', q{the topic either side of a call that stores it} );
use v5.42; no strict; no warnings; @main::w = ("a", "b", "c"); my $c = sub { $_ .= "x"; "" }; sub f ($r, $k) { my $o = ""; for ($r->@*) { $o .= $_; $o .= $k->(); $o .= $_ } return $o } print f(\@main::w, $c), "@main::w\n";
EOP

same( <<'EOP', q{a match on the topic after a call} );
use v5.42; no strict; no warnings; @main::w = ("a", "b", "c"); my $c = sub { push @main::w, "q" if @main::w < 5; unshift @main::w, "u" if @w == 5; "" }; sub f ($r, $k) { my $o = ""; for ($r->@*) { $o .= $k->(); $o .= /b/ ? "B" : $_; last if length $o > 9 } return $o } print f(\@main::w, $c), "@main::w\n";
EOP

same( <<'EOP', q{the same over an array} );
use v5.42; my $c = sub { $_ .= "x"; "" }; sub f ($k, @r) { my $o = ""; for (@r) { $o .= $_; $o .= $k->(); $o .= $_ } return "$o@r" } print f($c, "a", "b"), "\n";
EOP

same( <<'EOP', q{the topic called twice} );
use v5.42; sub f ($r) { my $n = 0; for ($r->@*) { $n += $_->(1); $n += $_->(2) if ref $_; } $n } print f([ sub ($x) { $x }, sub ($x) { $x * 10 } ]), "\n";
EOP

same( <<'EOP', q{a grep of what a method returns, a method in the body} );
use v5.42; package G { sub new ($c, @n) { bless [@n], $c } sub component ($s) { return @$s } } package N { sub new ($c, $i) { bless { i => $i }, $c } sub index ($s) { $s->{i} } } sub f ($g) { my %m; $m{ "k" . $_->index } = $_->index + 1 for grep { $_->index > 1 } $g->component; my $all = 0; $all < $_->index + 1 and $all = $_->index + 1 for grep { $_->index } $g->component; join(",", map { "$_$m{$_}" } sort keys %m) . " $all" } print f(G->new(map { N->new($_) } 0 .. 3)), "\n";
EOP

same( <<'EOP', q{a grep of what a sub returns, stored through} );
use v5.42; my @a = (1, 2, 3); sub all { return @a } my $k = sub { $_ .= "x"; 1 }; $k->() for grep { $_ > 1 } all(); print "@a\n"; $_ *= 10 for grep { $_ > 1 } all(); print "@a\n"; $k->() for grep { $_ > 1 } @a; print "@a\n";
EOP

done_testing;
