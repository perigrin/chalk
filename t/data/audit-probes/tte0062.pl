my $x = "ab"; sub c { $x =~ s/a/Q/; "c" } my $s = $x . "," . c(); print "$s\n";
