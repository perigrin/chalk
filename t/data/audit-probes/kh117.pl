our $g = "ab\n\n"; my $c = 1; if ($c) { for my $i (1, 2) { my $n = chomp($g); print "[$n]", length($g); } } print "|\n";
