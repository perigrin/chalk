my $s = "hello\n"; my $r = chomp($s); my $r2 = chomp($s); my $t = "hello"; my $c = chop($t); my @l = ("a\n", "b\n", "c"); my $n = chomp(@l); print "$s$r$r2 $t$c $n@l\n";
