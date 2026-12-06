sub f1 { 1 } my @cb = (\&f1, sub { 2 }, \&f1); my @k = grep { $_ != \&f1 } @cb; print scalar(@k), "\n";
