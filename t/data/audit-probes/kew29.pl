my %h = (a => 'xy'); for my $v (values %h) { $v .= '!'; $v .= '?'; print "[$v]" } print "[$h{a}]\n";
