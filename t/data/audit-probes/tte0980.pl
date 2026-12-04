my $x = "a1"; sub c { $x = "b2"; "c" } my $s = ($x =~ /(\d)/) . "," . c(); print "$s\n";
