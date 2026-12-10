my %h = (k => "ab\n"); for my $e ($h{k}) { chomp $e; print "[$h{k}]" } print "[$h{k}]\n";
