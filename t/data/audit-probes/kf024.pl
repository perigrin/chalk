my %h = (a => "ab\n"); for my $e (values %h) { chomp $e; print "[$e $h{a}]" } print "[$h{a}]\n";
