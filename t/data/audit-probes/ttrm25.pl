my %h = (a => 3, b => 1, c => 2); my @v = sort { $a <=> $b } values %h; print "@v\n";
