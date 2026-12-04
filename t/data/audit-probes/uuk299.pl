my %x = (a => 1); my $k = "a"; my $s = join ",", $x{$k}, do { $k = "b"; "d" }; print "$s\n";
