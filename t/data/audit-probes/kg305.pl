my %h = (a => 'x'); while (my ($k, $v) = each %h) { $v .= '!'; print "[$k$v]" } print "[$h{a}]\n";
