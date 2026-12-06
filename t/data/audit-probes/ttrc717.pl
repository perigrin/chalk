my $x = "a"; sub c { $x = "z"; "c" } my $s = (join("", $x)) . c(); print "$s\n";
