sub c1 { my $x = shift; $x and return "t"; @{$_[0]} } my @a = c1(0, []); my @b = c1(0, [1, 2]); print scalar(@a), scalar(@b), "\n";
