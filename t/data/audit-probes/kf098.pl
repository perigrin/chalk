my $x = 'ab'; for my $e (join '', $x) { $e =~ tr/a/A/; print "[$e $x]" } print "\n";
