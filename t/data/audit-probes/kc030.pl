my $s = $ENV{CHALK_NO_SUCH} // "a\nb\n"; my $r = \$s; my @l; for my $p (split /(?<=\n)/, $s) { chomp(my $c = $p); push @l, $c } print "@l|", length($s), "\n";
