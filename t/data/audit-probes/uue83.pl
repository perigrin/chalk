my $s = "a1b22c333"; my @n = $s =~ /(\d+)/g; my ($f) = $s =~ /(\d+)/; my $c = () = $s =~ /\d/g; my @p = $s =~ /([a-z])(\d+)/g; my $b = $s =~ /z/; print "@n|$f|$c|@p|[$b]\n";
