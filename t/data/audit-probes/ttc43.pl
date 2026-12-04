sub c1 { my $x = shift; return unless $x; "v" } my @a = (c1(0), c1(1)); my $s = c1(0); print scalar(@a), defined $s ? "d" : "u", "\n";
