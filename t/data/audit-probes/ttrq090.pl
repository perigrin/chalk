sub outer { my $x = shift; my $in = sub { $x * 2 }; $in->() + 1 } print outer(5), outer(1), "\n";
