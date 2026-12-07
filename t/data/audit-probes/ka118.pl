my %h = (x => 3, y => 1); my ($min) = sort { $h{$a} <=> $h{$b} } keys %h; print "$min\n";
