my %h = (a => 'xy'); for my $v (values %h) { $v =~ s/x/X/; print "$v $h{a} " } print "$h{a}\n";
