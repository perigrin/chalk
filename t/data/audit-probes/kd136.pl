my %h = (a => 1, b => 2, c => 3); while (my ($k, $v) = each %h) { delete $h{$k} if $v > 1 } print join(',', sort keys %h), "\n";
