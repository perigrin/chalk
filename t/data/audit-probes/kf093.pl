my %h = (a => 'ab'); for my $e (map { $_ } values %h) { $e =~ s/a/A/; print "[$e]" } print "[$h{a}]\n";
