my %h = (a => 'ab'); for my $e (values %h) { ($e) = ('Q'); print "[$e $h{a}]" } print "[$h{a}]\n";
