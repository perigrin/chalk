my $s = "aabbcc"; (my $t = $s) =~ tr/a-b/x/s; print "$t\n";
