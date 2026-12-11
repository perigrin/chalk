my %h = (a => 1); undef $h{a}; print exists $h{a} ? 1 : 0, defined $h{a} ? 1 : 0, "\n";
