my %h = (k => 1); my @l = map { $_ } $h{k}, $h{k}++, $h{k}; print "@l\n";
