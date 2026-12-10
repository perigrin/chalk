my %h = (a => 'ab'); for my $e (keys %h) { $e =~ s/a/A/; print "[$e]" } print "[", join(',', keys %h), "]\n";
