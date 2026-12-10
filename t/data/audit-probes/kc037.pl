my %h = (a => "x\n", b => "y\n"); chomp(my %c = %h); print length($h{a}), length($c{a}), "\n";
