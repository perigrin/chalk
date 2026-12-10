my %h = (a => 5); for my $e (values %h) { $e += 10; print "[$e $h{a}]" } print "[$h{a}]\n";
