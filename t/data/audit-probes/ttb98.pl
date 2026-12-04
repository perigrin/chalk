my $s = "abc"; my $t = ""; for (1..3) { $s =~ /\G(.)/g; $t = $1 . $t } print "$t\n";
