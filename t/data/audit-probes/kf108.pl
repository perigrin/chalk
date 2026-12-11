my %h = (a => 'ab'); for my $e (@h{'a'}) { substr($e, 1, 1, 'Q'); print "[$e]" } print "[$h{a}]\n";
