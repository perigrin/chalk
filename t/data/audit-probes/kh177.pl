my %h = (k => "v\n", l => "w\n"); chomp(%h); print "[$h{k}$h{l}]\n";
