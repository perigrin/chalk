my %h = (a => 'xy'); my $e; for $e (values %h) { $e =~ s/x/X/; $e .= '!'; print "[$e]" } print "[$h{a}]\n";
