my $x = "a"; sub c { $x = "zzz"; "c" } my $s = (length($x)) . c(); print "$s\n";
