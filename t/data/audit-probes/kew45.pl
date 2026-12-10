my $x = 'ab'; for my $e (lc $x) { $e =~ tr/a/A/; $e .= '!'; print "[$e $x]" } print "\n";
