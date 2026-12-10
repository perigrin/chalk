my $x = 'ab'; for my $e (sprintf '%s', $x) { $e =~ s/a/A/; print "[$e $x]" } print "\n";
