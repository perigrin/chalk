my %h = (a => 'ab'); while (my $k = each %h) { $h{$k} .= '!'; $k .= '?'; print "[$k $h{a}]" } print "\n";
