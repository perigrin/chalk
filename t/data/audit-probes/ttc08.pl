sub c1 { my $x = shift; return "t" if $x; return () } my $s = c1(0); print defined $s ? "d" : "u", "\n";
