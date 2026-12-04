my $s = "aab"; pos($s) = 2; my ($m) = $s =~ /\G(.)/g; print "$m\n";
