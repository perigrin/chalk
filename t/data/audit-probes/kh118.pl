our $g = "ab\n\n"; my $i = 0; while ($i++ < 2) { my $n = chomp($g); print "[$n]", length($g); } print "|\n";
