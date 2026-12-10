my $x = 'ab'; for my $e (do { $x }) { $e .= '!'; print "[$e]" } print "[$x]\n";
