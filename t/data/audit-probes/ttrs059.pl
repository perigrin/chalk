my %h = (a => 1); my $k = "a"; $_++ for $h{$k}; $_++ for $h{lc "A"}; print $h{a}, "\n";
