my %h = (a => 'xy'); for my $v (values %h) { $v =~ s/x/X/ } print "$h{a}\n";
