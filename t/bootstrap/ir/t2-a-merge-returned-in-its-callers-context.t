# ABOUTME: `return $x ? LIST : 1` among a sub's other returns: each way's list or its scalar, as the caller asks.
# ABOUTME: A way that died comes in nowhere.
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
sub f ($l, $op, $c) { my ($n, %seen) = (0); for my $u (grep { !$seen{$_}++ } @$l) { my @pos = grep { $_ == $c } 0 .. $u; @pos = grep { $_ != 3 } @pos if $op eq "x"; @pos = () if $op =~ /\A(?:Loop|Region)\z/; @pos = grep { $_ != 0 } @pos if $op eq "If"; next unless @pos; my $at0 = grep { $_ == 0 } @pos; my $at1 = grep { $_ == 1 } @pos; $n += $at0 + 10 * $at1 + 100 * @pos } return $n } print join(",", f([1, 2, 2, 5], "x", 1), f([1, 2], "If", 0), f([1, 5], "Loop", 1), f([3, 5], "y", 3)), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub k ($n, $d = 0) { return "unknown" if $d > 3; my %kind; for my $u (@$n) { next if $u eq "s"; if ($u eq "e") { $kind{elements} = 1 } elsif (ref $u) { my $k = k($u, $d + 1); $kind{$k} = 1 unless $k eq "none" } elsif ($u eq "z") { } elsif ($u =~ /c/) { $kind{container} = 1 } else { $kind{unknown} = 1 } } return "none" unless %kind; return keys(%kind) == 1 ? ( keys %kind )[0] : "unknown" } print join(",", k([]), k(["e", "s"]), k(["c", "c"]), k(["e", "c"]), k([["e"], "e"]), k([[], "z"])), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub k ($n) { return "none" unless $n; my %k = ($n => 1); return keys(%k) == 1 ? (keys %k)[0] : "unknown" } print k(0), k(3), scalar(k(4)), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub k ($n, %k) { return "none" unless $n; return keys(%k) == 1 ? "a" : "unknown" } print k(0), k(3), k(4, 1, 2), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub k ($n) { return "u" if $n > 3; my %k = ($n => 1); return "none" unless $n; return keys(%k) == 1 ? (keys %k)[0] : "unknown" } print k(0), k(3), scalar(k(4)), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub k ($n) { my %k; for my $u (@$n) { $k{$u} = 1 } return "none" unless %k; return keys(%k) == 1 ? (keys %k)[0] : "unknown" } print k([]), k([3]), scalar(k([4])), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub k ($n, $d = 0) { return "u" if $d > 3; my %k = ($n => 1); return keys(%k) == 1 ? (keys %k)[0] : "unknown" } print k(0), k(3), scalar(k(4, 5)), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub i ($n) { return 0 unless @$n; my $lit = sub ($x) { $x > 2 }; for my $a (@$n) { my @i = $lit->($a) ? ($a, 1) : ($a); return 0 if grep { !$_ } @i } return 1 } print i([]), i([3]), i([0,4]), "\n"; 
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub li ($x) { $x && $x > 1 } sub i ($n) { my $t = $n->[0]; return 0 unless li($t) && $t == 2; my @a = @$n[1, 2]; return 0 unless grep { li($_) } @a; return 1 } print i([1]), i([2, 0, 0]), i([2, 1, 4]), "\n"; my @x = i([2,1,4]); print "@x\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub e ($c) { my $k = 0; while ($k < @$c) { if ($c->[$k] == 3) { return $k } $k++ } die "end\n" } print e([1, 3, 4]), eval { e([1]) } // $@;
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub e ($c) { for my $x (@$c) { return $x if $x > 3 } die "end\n" } print e([1, 3, 4]), eval { e([1]) } // $@;
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub f ($c, $m) { my $s = 0; for my $x (@$c) { $s += $x; if ($m) { return "m$s" if $x > 2 } elsif ($x == 9) { return $s } } for my $y (1 .. 3) { return "y$y$s" if $y == $s } die "none $s\n" if $s < 9; die "big\n" } for my $c ([1, 3], [9], [1], [4], [], [5, 9]) { for my $m (0, 1) { print eval { f($c, $m) } // $@, " " } } print "\n"; sub g ($x) { if ($x) { return 1 if $x > 1; die "a\n" } die "b\n" } print eval { g($_) } // $@ for 0, 1, 2; sub h ($o) { while (1) { return 5 if $o; die "z\n" } } print h(1), eval { h(0) } // $@;
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
