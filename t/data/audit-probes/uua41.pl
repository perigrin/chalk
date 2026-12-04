my $s = "aabbcc"; (my $t = $s) =~ tr/a-b/x/c; print "$t\n";
