my $x = "a"; sub c { $x = "z"; "c" } my $s = (sprintf("%s", $x)) . c(); print "$s\n";
