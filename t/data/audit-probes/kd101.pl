my @a = map { [$_] } 1 .. 3; my ($e) = splice @a, 1, 1; $e->[0] = 'z'; print scalar(@a), " $e->[0] $a[1][0]\n";
