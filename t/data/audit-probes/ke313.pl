my %h = (a => 'xy'); for my ($k, $v) (%h) { $v =~ s/x/X/; print "$k=$v $h{a}\n" }
