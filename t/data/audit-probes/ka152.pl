my %h = (a => 1); my @t; push @t, $h{$_} // () for qw(a b a); print scalar(@t), " @t\n";
