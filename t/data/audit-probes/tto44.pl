sub c1 { my $x = shift; $x and return "t"; keys %{$_[0]} } my @a = c1(0, {}); my @b = c1(0, {a => 1, b => 2}); print scalar(@a), scalar(@b), "\n";
