sub r { my $x = shift; return "t" if $x; caller } sub w { r(0) } my @a = w(); print scalar(@a), "\n";
