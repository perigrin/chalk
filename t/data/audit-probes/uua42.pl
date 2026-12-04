my $s = "aabbcc"; (my $t = $s) =~ tr/a-b//cd; print "$t\n";
