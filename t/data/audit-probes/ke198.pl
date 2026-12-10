my %h = (a => 'xy'); for my $v (values %h) { $v =~ tr/x/X/; print "$v\n" }
