my $r = { a => 'ab' }; for my $e (values $r->%*) { $e .= '!'; print "[$e]" } print "[$r->{a}]\n";
