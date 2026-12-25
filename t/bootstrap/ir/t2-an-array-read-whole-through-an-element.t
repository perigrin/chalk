# ABOUTME: `$h{a}->@*` read whole: its items as they stand there, and its die inside the eval it is read in.
# ABOUTME: Two evals around one read each catch theirs.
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
my $d = { m => { nodes => [3, 4], u => undef } }; sub g ($k) { my @n = $d->{$k}{nodes}->@*; my $s = 0; $s += $_ for $d->{$k}{nodes}->@*; return "@n$s" . scalar $d->{$k}{nodes}->@* } print g("m"), "\n"; my @l = map { my ($p, $q) = @$_; $p * $q } [1, 2], [3, 4]; print "@l\n"; my $r = eval { my @x = $d->{m}{u}->@*; 1 }; print $r ? "ok" : $@; print exists $d->{z} ? "z" : "n", "\n"; my $t = eval { my $q = $d->{m}{u}; for ($q->@*) { } scalar(@{$d->{m}{u}}) }; print defined $t ? "t$t" : "u$@", "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
my $d = { m => { nodes => [3, 4], u => undef } }; sub g ($k) { my @n = $d->{$k}{nodes}->@*; my $s = 0; $s += $_ for $d->{$k}{nodes}->@*; return "@n$s" . scalar $d->{$k}{nodes}->@* } print g("m"), "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
my $d = { m => { u => undef } }; my $r = eval { my @x = $d->{m}{u}->@*; 1 }; print $r ? "ok" : $@;
},
    q{use v5.42; use experimental "class"; no warnings;
my $d = { m => { u => undef } }; my $t = eval { my $q = $d->{m}{u}; for ($q->@*) { } scalar(@{$d->{m}{u}}) }; print defined $t ? "t$t" : "u$@", "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
my $d = { m => { u => undef } }; my $t = eval { scalar(@{$d->{m}{u}}) }; print defined $t ? "t$t" : "u$@", "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
my $d = { m => { u => undef } }; my $r = eval { my @x = $d->{m}{u}->@*; 1 }; print $r ? "ok" : $@; my $t = eval { scalar(@{$d->{m}{u}}) }; print defined $t ? "t$t" : "u$@", "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
my $u; $u = [] if @ARGV; my $r = eval { my @x = $u->@*; 1 }; print $r ? "ok" : $@; $r = eval { my @x = $u->@*; 1 }; print $r ? "ok" : $@;
},
    q{use v5.42; use experimental "class"; no warnings;
my $u; $u = {} if @ARGV; my $r = eval { my %x = $u->%*; 1 }; print $r ? "ok" : $@; $r = eval { my %x = $u->%*; 1 }; print $r ? "ok" : $@; my $a = [1, 2]; my @c = @$a; push @$a, 3; my @e = @$a; $a->[0] = 9; print "@c @e @$a\n"; my %h = (a => 1); my $h = \%h; my %k = %$h; $h->{a} = 2; print $k{a}, $h{a}, "\n";
},
    q{use v5.42; use experimental "class"; no warnings;
sub f ($r, $c) { my @l = @$r; if ($c) { push @$r, 7; return "@l" } return scalar(@l) . "@$r" } print f([1, 2], 1), f([1, 2], 0), "\n"; my $u = 0; for my $x ([1], undef, [2, 3]) { my $n = eval { my @l = @$x; $u += @l; 1 }; print $n ? "y$u" : "n$@" } print "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
