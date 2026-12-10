my %h = (a => 'ab'); while (my ($k, $v) = each %h) { $v =~ s/a/A/; print "[$k $v $h{a}]" } print "\n";
