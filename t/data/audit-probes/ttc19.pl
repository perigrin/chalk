sub c1 { my $x = shift; return "t" if $x; () } my ($p) = c1(0); my $q = c1(0); print defined $p ? "d" : "u", defined $q ? "d" : "u", "\n";
