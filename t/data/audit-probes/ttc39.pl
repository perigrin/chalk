sub c1 { my $x = shift; return "t" if $x; } my @a = c1(0); print scalar(@a), defined $a[0] ? "d" : "u", "[$a[0]]\n";
