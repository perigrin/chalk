my $x = "a b"; sub c { $x = "z"; "c" } my $s = (split(/ /, $x)) . c(); print "$s\n";
