# ABOUTME: `for my $t (@t) { push @p, sub ($v) { $t += $v } }`: the closure's variable is the array's element, taken as
# ABOUTME: the pass begins: a store either way is seen, and an array shifted before the closure is made changes nothing.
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
my @p; sub f (@t) { my $first = sub ($r) { $t[1] = $r }; for my $t (@t) { $first->(9); push @p, sub ($v) { $t + $v } } return "@t" } print f(4, 5), map({ $_->(1) } @p), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my @p; sub f (@t) { my $first = sub ($r) { $t[1] = $r }; for my $t (@t) { $first->(9); push @p, sub ($v) { $t += $v } } $_->(1) for @p; return "@t" } print f(4, 5), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my @p; sub g ($x) { $x } sub f (@t) { for my $t (@t) { my $q = g($t); push @p, sub ($v) { $t + $v + $q } } return 1 } print f(4, 5) ? "y" : "n", map({ $_->(1) } @p), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
my @p; sub f (@t) { for my $t (@t) { push @p, sub ($v) { $t += $v } } $_->(1) for @p; return "@t" } print f(4, 5), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f (@t) { my @p; for my $t (@t) { push @p, sub () { $t } } $t[0] = 9; return join ",", map { $_->() } @p } print f(4, 5), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($r) { my @p; for my $t ($r->@*) { push @p, [ sub ($v) { $t = $v }, sub () { $t } ] } $p[1][0]->(8); $r->[0] = 7; return join ",", map { $_->[1]->() } @p } my $r = [1, 2, 3]; print f($r), " @$r\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f () { my @a = (1, 2); my @p; for my $t (@a, 3) { my $n = $t + 1; push @p, sub ($v) { $t + $n + $v } } push @a, 5; $a[1] = 10; return join ",", map { $_->(1) } @p } print f(), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f (@t) { my @p; for my $t (@t) { push @p, sub () { $t } } shift @t; $t[0] = 9; return join ",", map { $_->() } @p } print f(4, 5, 6), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f (@t) { my %p; for my $t (@t) { $t->[1]++; $p{$t->[0]} = [ sub ($v) { $t->[1] += $v } ] } $p{a}[0]->(5); return join ",", map { "$_->[0]$_->[1]" } @t } print f(["a", 1], ["b", 2]), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub g ($r) { shift @$r } sub f () { my @t = (4, 5, 6, 7); my @p; for my $t (@t) { g(\@t) if $t == 4; push @p, sub () { $t } } return join ",", map { $_->() } @p } print f(), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f () { my @t = (4, 5, 6); my @p; for my $t (@t) { my $x = $t; my $c = sub ($v) { $t += $v; $x }; $c->(2); push @p, $c, $x . $t } return "@t|" . join ",", map { ref $_ ? $_->(1) : $_ } @p } print f(), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f () { my @t = (4, 5, 6); my $r = \@t; my @p; for my $t (@t) { my $c = sub () { $t }; $r->[1] = 9; push @p, $c } my $a = $t[0]; return join ",", $a, map { $_->() } @p } print f(), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f () { my @t = (4, 5, 6); my @p; for my $t (@t) { push @p, sub ($v) { $t = $v } } my $a = $t[0]; $p[0]->(8); my $b = $t[0]; return "$a$b@t" } print f(), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f () { my @t = (1, 2, 3); my $s = 0; for my $t (@t) { my $c = sub () { $t }; if ($t > 1) { $s += $c->() } else { my $d = sub () { $t * 10 }; $s += $d->() } $s += $t } return $s } print f(), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f () { my @t = (1, 2); my $n = sub () { scalar @t }; my @p; for my $t (@t) { my $k = $n->(); push @p, sub () { $t + $k } } return join ",", map { $_->() } @p } print f(), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f () { my @t = (4, 5, 6); my @p; for my $t (@t) { for my $u (@t) { push @p, sub () { $t * $u } if $u != $t } } $t[0] = 1; return join ",", map { $_->() } @p } print f(), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($r) { my @p; for my $t (grep { $_ > 1 } @$r) { push @p, sub ($v) { $t += $v } } $_->(3) for @p; return "@$r" } print f([1, 2, 3]), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
sub f () { my @p; my $k = 3; for my $t (7, $k, $k + 1) { push @p, sub () { $t } } $k = 5; return join ",", map { $_->() } @p } print f(), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
