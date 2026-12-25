# ABOUTME: `for my $u (grep {...} $r->@*)`: the elements the grep kept, by alias, beside their reads -- after a
# ABOUTME: sub, a push or a map they are passed to.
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
class N { field $i :param; method i { $i } } sub f ($u, $c) { my @p = grep { $u->i->[$_] } 0 .. $u->i->$#*; @p = grep { $_ != $u->i->$#* } @p if $c; return scalar @p } my $n = N->new(i => [1, 0, 2, 3]); print f($n, 0), f($n, 1), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($n) { return $n < 1 ? 0 : 1 + f($n - 1) } sub g ($l) { my $t = 0; my %seen; for my $u (grep { defined $_ && !$seen{$_}++ } ($l // [])->@*) { next if $u == 2; $t += f($u) } return $t } print g([1, 2, 3, undef, 3]), g(undef), "\n";
},
    q{
sub up { $_[0] .= "!" } sub f ($l) { my $o = ""; for my $u (grep { $_ ne "b" } $l->@*) { up($u); $o .= $u; up($u); $o .= $u } return $o } my $q = ["a", "b", "c"]; print f($q), "@$q\n";
},
    q{
sub up { $_[0] .= "!" } my $q = ["a", "b", "c"]; my @p = grep { $_ ne "b" } $q->@*; for my $u (@p) { up($u) } print "@p @$q\n"; my @r = map { $_ . 1 } @p; my $e = \$r[0]; $$e = "z"; print "@r $r[0]\n"; my %s; my @t; push @t, $_ for grep { !$s{$_}++ } qw(a b a); $_ .= "x" for @t; print "@t\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub up { my $r = \$_[0]; $$r = $$r . "!" } sub f ($l) { my $o = ""; for my $u (grep { $_ ne "b" } $l->@*) { up($u); $o .= $u; up($u); $o .= $u } return $o } my $q = ["a", "b", "c"]; print f($q), "@$q\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($c) { my $t = 0; for my $u (1 .. 3) { my @p = grep { $_ != $u } 0 .. 5; @p = grep { $_ != 5 } @p if $c; @p = () if $u == 2; next unless @p; my $z = grep { $_ == 0 } @p; my $y = grep { $_ == 1 } @p; $t += $z + 2 * $y + 10 * @p } return $t } print f(0), " ", f(1), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($l) { my %s; my @out; my @q = $l->@*; while ( defined( my $n = shift @q ) ) { next unless $n > 1 && !$s{$n}++; next if $n == 5; if ($n == 4) { push @out, $n; next } push @q, grep { $_ < $n } $n - 1, 2 } return @out, scalar keys %s } print join(",", f([4, 5, 7, 4])), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($n) { my $l = 0; for my $c (grep { $_ } $n->@*) { my @a = 1 .. $c; next unless grep { $_ == 2 } @a; my $in = sub ($x) { grep { $_ == $x } @a }; next if $c == 3; $l = 1 if $c > 3 && $in->(4); $l += 10 if $in->(1) } return $l } print f([1, 2, 3, 4, 0, 5]), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($n) { my @f; for my $c ($n->@*) { my @a = 1 .. $c; next if @a == 2; push @f, sub { push @a, 9; scalar @a } } return map { $_->() + $_->() } @f } print join(",", f([1, 2, 3])), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
