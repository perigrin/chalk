my %h = (a => 'ab'); for my $e (values %h) { $e =~ s/(a)/$1$1/; print "[$e]" } print "[$h{a}]\n";
