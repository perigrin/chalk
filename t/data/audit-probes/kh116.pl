our $g = "ab\n\n"; my $c = 1; for my $i (1, 2) { if ($c) { my $n = chomp($g); print "[$n]", length($g); } } print "|\n";
