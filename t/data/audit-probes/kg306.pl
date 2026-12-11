my %h = (a => 'x'); for my $v (values %h) { $v .= '!'; print "[$v]" } my @e = each %h; print "[@e]\n";
