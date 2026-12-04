sub c1 { $_[0] and return "t"; () } my @a = c1(0); print scalar(@a), "\n"; sub c2 { $_[0] or return; () } my @b = c2(1); print scalar(@b), "\n";
