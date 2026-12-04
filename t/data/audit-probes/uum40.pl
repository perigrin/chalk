sub e1 { my $x = shift; return () if $x; (1, 2) } my @l = (e1(1), e1(0)); my $n = e1(1); my $m = e1(0); print scalar(@l), defined $n ? "d" : "u", "$m\n";
