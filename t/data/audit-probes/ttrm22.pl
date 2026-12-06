my %h = (a => 3, b => 1, c => 2); my @k = sort { $h{$a} <=> $h{$b} } keys %h; print "@k\n";
