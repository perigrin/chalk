sub c1 { my $x = shift; return "t" if $x; () } my $n = () = c1(0); my $m = () = c1(1); print "$n$m\n";
