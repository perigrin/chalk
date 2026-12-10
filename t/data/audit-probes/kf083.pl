my $x = 'ab'; for my $e (do { $x }) { $e =~ s/a/A/; print "[$e $x]" } print "[$x]\n";
