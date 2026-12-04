sub c1 { my $x = shift; $x and return "t"; () } my $s = c1(0); print defined $s ? "d" : "u", "\n";
