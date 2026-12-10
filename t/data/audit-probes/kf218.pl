my %h = (a => 'ab'); while (my ($k, $v) = each %h) { $h{$k} =~ s/a/A/; print "[$v $h{a}]" } print "\n";
