my $x = 'a,b'; for my $e (split /,/, $x) { $e =~ s/./X/; print "[$e]" } print "[$x]\n";
