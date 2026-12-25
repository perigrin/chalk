# ABOUTME: A scalar, array or hash a closure captures in an if's arm, a loop's body, a map or a block redo repeats:
# ABOUTME: one a loop makes anew is each pass's own.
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
    q{use v5.42; use experimental "class"; no warnings;
sub f ($c) { if ($c) { my $n = $c; my @a = (1, $c); my %h = (k => $c); my $f = sub { $n++; push @a, $n; $h{$n} = 1; "$n@a" . keys %h }; $f->(); return $f->() . "$n@a" } return "no" } print f(2), "|", f(0), "|", f(5), "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
sub mk ($c) { my $f; if ($c) { my $n = 1; $f = sub { $n++ } } else { my $n = 100; $f = sub { $n-- } } return $f } my ($p, $q, $r) = (mk(1), mk(1), mk(0)); $p->(); $p->(); print $p->(), $q->(), $r->(), $r->(), "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
my @f; { my $t = 5; if (@ARGV == 0) { my @a = (1); for my $k (1, 2) { push @f, sub { $t += $k; push @a, $t; scalar @a } } push @a, 9 } } print $f[0]->(), $f[1]->(), $f[0]->(), "\n"; my $x = 0; for my $k (1, 2) { my $c = sub { $x += $k }; $c->(); $c->() } print "$x\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub all () { my @f; my $j = 0; { my $n = $j; my @a = ($j); push @f, sub { $n .= "x"; push @a, 1; $n . @a }; redo if ++$j < 3; } print join("|", map { $_->() } @f), "\n"; sub r ($d) { my @l; if ($d) { my $n = $d; my @k = ($d); push @l, sub { $n++; push @k, $n; "@k" }; push @l, r($d - 1); } return @l } my @r = r(3); $r[0]->(); print join("|", map { $_->() } @r), "\n";
 }
all();
},
    q{use v5.42; use lib "lib"; my $ev = eval { die "x\n" if @ARGV; 1 };
use Chalk::Regex::Graph; my $g = Chalk::Regex::Graph->new; $g->emit_prog({ t => "x" });
},
    q{use v5.42; use experimental "class"; no warnings;
sub r ($d) { my @l; if ($d) { my $n = $d; my @k = ($d); push @l, sub { $n++; push @k, $n; "@k" }; push @l, r($d - 1); } return @l } my @r = r(3); $r[0]->(); print join("|", map { $_->() } @r), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub all () { my $j = 0; my @f; { my @a = ($j); push @f, sub { push @a, 1; "@a" }; redo if ++$j < 3; } print join("|", map { $_->() } @f), "\n";
 }
all();
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { my @f; for my $i (1 .. 3) { my @a = ($i); my %h = ($i => 1); my $n = $i; push @f, sub { push @a, $n++; $h{x} = 1; "@a" . join "", sort keys %h }; push @a, "z" } $_->() for @f; return join "|", map { $_->() } @f } print t(), t(), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { my @f; my $i = 0; while ($i < 4) { $i++; next if $i == 2; my @a; push @a, $i; my %h; $h{$i}++; if ($i > 1) { push @f, sub { push @a, 9; "@a" . keys(%h) . join "", %h } } push @a, "k"; for my $z (1, 2) { push @a, $z; my @in = ($z); push @f, sub { push @in, "@a"; "[@in]" } } } $f[0]->(); return join "|", map { $_->() } @f } print t(), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub t { my @f = map { my $k = $_; my @a = ($k); sub { $k++; push @a, $k; "$k:@a" } } 1 .. 3; $f[1]->(); return join "|", map { $_->() } @f } print t(), "\n"; sub u { my @f; my $j = 0; { my $n = $j; my @a = ($j); push @f, sub { $n .= "x"; push @a, 1; "$n@a" }; redo if ++$j < 3 } $f[1]->(); return join "|", map { $_->() } @f } print u(), "\n"; sub v { my @f; my $i = 0; while (1) { my @a = ($i); my $q = $i; push @f, sub { push @a, "e"; $q .= "@a" }; last if ++$i > 2 } $f[1]->(); return join "|", map { $_->() } @f } print v(), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
