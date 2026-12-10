my %h = (a => 'xy'); my $n = 0; for my $v (values %h) { $v =~ s/x/X/; $v .= '!'; last if ++$n } print "$h{a}\n";
