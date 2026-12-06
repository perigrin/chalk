my %h; $h{1, 2} = "a"; my ($k) = keys %h; print join("|", split /$;/, $k), "\n";
