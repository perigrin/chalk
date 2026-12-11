our $g = "ab\n\n"; my @o = map { my $n = chomp($g); print "[$n]", length($g); 0 } 1, 2; print "|\n";
