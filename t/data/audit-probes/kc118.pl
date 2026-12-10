my %h = (b => 2, a => 1, c => 3); my @k = sort { $h{$a} <=> $h{$b} } keys %h; $h{$k[0]} = 9; print "@k $h{a}\n";
