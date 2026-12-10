my $x = 'ab'; for my $e (scalar reverse $x) { $e =~ s/b/B/; print "[$e $x]" } print "\n";
