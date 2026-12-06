my %h = (a => 3, b => 1, c => 3, d => 1); my @k = sort { $h{$b} <=> $h{$a} || $a cmp $b } keys %h; print "@k\n";
