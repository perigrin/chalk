sub f { return ('ab', 'cd') } my $k = 0; while ($k < 1) { for my $e (f()) { $e =~ s/./X/; print "[$e]" } $k++ } print "\n";
