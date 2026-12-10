my %h = (a => 1, b => 2); my $n = 0; while (my ($k) = each %h) { $n++; last } keys %h; my $m = 0; $m++ while each %h; print "$n $m\n";
