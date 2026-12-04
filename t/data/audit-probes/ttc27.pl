sub c1 { my $x = shift; return "t" if $x; () } my $r = [c1(0), c1(1), c1(0)]; print scalar(@$r), "\n";
