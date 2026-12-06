my %x = (k => 1); my $g = sub { $x{j} = 5; my $v = shift; $v // "u" }; print $g->($x{k}), "\n";
